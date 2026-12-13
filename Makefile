# 引数なしの make では help を表示する。
.DEFAULT_GOAL := help

# レシピの先頭をタブではなく > にする。
.RECIPEPREFIX := >

# ローカルではコミットIDを必要としないソースリンクを使う。
# GitHub Actions からは DOCGEN_SRC=github で上書きする。
DOCGEN_SRC ?= file

SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c

NOTES := fourier-notes
BUILD_DIR := build
DIST_DIR := dist

PDF_DIR := $(BUILD_DIR)/notes/pdf
HTML_DIR := $(BUILD_DIR)/notes/html

RUST_DOC_DIR := target/doc
LEAN_DOC_DIR := docbuild/.lake/build/doc

.PHONY: help setup setup-doc test ci
.PHONY: docs docs-rust docs-lean docs-notes
.PHONY: docs-notes-pdf docs-notes-html
.PHONY: site serve clean

help:
> @echo "make setup		初回の依存関係取得と doc-gen4 の設定"
> @echo "make setup-doc	doc-gen4 の依存関係だけを設定"
> @echo "make test		Rust と Lean の検査"
> @echo "make docs		Rust・Lean・LaTeX の文書を生成"
> @echo "make site		統合サイトを dist/ に生成"
> @echo "make serve		統合サイトを port 8000 で公開"
> @echo "make ci		test と site を連続実行"
> @echo "make clean		build/ と dist/ を削除"

# 明示的に実行したときだけ依存関係を更新する。
# 文書生成のたびに依存関係を更新すると、意図しない版の変化が起こり得る。
setup:
> lake update
> lake exe cache get
> $(MAKE) setup-doc

setup-doc:
> cd docbuild && MATHLIB_NO_CACHE_ON_UPDATE=1 lake update doc-gen4

test:
> cargo fmt --check
> cargo clippy -- -D warnings
> cargo test
> lake build

# Rust の公開 API から HTML を生成する。
docs-rust:
> RUSTDOCFLAGS="-D warnings" cargo doc --no-deps

# Lean の宣言とドキュメントコメントから HTML を生成する。
# source link は clone 済みの GitHub remote から推測させる。
docs-lean:
> cd docbuild && DOCGEN_SRC="$(DOCGEN_SRC)" lake build FftStudy:docs

# LuaLaTeX で PDF を組版する。
docs-notes-pdf:
> mkdir -p "$(PDF_DIR)"
> cd docs && latexmk -lualatex \
> 	-interaction=nonstopmode \
> 	-halt-on-error \
> 	-outdir=../$(PDF_DIR) \
> 	$(NOTES).tex

# 同じ LaTeX ソースを Pandoc で HTML に変換する。
# HTML で使用する MathJax のバージョンを固定する。
# ブラウザがこの JavaScript を読み込み、TeX 形式の数式を描画する。
MATHJAX_URL := https://cdn.jsdelivr.net/npm/mathjax@3.2.2/es5/tex-mml-chtml.js

# Debian trixie の Pandoc 3.1 系でも使える --mathjax を指定する。
docs-notes-html:
> mkdir -p "$(HTML_DIR)"
> pandoc "docs/$(NOTES).tex" \
>   --from=latex \
>   --to=html5 \
>   --standalone \
>   --toc \
>   --number-sections \
>   --mathjax="$(MATHJAX_URL)" \
>   --variable lang=ja \
>   --variable toc-title=目次 \
>   --metadata title=フーリエ変換学習ノート \
>   --css=style.css \
>   --output="$(HTML_DIR)/$(NOTES).html"
> cp "docs/assets/style.css" "$(HTML_DIR)/style.css"

docs-notes: docs-notes-pdf docs-notes-html

docs: docs-rust docs-lean docs-notes

# すべての生成物を一つの静的サイトに集める。
# GitHub Pages には、この dist/ をそのままアップロードする。
site: docs
> rm -rf "$(DIST_DIR)"
> mkdir -p \
	"$(DIST_DIR)/rust" \
	"$(DIST_DIR)/lean" \
	"$(DIST_DIR)/notes"
> cp "site/index.html" "$(DIST_DIR)/index.html"
> touch "$(DIST_DIR)/.nojekyll"
> cp -R "$(RUST_DOC_DIR)/." "$(DIST_DIR)/rust/"
> cp -R "$(LEAN_DOC_DIR)/." "$(DIST_DIR)/lean/"
> cp -R "$(HTML_DIR)/." "$(DIST_DIR)/notes/"
> cp "$(PDF_DIR)/$(NOTES).pdf" "$(DIST_DIR)/notes/$(NOTES).pdf"

# ローカルでも Pages と同じトップページから確認する。
serve: site
> python3 -m http.server 8000 \
	--bind 0.0.0.0 \
	--directory "$(DIST_DIR)"

ci: test site

# target/ と .lake/ のキャッシュは残し、文書の生成物だけを消す。
clean:
> rm -rf "$(BUILD_DIR)" "$(DIST_DIR)"

