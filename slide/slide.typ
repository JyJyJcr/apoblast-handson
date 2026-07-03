#import "@preview/touying:0.7.4": *
#import "@preview/cetz:0.5.2"
#import "@preview/rubby:0.10.2"
#import "@preview/physica:0.9.8": *
#import "@preview/numbly:0.1.0": numbly
#import themes.university: *
#import "@preview/theorion:0.6.0": *

//#import "@preview/wrap-it:0.1.1": wrap-content
#import "@preview/cades:0.3.1": qr-code

#import cosmos.clouds: *
#show: show-theorion

#set-inherited-levels(0)
//#set-zero-fill(true)
//#set-leading-zero(true)
#set-theorion-numbering("1")

#show: university-theme.with(
  aspect-ratio: "16-9",
  // align: horizon,
  //config-common(new-section-slide-fn: none),
  //config-common(frozen-counters: (theorem-counter,)),  // freeze theorem counter for animation
  config-info(
    title: [
      データ駆動型方程式探索のための対称性に基づく候補項フィルタリング
    ],
    //subtitle: [Rust製のテンソルネットワークライブラリ],
    author: [横倉 淳也],
    date: datetime(year: 2026, month: 7, day: 3),
    institution: [東京大学 大学院理学系研究科 物理学専攻],
    logo: box(baseline: 0.4em, height: 1.5em, image("logo_symbol.svg", width: auto, format: "svg", height: auto)),
  ),
  // header: self => utils.display-current-heading(
  //   setting: utils.fit-to-width.with(grow: false, 100%),
  //   depth: self.slide-level,
  // ),
  //header-right: self => self.info.logo,
  config-common(show-bibliography-as-footnote: none),
)

#show link: underline

#let ruby = rubby.get-ruby(auto-spacing: true)

#show math.equation: set text(font: ("New Computer Modern Math", "Hiragino Sans"))
#show raw: set text(font: ("Menlo", "Hiragino Sans"), lang: "en")
#set text(font: "Hiragino Kaku Gothic ProN", size: 20pt, lang: "ja")

#let vec(x) = $arrow(#x)$
#let Rset = $bb(R)$
#let Cset = $bb(C)$
#let suppl(body) = (
  text(fill: black.transparentize(50%))[(#body)]
)

// NONCOMP

#slide[
  #align(center)[#box(height: 100%)[
      #link("https://github.com/JyJyJcr/apoblast-handson/blob/main/slide/slide.pdf")[#qr-code(
        "https://github.com/JyJyJcr/apoblast-handson/blob/main/slide/slide.pdf",
        height: auto,
      )]
      スライドリンク
    ]
  ]
]

#title-slide(
  title: "データ駆動型方程式探索のための
対称性に基づく候補項フィルタリング",
  logo: none,
)

= 自己紹介 <touying:skip>

== 自己紹介

#box(inset: (top: 0.5em))[#ruby[よこくら][横倉] #ruby[じゅんや][淳也]]: 東京大学 大学院理学系研究科 物理学専攻 藤堂研究室 M2
- 計算物理系の研究室 #suppl[なのにサブコースは物性理論]

=== 関心分野

1. テンソルネットワーク
2. 分散型並列計算
3. モンテカルロ法

// === 趣味

// - セルフサーバホスティング
// // - Recently the dynamic DNS service was very unstable
// // - bought a domain and set up with *cloudflare*
// - Nix (宣言的で再現性のあるパッケージマネジャ)
// - ネタツイ

// == Recent Activities

=== 最近の研究

