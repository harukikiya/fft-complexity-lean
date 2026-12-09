# fft-complexity-lean

DFT、Cooley–Tukey FFT、有限フーリエ変換の計算複雑性を、
Rust による実装と Lean 4 による形式化を通して学ぶ記録です。

## 方針

- 小さな単元ごとに、手計算・Rust・Lean を対応づける。
- 計算量を比較するときは、計算モデルを明記する。
- 「証明済み」「数値的に確認しただけ」「今後の課題」を区別する。
- Rust の実行速度と Lean の証明は、別々の成果として記録する。
- 数学ノートは LaTeX を正本とし、PDF と HTML を生成する。
- 生成した HTML と PDF は Git 管理しない。

## 開発環境

- VS Code
- Dev Containers 拡張機能
- Docker

VS Code でリポジトリを開き、`Dev Containers: Reopen in Container` を実行します。

## 初回設定

```bash
make setup
```

## 検査

```bash
make test
```

このコマンドは次を実行します。

- `cargo fmt --check`
- `cargo clippy -- -D warnings`
- Rust の単体テストと doctest
- `lake build`

## 統合サイトの生成

```bash
make site
```

次のファイルが生成されます。

```text
dist/index.html
dist/notes/fourier-notes.html
dist/notes/fourier-notes.pdf
dist/rust/fft_study/index.html
dist/lean/index.html
```

## ローカル確認

```bash
make serve
```

ブラウザで `http://localhost:8000/` を開きます。

## 主な Make ターゲット

| コマンド | 内容 |
|---|---|
| `make setup` | Lean・mathlib・doc-gen4 の依存関係を設定 |
| `make test` | Rust と Lean を検査 |
| `make docs` | Rust・Lean・LaTeX の文書を生成 |
| `make site` | 統合サイトを `dist/` に生成 |
| `make serve` | 統合サイトを port 8000 で公開 |
| `make clean` | `build/` と `dist/` を削除 |

## コメントの方針

### Rust

- `//!`：クレート・モジュールの説明
- `///`：公開アイテムの説明と使用例
- `//`：実装を読むための補足

### Lean

- `/-! ... -/`：モジュールや節の説明
- `/-- ... -/`：定義・定理の説明
- `--`：証明を読むための補足

### LaTeX

`docs/fourier-notes.tex` を正本とし、LuaLaTeX で PDF、Pandoc＋MathJax で HTML を生成します。

## 公開

`main` への push を起点に GitHub Actions が動作し、
`dist/` を GitHub Pages へ公開します。

Pages の設定は、リポジトリの `Settings → Pages` で
`Source = GitHub Actions` を選択します。
