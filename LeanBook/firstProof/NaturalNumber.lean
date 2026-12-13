inductive MyNat where
  /-- 0 -/
  | zero
  /-- 後者関数-/
  | succ (n : MyNat)

#check MyNat.zero

#check MyNat.succ