- アイソメトリックテンソルネットワークの並列計算
- テンソルネットワークの`Rust`ライブラリ (#link("https://github.com/todo-group/tensory")[`todo-group/Tensory`]) #box(baseline: 0.4em, height: 1.5em, image("tensory.svg", height: 30pt, format: "svg", width: auto))

- *データ駆動型方程式探索のための対称性に基づく候補項フィルタリング*\
  (with #link("https://lab.kaztake.org/index.html")[竹内]先生, 今日の話題)




















// NONCOMP

= データ駆動型方程式探索

== データ駆動科学 (Data-driven Science)

#suppl[あまり詳しくないので、間違っているかもしれない]

- データから現象を理解・予測・モデル化することを目指す研究分野

#cols(columns: (1fr, 1fr), gutter: 1em, lazy-layout: true)[
  / 従来のモデリング:
    - データを観察
    - 物理的直観からモデルを構築
    - モデルとデータを照合・比較
    - 修正 (以下、繰り返し)
][
  / データ駆動型 (典型例):
  - データを取得
  - なんらかのアルゴリズムにかける
  - *予測モデル*を構築
]

- 予測モデルの性能が良ければブラックボックスでもよいという実用的立場もある
  - ニューラルネットワークなどの機械学習モデル

=== 方程式探索

特に、系の*支配方程式*を推定することを目指す
- *解釈可能* (interpretable) かつ *簡潔* (parsimonious) な表現を与えることを重視

== 代表的な手法

#cols(columns: (2fr, 1fr), gutter: 1em, lazy-layout: true)[
  === SINDy (Sparse Identification of Nonlinear Dynamics) @brunton2016sindy

  - 選択した関数ライブラリの線形結合で支配方程式を表すと仮定し、スパース推定で重要な項だけを選ぶ
  - 変種や改良版がいろいろある
    - PDE-FIND @rudy2017pdefind
    - Weak SINDy @messenger2021weak
][
  #image("brunton_fig.pdf", width: 100%, format: "pdf", height: auto)
]

==== SINDyの手順

- $vec(x)$の時系列データ$vb(X)=(vec(x)_1, vec(x)_2, ..., vec(x)_N)$を観測する
  - 観測データから関数ライブラリをデータベクトルに変換
    - $y^3 -> (y_1^3, y_2^3, ..., y_N^3)$, $sin(x) -> (sin(x_1), sin(x_2), ..., sin(x_N))$
  - $dot(vb(X))=frac(1, Delta t)(vec(x)_2 - vec(x)_1, ..., vec(x)_N - vec(x)_{N-1})$ を関数ライブラリでスパース近似
  - $dot(vb(X)) approx Theta(vb(X)) Xi$ になる係数 $Xi$が求まる
// $
//   "find sparse" Xi "for"
// $



// - *Pros:* Highly interpretable; yields explicit, parsimonious symbolic equations.
// - *Cons:* Extremely sensitive to noise; relies heavily on the pre-defined function library.

#pagebreak()

=== シンボリック回帰 (Symbolic Regression) @schmidt2009distilling @udrescu2020aifeynman

- シンボリックな表現を直接探索する手法
- 表現木を構築し、いくつかの探索手法で最適化する

=== ニューラルネットワーク (Neural Networks) @raissi2019pinns @long2017pdenet

#suppl[厳密な意味での方程式探索ではないが、比較対象として紹介]

- ニューラルネットワークを用いて、未知の連続関数を近似する手法
  - 支配方程式の解を学ぶ
  - 時間発展を学ぶ
  - etc...

// - *Pros:* Exceptional expressive power; handles highly nonlinear, complex, and high-dimensional spaces easily.
// - *Cons:* Functions as a "black box"; does not output human-readable equations and lacks inherent physical guarantees.


== 問題点: 物理的制約の違反

- 推定結果が物理的でない(既知の物理法則を満たさない)ことがある
- ノイズ、データ不足、探索空間の不十分さが推定を妨害し、拍車をかける

#example(`PySINDy`)[
  #link("https://pysindy.readthedocs.io/en/latest/")[`PySINDy`] をノイジーな2次元乱流データに適用した例
  $
    dot(v) & = -0.680 v_x + -9.358 v_y + -5.361 u_x + -1.088 u_y + ... \
    dot(u) & = -1.375 v_x + -2.105 v_y + -3.093 u_x (+ 0.000 u_y) + ...
  $

  左辺は回転・鏡映対称性を持つはずだが、右辺はそれを満たしていない
]

既知の物理制約を取り込みながら推定したい (*Physical-Informed*)

== 対称性を取り込む手法

=== 既存の手法

1. 探索空間を制限 @Gurevich_Golden_Reinbold_Grigoriev_2024
  - 多くは手作業で行われており、特に高次高階では大変
2. 最適化の過程で対称性を満たす状態に射影 @Karniadakis2021
  - 重めの処理が毎イテレーション入る
3. 損失関数に対称性のペナルティを加える @Karniadakis2021 @raissi2019pinns
  - 絶対に満たすと保証できない
  - ハイパーパラメータの調整が必要
4. 内部表現をはじめから縛っておく (equivariant network) @equivariantNN
  - ニューラルネットワークの内部表現を対称性に従うように設計する
  - ある程度調べられている対称性でないと設計が難しい

