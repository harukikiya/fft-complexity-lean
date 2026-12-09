# Rust と、その開発に必要な基本ツールを含む devcontainer イメージ。
# OS は Debian trixie 系を使う。
# Rust の具体的なバージョンは rust-toolchain.toml で固定する。
FROM mcr.microsoft.com/devcontainers/rust:2-1-trixie

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        # HTTPS 通信のための証明書。
        ca-certificates \
        # elan のインストーラ取得などに使う。
        curl \
        # Lake が mathlib などの依存関係を取得するために使う。
        git \
        # GNU make、C コンパイラなどを含む。
        # doc-gen4 のビルドにも C コンパイラが必要。
        build-essential \
        # make serve で統合サイトを配信するために使う。
        python3 \
        # LaTeX の再帰的なビルドと相互参照の解決に使う。
        latexmk \
        # LuaLaTeX による日本語 PDF の組版に使う。
        texlive-luatex \
        # ltjsarticle や luatexja などの日本語組版パッケージ。
        texlive-lang-japanese \
        # hyperef などの一般的な LaTeX パッケージ。
        texlive-latex-recommended \
        # 同じ LaTeX ソースを HTML に変換するために使う。
        pandoc \
    # apt のパッケージ一覧はイメージに残さない。
    && rm -rf /var/lib/apt/lists/*

# Lean は root ではなく、作業用ユーザー vscode の環境に入れる。
# ツールチェーンは /home/vscode/.elan に配置される。
USER vscode

RUN curl -fsSL https://elan.lean-lang.org/elan-init.sh \
        -o /tmp/elan-init.sh \
    # コンテナ単体でも Lean を試せるよう、仮の規定値として stable を入れる。
    # プロジェクト内では lean-toolchain の指定が優先される。
    && sh /tmp/elan-init.sh -y --default-toolchain stable \
    && rm /tmp/elan-init.sh

# VS Code のターミナルや拡張機能から lean / lake / elan を呼べるようにする。
ENV PATH="/home/vscode/.elan/bin:${PATH}"
