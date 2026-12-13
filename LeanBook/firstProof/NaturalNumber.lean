inductive MyNat where
  /-- 0 -/
  | zero
  /-- 後者関数-/
  | succ (n : MyNat)

#check MyNat.zero

#check MyNat.succ

#check MyNat.succ .zero

def MyNat.one := MyNat.succ .zero

def MyNat.two := MyNat.succ .one

def MyNat.add(m n :MyNat) : MyNat :=
  match n with
  | .zero => m
  | .succ n => MyNat.succ (MyNat.add m n)

-- #check コマンドの表示をカスタマイズするための設定
set_option pp.fieldNotation.generalized false

#check MyNat.add .one .one = .two

#reduce MyNat.add .one .one

#reduce MyNat.two

/-- 1 + 1 = 2のMyNatにおける証明 -/
example : MyNat.add .one .one = .two := by
  rfl

/-- ゼロを右から足しても値は変わらないことの証明 -/
example (n : MyNat) : MyNat.add n .zero = n := by
  rfl