=== 提案手法 @yokokura2026symmetryinformedtermfilteringcontinuum:

#align(center)[ *探索空間を機械的に狭める* ]












= 理論

== 状況設定

微分方程式で記述されるような系を取り扱えるような枠組みを考える\

=== 物理系の表現

#assumption[
  系は $d$ 次元空間 $vec(x) in Rset^d$ 上の $n$ 成分場 $vb(u): Rset^d -> Rset^n$ で表現される
  #footnote[
    以下、上付き矢印 $vec(r)$ は座標としてのベクトル、太字 $vb(f)$ はそうでないベクトル
    #footnote[
      ここでの"ベクトル"は実数のタプルの意味(変換性を含意しない)
    ]
  ]
]

- 実際には空間や場の値域を他の多様体に置き換えられる#suppl[はず]
  - $Rset$ を $Cset$ にもできる#suppl[これはおそらくできる]
- 考え方
  - 系を表現する全てのパラメータを1つの対象に押し込める
  - パラメータは当然複数(無限に)あるので、添字をつける
  - 添字のうち、離散的な部分は場の成分として、連続的な部分は座標として扱う
    - $(Rset^d -> Rset^n) tilde.equiv ((Rset^d times {1, 2, ..., n}) -> Rset)$ の対応関係

#example(title: "3次元三体問題")[
  時刻 $t in Rset$ における3体の位置 $vec(x)_1(t), vec(x)_2(t), vec(x)_3(t)$

  これを
  $
    vb(u)(t) = (vec(x)_1(t), vec(x)_2(t), vec(x)_3(t)) in Rset^(3 times 3)
  $
  すなわち、$vb(u) :Rset^1 -> Rset^9$ と、1次元空間上の9成分場として扱う
]

#example(title: "2次元流れ場")[
  時刻 $t in Rset$、位置 $vec(x) in Rset^2$ における流速 $vec(v)(t,vec(x))$

  まとめて
  $
    vb(u)(t, vec(x)) = (u_x (t, vec(x)), u_y (t, vec(x))) in Rset^2
  $
  すなわち、$vb(u) :Rset^3 -> Rset^2$ と、3次元空間上の2成分場として扱う
]

#pagebreak()

=== 方程式

- 任意の表現 $vb(u): Rset^d -> Rset^n$ が考えている系で妥当な表現とは限らない
- 何らかの*法則*を満たしているものだけが物理的である
- 法則は一般には*微分方程式*で記述される#footnote[$dot(f)(t) = f(t - T)$ のような差分方程式は扱えない(扱わない)]

#assumption[
  物理的な表現の集合 $cal(S) subset (Rset^d -> Rset^n)$ が、ジェット(jet) #footnote[ほとんど座標、場の値、場の微分をまとめたものと考えてよい]
  $ j_(vec(x))(vb(u))=(vec(x), vb(u)(vec(x)), vec(partial) vb(u)(vec(x)), ...) in cal(J)(Rset^d,Rset^n) $ を受け取る関数 $vb(F): cal(J)(Rset^d,Rset^n) -> R^m$ の零点集合として表せる:
  $
    vb(u) in cal(S) <=> (forall x in Rset^d, vb(F)(j_(vec(x))(vb(u))) = vb(0))
  $
]

#pagebreak()

- $vb(F)(vec(x), vb(u)(vec(x)), vec(partial) vb(u)(vec(x)), ...) = vb(0)$ がよく見る"一般化された"微分方程式の定義
  - $m$ 本の方程式 $->$ $m$ 成分の関数
- 本当はジェットの階数を考える必要があるが、以下は適当に扱う
  - #suppl[普通の状況なら問題にならないだろう...多分]

#example("2次元ニュートン力学")[
  2次元ばねの運動方程式
  $
    dot.double(vec(r)) = k vec(r)
  $
  $vb(F)(t,r_x, r_y, dot(r)_x, dot(r)_y, dot.double(r)_x, dot.double(r)_y) = 0$ の形式に書き直すと、$vb(F): Rset^8 -> Rset^2$ は#footnote[
    本当は $vb(F): cal(J)^2(Rset,Rset^2) -> Rset^2$
  ]

  $
    vb(F)(t,r_x, r_y, v_x, v_y, a_x, a_y) = mat(a_x - k r_x; a_y - k r_y)
  $
]

=== 対称性

