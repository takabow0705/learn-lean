# NaturalNumber.lean の質問と回答

対象ファイルは [NaturalNumber.lean](../../LeanBook/firstProof/NaturalNumber.lean)。

## VS Code で `#check` に波線が付くのはなぜ？

保存済みのファイルを Lean 4.36.0 で確認したところ、3つの `#check` はすべて通り、エラーや警告は出なかった。波線にカーソルを合わせて `MyNat.zero : MyNat` のような表示が出るなら、それは式の型を知らせる `#check` の実行結果。実際の VS Code 上の表示は未確認。

`#check MyNat.succ .zero` では、`MyNat.succ` の引数の型から `.zero` が `MyNat.zero` と解釈され、`MyNat.zero.succ : MyNat` と表示される。

## `.one` や `.two` を Lean はどう読み取る？

`.one` と `.two` は名前空間を省略する記法。このファイルでは `def MyNat.one` と `def MyNat.two` が名前を定義しており、Lean はその位置で期待される型から `MyNat` を補う。

`MyNat.add .one .one = .two` では、`MyNat.add` の両引数が `MyNat` 型なので、2つの `.one` は `MyNat.one` になる。左辺の型も `MyNat` であり、等式の両辺は同じ型なので、右辺の `.two` は `MyNat.two` になる。

## `#reduce` はラムダ計算の β 簡約に相当する？

`#reduce` は β 簡約を含む複数の規則を使って、項を簡約した結果を表示する。たとえば、次の例では関数本体の `x` に `MyNat.zero` を代入する。この一歩が β 簡約。

```lean
#reduce (fun x : MyNat => MyNat.succ x) MyNat.zero
-- MyNat.succ MyNat.zero
```

足し算の例では、定義を展開する δ 簡約と、コンストラクタに応じて `match` の分岐を選ぶ ι 簡約も使う。

## 27 行目の足し算を β 簡約の記法で追うと？

`#reduce MyNat.add .one .one` を追う。ここでは `A = MyNat.add`、`S = MyNat.succ`、`Z = MyNat.zero`、`O = MyNat.one` と略す。`O` の定義は `S Z`。関数本体の `match` 式を `B(m, n)` と書く。

```text
A = λm. λn. B(m, n)

B(m, n) = match n with
          | Z   => m
          | S k => S (A m k)
```

関数適用は左結合なので、`A O O` は `(A O) O` と読む。

```text
A O O
  →δ ((λm. λn. B(m, n)) O) O
  →β (λn. B(O, n)) O
  →β B(O, O)
  →δ B(O, S Z)
  →ι S (A O Z)
  →δ S (((λm. λn. B(m, n)) O) Z)
  →β S ((λn. B(O, n)) Z)
  →β S (B(O, Z))
  →ι S O
  →δ S (S Z)
```

最初の `match` では `S k` の枝を選び、`k` に `Z` を代入する。再帰呼び出しでは第2引数が `Z` なので、第1引数 `O` を返す。最後に `O` を展開すると、Lean の表示は `MyNat.succ (MyNat.succ MyNat.zero)` になる。

## 参考文献 — ラムダ計算の基礎を学べる公開資料

- 萩野達也（慶應義塾大学）『情報数学 第7回 ラムダ計算』。スライド3〜8で、λ記法、カリー化、自由変数と束縛変数、α変換、β簡約を学べる。上の `λm. λn. B(m, n)` や `(A O) O` の読み方を確認するなら、スライド4〜5が対応する。[講義スライド PDF](https://web.sfc.keio.ac.jp/~hagino/mi15/07-ppt.pdf#page=3)
- 亀山幸義（筑波大学）『計算論理学』講義資料。第2章「ラムダ記法と（型のない）ラムダ計算」の §2.1〜2.4 で、構文、変数の束縛、α同値、代入とβ簡約を順に扱う。型付きラムダ計算は第5章。[講義ノート PDF](https://www.cs.tsukuba.ac.jp/~kam/lecture/complogic2015/main.pdf#page=6)
- Peter Selinger（Dalhousie University）, *Lecture Notes on the Lambda Calculus*（英語）。第2章の §2.1〜2.5 で、構文から代入、β簡約、β同値までを定義と例で確認できる。[講義ノート PDF](https://arxiv.org/pdf/0804.3434#page=11)

## β簡約では、どの引数がどの変数に対応する？

β簡約の一歩は `(λx. M) a →β M[x := a]`。関数本体 `M` で、この `λx` が束縛する `x` の出現を引数 `a` で置き換える。引数は任意の項で、簡約の結果が関数になることもある。

関数適用は左結合なので、`(λx. λy. f x y) a b` は `((λx. λy. f x y) a) b` と読む。`x` は先に書かれた引数 `a` に、`y` は次の引数 `b` に対応する。ここでは `a` と `b` に自由変数がないとする。

```text
((λx. λy. f x y) a) b
  →β (λy. f a y) b
  →β f a b
```

この例で `a` だけを渡すと、結果は `λy. f a y` という関数になる。引数と変数の対応は括弧の構造で決まる。式の中に簡約できる箇所が複数ある場合、どこから簡約するかは評価戦略で決まる。
