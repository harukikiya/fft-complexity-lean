module

public import Mathlib.Algebra.Order.Ring.Basic
public import Mathlib.Tactic.NormNum

@[expose] public section

/-!
# 基本例：整数の二乗

このモジュールでは、Lean の「定義」「評価」「証明」「ドキュメント」を
小さな例で確認します。

Rust 側にも同じ名前の `square`がありますが、両者の整数型は異なります。

- Rust の `i64` は、有限範囲の 64 ビット符号付き整数です。
- Lean の `ℤ` は数学上の整数です。

したがって、Rust でオーバーフローする計算について、Lean の `ℤ` 上の定理を
そのまま主張することはできません。

## コメントの使い分け

- `/-! ... -/` は、モジュールや節のドキュメントです。
- `/-- ... -/` は、直後の定義や定理のドキュメントです。
- `--` は通常ドキュメントで、主に証明の読み方を説明するために使います。
-/

namespace FftStudy

/--
整数 `x` の二乗 $x^2$ `を返します。

Lean の `def` は、数学的な写像に対応する定義を作ります。
この定義では、引数 `x` と戻り値の両方を `ℤ` としています。

`#eval square 2` を実行すると `4` と評価されます。
-/
def square (x: ℤ) : ℤ :=
  -- 関数本体は x と x の積。
  -- Lean の整数乗算なので、Rust の i64 のような固定幅の制約はない。
  x * x

/--
`square` を `2` に適用すると `4` になるという定理です。

これらは特定の入力に関する等式なので、Rust の単体テストに近い例です。
ただし、こちらは実行結果を人間が比較するのではなく、
等式の証明を Lean が検査します。
-/
theorem square_two : square 2 = 4 := by
  -- square を展開し、左右の数値を計算して等式を証明する。
  norm_num [square]

/--
任意の整数 `x` に対して、その二乗は `0` 以上であるという定理です。

有限個の入力を調べるテストとは異なり、
こちらは **全ての `x : ℤ`** に関する主張です。
-/
theorem square_nonneg (x : ℤ) : 0 <= square x := by
  -- square を展開し、目標を 0 <= x * x に変形する。
  unfold square

  -- mathlib の mul_self_nonneg を使い、
  -- 同じ整数同士の積が 0 以上であることを適用する。
  exact mul_self_nonneg x

-- 定義した関数が評価できることを確認する。
-- lake env lean FftStudy/Basic.lean を実行すると 4 と表示される。
#eval square 2

end FftStudy