- 系に対称性があるとは?
  / 状態(表現)に対する定義: 対称変換を施しても、*状態(表現)*が変わらない\
    ... これは強すぎ
  / 系に対する定義: 対称変換を施しても、*物理的な表現の集合*が変わらない

#example[
  - 関数 $f(x)=cos(x)$ は鏡映対称 ... 鏡映変換で不変: $tilde(f)(x):= f(-x) = f(x)$
  - 微分方程式 $f(x) + f''(x) = 0$ は鏡映対称\
    ... その解 $f(x)$ を変換しても解: $tilde(f)(x) + tilde(f)''(x) = f(-x) + f''(-x) = 0$
  - 微分方程式 $f(x) + f''(x) = 0$ の解全てが鏡映対称なわけではない\
    ... $f(x)=sin(x)$ は解だが、$tilde(f)(x) != f(x)$
]

方程式探索で取り込みたい対称性は、後者の意味で言っている

#pagebreak()

#definition[
  対称変換 $cal(T)$ は、作用 $vb(u) |-> cal(T)[vb(u)]$ として定義される

  系がある対象変換の下で不変とは、$vb(u) in cal(S) <=> cal(T)[vb(u)] in cal(S)$ が成り立つことをいう

  系が対称性を持つとは、対称群 $G$ に属する全ての変換 $cal(T)$ の下で不変であることをいう:
  $
    forall cal(T) in G, thick (vb(u) in cal(S) <=> thick cal(T)[vb(u)] in cal(S))
  $

]

- 記号の濫用が多いので注意
  - 普通は対称群の要素と群作用を区別するが、ここでは同一視
- 対称群としたが、群である必要はなかったかも...?
  - 非可逆対称性がある場合もある

== 目的設定 (recap)

=== 方程式探索

- 今、物理系の*表現* $vb(u)$ とそれが持つ*対称性*はわかっている
- $vb(u)$の観測データを集めて、*方程式*(を表す関数) $vb(F)$ を推定するのが方程式探索
- 推定結果得られた $tilde(vb(F))$ が、既知の対称性を満たすようにしたい

=== 探索空間を狭めるとは

- SINDy系の手法では、候補項の集合 $f_1, f_2, dots, f_N$ をあらかじめ用意しておき、$vb(F)$ はその線形結合で表されると仮定する
  - つまり、$vb(F)$ の探索空間を $chevron.l f_1, f_2, dots, f_N chevron.r^(times.o m)$ に狭めている
- これをさらに狭めて、対称性を常に満たすようにする
  - それが線形空間になるかは非自明

もう少し問題設定をいじって扱いやすくする


== 対称変換の押し付け

- $cal(S)$ の微分方程式での表現:
  $
    vb(u) in cal(S) <=> (forall x in Rset^d, F(j_(vec(x))vb(u)) = 0)
  $
  を代入して、「対象変換$cal(T)$で不変」は
  $
    (forall x in Rset^d, vb(F)(j_(vec(x))vb(u)) = 0) & <=> (forall x in Rset^d, vb(F)(j_(vec(x))(cal(T)[vb(u)])) = 0)
  $
- ここで、$cal(T)$の作用を$vb(F)$に押し付ける#suppl[pull-back作用というらしい]\
  (というより、うまく押し付けられるような$cal(T)$だけを考える)

#definition[
  対称変換 $cal(T)$ に対して、誘導される $vb(F)$ の変換 $cal(M)_cal(T)(vb(F))$ は
  $
    forall x in Rset^d, thick forall F: cal(J)(Rset^d,Rset^n) -> Rset, thick F(j_(vec(x))(cal(T)[vb(u)])) = (cal(M)_cal(T)(F))(j_(vec(x)) vb(u))
  $
]<pullback>

== 線形方程式への帰着

- 「対象変換$cal(T)$で不変」は
  $
    (forall x in Rset^d, vb(F)(j_(vec(x))vb(u)) = 0) & <=> (forall x in Rset^d, (cal(M)_cal(T)(vb(F)))(j_(vec(x)) vb(u)) = 0)
  $
  で、 方程式 $vb(F), cal(M)_cal(T) (vb(F))$ の同値を示す問題になった\
  ($vb(u)$ の変換を気にしなくて良くなった)
- しかし、これは難しい
- 比較的簡単で、かつ有用な状況: 変換後の方程式が、変換前の方程式の線形結合

#assumption[
  対象変換 $cal(T)$ で不変な系の方程式 $vb(F)$ は、以下の条件を満たす:
  $
    exists X_(cal(T)) in "GL"(Rset^m), thick cal(M)_cal(T)(vb(F)) = X_cal(T) vb(F)
  $
]

- これは方程式が対称群の表現になっているということ

#pagebreak()

#example[
  $cal(M)_cal(T)(f_1)=f_1 + f_2, cal(M)_cal(T)(f_2)=f_2$なら

  $
    cal(M)_cal(T) mat(f_1; f_2)= mat(f_1 + f_2; f_2)= mat(1, 1; 0, 1) mat(f_1; f_2)
  $

]

- さらに
  #proposition[
    $cal(M)_cal(T)$ は関数空間に対して線形変換#footnote[@pullback から簡単に示せます]
  ]
  なので、実は$cal(M)_cal(T)(vb(F)) = X_cal(T) vb(F)$は線形方程式
- これを有限次元にして解いても良いが、一般化固有値問題になる(あんまり嬉しくない)

== 線形一次方程式への帰着

- 実際の状況では、方程式に入ることがわかっている項が少しはある
- そこで$vb(F)=vb(L)-vb(R)$、$vb(L)$は既知、$vb(R)$は未知の項として、$vb(R)$を探す問題にする
  - この書き方は今思えば不親切...\
    $vb(L)$と同じ変換性を持つように$vb(R)$を探す、といった方が適切

#assumption[
  $vb(L), vb(R)$ は、対称変換 $cal(T)$ に対して同じ変換性を持つ:
  $
    exists X_(cal(T)) in "GL"(Rset^m), thick cases(
      cal(M)_cal(T)(vb(L)) & = X_cal(T) vb(L),
      cal(M)_cal(T)(vb(R)) & = X_cal(T) vb(R)
    )
  $
]

- $cal(M)_cal(T)(vb(L)) = X_cal(T) vb(L)$ から $X_cal(T)$ を求める
- $cal(M)_cal(T)(vb(R)) = X_cal(T) vb(R)$ に代入して、$vb(R)$ に対する線形一次方程式となる
  - なので、狭められた探索空間もまた線型空間
- あとは $vb(L), vb(R), cal(M)_cal(T)$ の*関数空間を有限次元に落とせば終わり!*

== 理想と現実、とパッチ

=== 無限に存在する対象変換

- $cal(T)$ は全く有限個とは限らないので、*無限本の線形一次方程式*が出てくることもある
- パラメータがついた一次方程式を解くこともできるが、重い
- できるだけ数を減らす(無限を有限に落とす)努力をする

==== 離散群
- 群全体を生成する有限個だけ考えればよい

#example[
  二面体群 $D_n$ は、$frac(2 pi, n)$ 回転と鏡映の2つの変換で生成される
]
#example[
  離散並進群 $Z^d$ は、$d$ 個の単位並進で生成される
]

#pagebreak()

==== 連続(Lie)群

- 対象変換に連続パラメータがつく: $cal(T)(vb(theta)), vb(theta) in Rset^k$
- Lie代数の生成子を考えればよい
- これは$cal(M)_cal(T(vb(theta)))$ の $vb(theta)$ 微分を考えれば良い

#proposition[
  Lie群を成す対称変換 $cal(T)(vb(theta)), cal(T)(vb(0))="Id"$ で不変な系の方程式 $vb(F)$ は

  $
    cal(D)_k = lr(partial / (partial theta_k) cal(M)_(cal(T) (vb(theta)))|)_(vb(theta)=vb(0))
  $
  を使って
  $
    exists Y_k in "End"(Rset^m), thick cal(M)_cal(T)(vb(F)) = Y_k vb(F)
  $
  を満たす
]

#pagebreak()

=== 有限次元化で元の空間に収まらない

- $vb(R) in chevron.l f_1, f_2, dots, f_N chevron.r^(times.o m)$ だからといって、$cal(M)_cal(T)(vb(R)) in chevron.l f_1, f_2, dots, f_N chevron.r^(times.o m)$ とは限らない
  - $vb(L)$ も同様
  #example[
    例: 何にでも $x$ をかける変換 v.s. 有限次数の多項式 $1, x, x^2, dots x^N$
  ]
- それでも $cal(M)_cal(T)(chevron.l f_1, f_2, dots, f_N chevron.r)$ は有限次元なので、追加の基底を入れれば有限次元にはなる
- $vb(R)=R vb(f)$として、$cal(M)_cal(T)vb(f)=T vb(f) + D vb(g)_cal(T)$ と追加の基底 $g_(cal(T)1), g_(cal(T)2), dots, g_(cal(T)M)$ を入れて展開
- 例えば $cal(M)_cal(T)(vb(R)) & = X_cal(T) vb(R)$ は
  $
    R T vb(f) + R D vb(g)_cal(T) & = X_cal(T) R vb(f) \
           R T - X_cal(T) R = 0, & R D = 0
  $

















= 実装

== 手続き

=== 入力

- 系の表現 $vb(u)$
  - 座標セット $vec(x) = (x_1, x_2, dots, x_d)$ と、場の成分セット $vb(u)= (u_1, u_2, dots, u_n)$
- 系に課す対称変換リスト $cal(T)_1, cal(T)_2, dots, cal(T)_K$
  - 座標の変換 $vec(x) |-> vec(x)'$ と、成分の変換 $vb(u)(vec(x)) |-> vb(u)' (vec(x)')$ の以下の置換規則で記述#footnote[
      これを破ると $cal(M)_cal(T)(vb(F))$ が定義できない#suppl[
        究極的には任意の $vb(F)$ を許すようにすれば良い...?
      ]
    ]
    - $vec(x)'$ は $vec(x)$ を使ってよい
    - $vb(u)'(vec(x)')$ は $vec(x), vb(u)(vec(x)),vec(partial) vb(u)(vec(x)), dots$ を使ってよい
  - パラメータを持っても良いが、固定するか微分するか指定する必要がある
    - 自由なパラメータがないなら離散変換として扱い、そのまま処理
    - 自由なパラメータがあるなら各変数ごとに微分して処理

- 探索空間の基底 $f_1, f_2, dots, f_N$
- 既知の項 $vb(L)$ と、展開用の基底 $f'_1, f'_2, dots, f'_M$

#pagebreak()

=== 出力

- 対称性から狭めた探索空間の基底、の表現行列 $R_1, R_2, dots, R_r$
  - 基底自体は $R_i vb(f)$ で得られる
  - 探索空間自体は $chevron.l f_1, f_2, dots, f_N chevron.r^(times.o m)$ なことに注意

=== 計算の流れ

- 置換規則を $f_1, f_2, dots, f_N$ および $f'_1, f'_2, dots, f'_M$ に適用して、*有限次元表現*を得る
  - 連続パラメータがある場合は微分
- これを使って、$R$ の線形一次方程式を作る
- 解空間の基底が $R_1, R_2, dots, R_r$

== 実装ライブラリ

#align(center)[#box(height: 60%)[
  #link("https://github.com/JyJyJcr/apoblast", image("logo.svg", width: auto, format: "svg", height: 100%))
]]

- #link("https://github.com/JyJyJcr/apoblast", "https://github.com/JyJyJcr/apoblast")
- `SymPy` @sympy を用い、`Python`で実装
- 若干の高速化 (対称性制約ごとに不要な基底を削除、など)
- この後のハンズオンで使います

= 使用例

== $D_n$-不変多項式

- $x,y$ の多項式で、二面体群 $D_n$ の変換($(2 pi) / n$ 回転と鏡映)に対して不変なもの($D_n$-不変多項式)を求める
  - $D_n$-不変多項式は、$x^2+y^2$ と $Re((x+i y)^(n k))$ の多項式で表せる
  - これを正しく列挙できるか確認する

#cols(columns: (2fr, 1fr), gutter: 1em, lazy-layout: true)[
  === 設定

  - 系の表現: 座標 $x,y$、場の成分なし
  - 変換: $(2 pi) / 5$ 回転と鏡映
  - 候補項: $x,y$ の10次までの多項式
  - 既知の項: $1$
  - コード: #link("https://github.com/JyJyJcr/apoblast/blob/main/examples/demoivre.py")[`examples/demoivre.py`]
][
  #cetz.canvas({
    import cetz.draw: *

    let R = 1.5

    // 座標軸
    line((-3.0, 0.0), (3.0, 0.0), mark: (end: ">"))
    line((0.0, -3.0), (0.0, 3.0), mark: (end: ">"))
    content((3.0, 0.0), anchor: "west", [$x$])
    content((0.0, 3.0), anchor: "south", [$y$])

    // 正五角形（頂点が x 軸正方向）
    let pts = (
      (R * calc.cos(0deg), R * calc.sin(0deg)),
      (R * calc.cos(72deg), R * calc.sin(72deg)),
      (R * calc.cos(144deg), R * calc.sin(144deg)),
      (R * calc.cos(216deg), R * calc.sin(216deg)),
      (R * calc.cos(288deg), R * calc.sin(288deg)),
    )

    line(..pts, close: true, stroke: 1.2pt)

    // 頂点
    for p in pts {
      circle(p, radius: 0.05, fill: black)
    }

    // 回転矢印

    let r = 2.0

    arc(
      (calc.cos(72deg) * r, calc.sin(72deg) * r),
      radius: r,
      start: 72deg,
      stop: 144deg,
      stroke: blue + 1.2pt,
      mark: (end: ">"),
    )
    content((calc.cos(144deg) * r, calc.sin(144deg) * r), anchor: "south-east", [$r$])

    // x軸鏡映
    line((2.0, -0.5), (2.0, 0.5), stroke: red + 1.2pt, mark: (start: ">", end: ">"))
    content((2.0, 0.5), anchor: "south-west", [$s$])
  })
]
// #note[
//   の置換規則は
//   $
//     (x,y) |-> (x cos((2 pi)/n) - y sin((2 pi)/n), x sin((2 pi)/n) + y cos((2 pi)/n)), quad (x,y) |-> (x, -y)
//   $
// ]
//


#pagebreak()

=== 結果
$x^2+y^2, "Re"((x+i y)^(5 k))$からなる基底を正しく列挙した:
$
  & 1, quad (x^2+y^2)^2, \
  & x^5/5 - 2 x^3 y^2 + x y^4 quad (= 1/5 "Re"((x+i y)^5)), \
  & x^10/25 - (4 x^8 y^2)/5 + (22 x^6 y^4)/5 - 4 x^4 y^6 + x^2 y^8 \
  & (= 1/50 (x^2 + y^2)^5 + 1/50 "Re"((x+i y)^10)), quad dots
$
#note[
  得られた基底は自然な表現になるとは限らない

  以降は自然な表現になる基底に取り直している
]

== Toner-Tu 系 ($O(2),O(3)$-共変)

- 自己駆動粒子の集団運動を記述する流体モデル
  - 特に、Toner-Tu 方程式 @toner1995flocks @toner1998flocking @toner2012reanalysis
  $
    partial_t vec(v)&+lambda_1(vec(v)dot vec(nabla))vec(v)+lambda_2(vec(nabla)dot vec(v))vec(v)+lambda_3vec(nabla)||vec(v)||^2\
    &=alpha vec(v)-beta||vec(v)||^2vec(v)+D_1vec(nabla)(vec(nabla)dot vec(v))+D_T vec(nabla)^2vec(v)+D_2(vec(v)dot vec(nabla))^2vec(v)
  $

#cols(columns: (3fr, 1fr), gutter: 1em, lazy-layout: true)[
  === 設定

  - 系の表現: 座標 $x,y(,z)$、場の成分$v_x, v_y (,v_z)$
  - 変換: 連続回転、鏡映(、並進)
  - 候補項: $v_x, v_y (,v_z)$の3次、(合計で)2階微分までの多項式
  - 既知の項: $vec(v)$
  - コード: #link("https://github.com/JyJyJcr/apoblast/blob/main/examples/tonertu-2d.py")[`examples/tonertu-2d.py`], #link("https://github.com/JyJyJcr/apoblast/blob/main/examples/tonertu-3d.py")[`examples/tonertu-3d.py`]
][
  // // NONCOMP
  #suppl[#link(
    "https://lab.kaztake.org/research/bacterialturbulence/index-j.html",
  )[ここにバクテリア乱流の画像を入れたかったのだけど、利用可能なよい画像がなかった]]
]

#pagebreak()


=== 結果

Toner-Tu 方程式の項を全て列挙し、かつ同一次数(2階3次)で14個の項を出力した:
$
  vec(nabla)(vec(nabla)dot (||vec(v)||^2vec(v))), quad vec(v)times(vec(nabla)times((vec(v)dot vec(nabla))vec(v))), quad text("etc.")
$
おそらく繰り込みで除かれる項?

=== 補記

- 回転・鏡映・対称性を持つベクトル方程式の対称性は、$O(2),O(3)$-共変
- $O(n)$-共変な項は $O(n)$-不変な係数テンソルにベクトルを割り当てると得られる
- $O(n)$-不変テンソルは、epsilonテンソルとKronecker-deltaテンソルの組み合わせの線形結合で表せる

== Kardar--Parisi--Zhang 方程式

- 界面成長を記述する非線形方程式 @kardar1986kpz @takeuchi201877kpz:
  $
    partial_t h = nu vec(nabla)^2 h + frac(lambda, 2) (vec(nabla) h)^2 + eta
  $
- 各種対称性に加え、*Statistical Tilt Symmetry* (STS):
  $ t -> t, quad vec(x) -> vec(x) - lambda vec(epsilon) t, quad h -> h + vec(epsilon) dot vec(x) $
  ($vec(epsilon)$ は無限小な定数ベクトル)を持つ

#cols(columns: (3fr, 1fr), gutter: 1em, lazy-layout: true)[
  === 設定

  - 系の表現: 座標 $x,y(,z)$、場の成分$h$
  - 変換: 連続回転、鏡映、連続並進、$h$並進、STS ($lambda=1$)
  - 候補項: $h$の5次、(合計で)4階微分までの多項式
  - 既知の項: $vec(nabla)^2 h$
  - コード: #link("https://github.com/JyJyJcr/apoblast/blob/main/examples/tonertu-2d.py")[`examples/tonertu-2d.py`], #link("https://github.com/JyJyJcr/apoblast/blob/main/examples/tonertu-3d.py")[`examples/tonertu-3d.py`]
][
  // // NONCOMP
  #suppl[ここに界面成長の模式図を入れたかったのだけど、逆に実験の画像しか見つからなかった]
]


/ 結果: 既知の項を全て列挙し、さらに高次の項で非自明にSTSを満たすものを得た($lambda = 1$):
  $
    ||vec(nabla) vec(nabla) h||^2, quad
    partial_t^2 h - 2 (vec(nabla) h) dot (vec(nabla) partial_t h) + (vec(nabla) h) dot (vec(nabla) vec(nabla) h) dot (vec(nabla) h)
  $
- 1個目の項は普通の高次項 (見落としがちではある構成)
- 2個目の項は$h$の時間2階微分項をSTSを回復するように補正したもの
  - 人力で出すのは厳しかろう
  - STSを満たすが、*時間2階が効く (慣性的な) 系*で使える?
- *既知だったら教えてください*

== 評価

=== 長所

- *対称変換さえ与えれば*、あとは自動
- *高次・高階の項でも*、機械の力で列挙できる
  - 原理的には`SymPy`の計算能力の限り処理できる
  - 計算時間は常識的な範囲だとそこまで問題ではなさそう (せいぜい数分程度)

=== 短所

- *出てきた基底が見やすいとは限らない*
  - SINDyに繋げるなら問題ないが、物理的な意味を考えるときは不便
- いくつか仮定をおいている
  - 差分方程式は扱えない
  - *方程式の変換性が線形でないといけない*
    - 特に、追加の既知の方程式を使わないと同値性が言えない場合は使えない
- よく知られた対称性は理論的に処理されており、より効率的な列挙の方法がある












= まとめ <touying:skip>

=== まとめ

- 対称性の制約を線形一次方程式に落とし込み、*探索空間を機械的に狭める*
- 高次・高階の項にも利用可能で、いくつか面白い項を発見できた

=== 今後の展望

- *データ駆動手法との統合*: 事前に物理制約で探索空間を狭め、ノイズ耐性を低コストで向上させる (特に、`PySINDy`との連携)
- 数値計算との組み合わせ: シンボリック計算を部分的に数値計算で置き換え、精度を犠牲に高速化
- 無限次元・多成分系への拡張: 量子場の理論等への応用


#align(center)[#text(size: 36pt)[ご清聴ありがとうございました]]


// NONCOMP

= ハンズオン

== セットアップ

よしなにやってください

=== ハンズオン用レポジトリのクローン

```sh
git clone https://github.com/JyJyJcr/apoblast-handson.git
cd apoblast-handson
```

=== 環境構築

`pyproject.toml`があります

/ `uv`:
  ```sh
  uv sync
  ```

/ `venv`:
  ```sh
  python3 -m venv venv
  source venv/bin/activate
  pip install .
  ```

=== 学習用ノートブック

`work/*.ipynb` が学習用ノートブックです

#align(center + horizon)[#text(size: 36pt)[ここからノートブックの画面共有]]









#show: appendix

= 付録

== 参考文献

#text(lang: "en", bibliography(title: none, "ref.bib", style: "american-physics-society"))
