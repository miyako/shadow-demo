# Shadow Lab — `miyako/shadow` の 4D デモ

[English](README.md) | **日本語**

Rust 製 `shadow-cli` を 4D コンポーネントに包んだ
[`miyako/shadow`](https://github.com/miyako/shadow) を操作する 4D フォームです。
6 種類のシャドウを生成しながら、コンポーネントが返す内容をそのまま画面に出します。

![動作中の Shadow Lab](Documentation/images/shadowlab-runtime.png)

## このデモで見せていること

| 見どころ | 画面上の場所 |
| --- | --- |
| `drop` / `contact` / `curved` / `long` / `perspective` / `inner` の 6 種類 | `TYPE` ドロップダウンと下部のプリセット・ギャラリー（参照用で、クリック対象ではありません） |
| ルーラーは数値を書いているだけ — その数値がそのまま CLI のオプションになる | `BLUR σ` / `OPACITY` / `OFFSET` / `ANGLE` / `DEPTH` / `SHADOW COLOUR` |
| 1 回の操作で 2 パス（合成画像と影レイヤー単体） | ステージ画像と `SUBJECT (alpha)` / `SHADOW LAYER` プレビュー |
| 結果はブラックボックスではなく封筒（`ok` / `width` / `height` / 所要時間 / 送ったオプション JSON） | `WHAT THE COMPONENT RETURNED` パネル |
| エラーはダイアログではなくデータ（`type: glow` は `{ok:false; error:{code:"E_ARGS"; message}}`） | `Break it` |
| 押すたびにプロセスが起動する — そのコストを隠さず表示 | ステータス行 |
| プリセットを順に流す簡易ツアー | `Auto tour` / `Random` / `SET TIMER` |
| 外観: 画面の余白やカードは OS のライト／ダークに追随し、影を描くステージは追随しない | `Project/Sources/styleSheets.css`（下記） |

フォームは 1160 × 780 の固定サイズです。UI 文言は英語のみです
（影の種類名やオプション名は CLI の語彙であり、翻訳対象にしていません）。

## 外観（ライト／ダーク）

ウィンドウの外観は macOS のライト／ダーク設定に追随します。ページ・カード・キャプション・
入力欄の色は `Project/Sources/styleSheets.css` の `prefers-color-scheme` で定義し、フォームの
`colorScheme` プロパティは設定しないまま（＝ OS に従う）にしています。どちらの分岐を使うかは
4D が**フォームを開いた時点**で決めるため、外観の変更は次にフォームを開いたときから反映されます。

次の 2 か所だけは、どちらの外観でもライト（白）に固定しています。そこに載るのは「ほぼ黒い影」で、
影そのものを判断できる下地が必要だからです。

- 描画ステージ（`#FFFFFF`）— ダークな枠の中のダークな影は、このデモが測っているものを見えなくします
- 下部の 6 つのサムネイル — それぞれ `background: #FFFFFF` で描画するので、下地は画像と一緒に運ばれ、
  背後のパネル色に依存しません

| ライト | ダーク |
| --- | --- |
| ![ライト外観の Shadow Lab](Documentation/images/shadowlab-runtime.png) | ![ダーク外観の Shadow Lab](Documentation/images/shadowlab-runtime-dark.png) |

## 必要なもの

- 4D 21.x（21.2 LTS 100694 / 21.3 LTS 100715 で確認）
- ヘッドレス自己テストを使う場合は同じインストールの `tool4d`

## IDE で開く

```bash
git clone https://github.com/miyako/shadow-demo.git
cd shadow-demo
./scripts/stage_component.sh     # 固定したリリースを配置（+ パッチ、下記参照）
```

そのうえで `Project/ShadowDemo.4DProject` を開きます。`onStartup` が Shadow Lab を
表示し、すでに開いていれば既存ウィンドウを再利用します。

初回起動時、コンポーネントの読み込み中に「シンタックスエラー」のダイアログが出ます。
**続ける**を選べばデモは通常どおり動作します。原因はデモ側ではなくリリース側です
（[Documentation/findings.md](Documentation/findings.md) の 8 番）。

`scripts/stage_component.sh` は依存関係の通常の使い方ではなく、初回の準備手順です。
依存関係の正は `Project/Sources/dependencies.json` で、IDE が自動取得します。この
スクリプトが必要なのは、リリース `0.3.1` が「成功を返す」ために 5 行の修正を要する
ためです（下記「既知の問題」と [Documentation/findings.md](Documentation/findings.md)
を参照）。固定バージョンを上げたときは再実行してください。

## ヘッドレス自己テスト

```bash
./scripts/selftest.sh                    # コンパイル検査 + 実行時ケース
./scripts/compile.sh                     # コンパイル検査のみ
SKIP_COMPILE=1 ./scripts/selftest.sh     # 実行時ケースのみ
TOOL4D="/Applications/4D 21.3 LTS (100715)/tool4d.app/Contents/MacOS/tool4d" ./scripts/selftest.sh
```

`scripts/compile.sh` が先に `Compile project` を実行します。インタープリタも
`4dlsp check-syntax` も見逃す不具合（`Value type($v)=Is number` のような未定義の
変数、引数 1 つの `Round`、`Compiler` メソッドの無いフォーム変数など）を報告するのは
このパスだけです。findings.md の 9 番は、コンパイラだけが示した「静かに間違った値を
返す」不具合です。

```
  ok   generate/drop                   18486
  ok   generate/contact                57345
  ok   generate/curved                 21926
  ok   generate/long                   34113
  ok   generate/perspective            25339
  ok   generate/inner                  44546
  ok   shadowOnly/drop                 18046
  ok   reject/glow                           invalid --type: unknown shadow type: glow
  ok   generatePicture/drop
  ok   fields/presets

compile success=True errors=0 warnings=0

0.3.1 | 10 cases | failed 0 | 126 ms
```

`ShadowDemo_SelfTest` は全プリセットをファイルモードで実行し、封筒と書き出された PNG
を検査し、不正な種類が例外ではなく封筒として返ることを確認し、プリセット → 入力欄の
対応を数値で照合します（`fields/presets`）。ヘッドレス環境が
PNG をデコードできない環境では、ピクチャモードのケースを
*skipped* として報告します。JSON レポートは `output/selftest.json` に出力されます。

`--skip-onstartup --dataless` で実行します。デモはデータを保存しないためデータ
ファイルは不要です。

## 既知の問題: 固定したリリースはそのままでは成功しない

`miyako/shadow` `0.3.1`（現行リリース）は、成功した `generate()` / `shadowOnly()` を
すべて `invalid_protocol / "Invalid CLI response envelope"` で拒否します。
`_validEnvelope` の幅・高さの検査が反転しており、正しい封筒が検証を通りません。
`scripts/stage_component.sh` は配置したコピーに
[`Documentation/patches/shadow-0.3.1-envelope.patch`](Documentation/patches/shadow-0.3.1-envelope.patch)
を適用し、プライベートなフォークではなくリリース版に対してデモが動くようにします。

もう 1 件、目に見えるが実害のない不具合があります。リリースのソースがコンパイラを
通らないため、IDE を開くとコンポーネントの「シンタックスエラー」ダイアログが出ます
（8 番）。**続ける**を選んでください。インタープリタ実行には影響せず、自己テストが
その証拠です。

さらに 2 件の `0.3.1` の不具合を記録していますが、このデモでは使いません（ピクチャ
モードを呼ばず、負の数値も送らないため）。`generatePicture()` はどのインストール済み
ビルドでも動作せず、負の数値オプションは `clap` に拒否されます。3 件とも
[Documentation/findings.md](Documentation/findings.md) にまとめています。

## プロジェクト構成

```
Project/ShadowDemo.4DProject          プロジェクトファイル（compatibilityVersion 2100）
Project/Sources/dependencies.json     依存関係の宣言（miyako/shadow 0.3.1）
Project/Sources/Forms/ShadowLab/      唯一のフォーム（form.4DForm + method + ObjectMethods）
Project/Sources/Methods/              ShadowDemo_* ヘルパーと起動メソッド ShadowLab_Open
Project/Sources/DatabaseMethods/onStartup.4dm
Resources/demo/                       題材画像（card / badge / star / wordmark / eyebrow）
scripts/stage_component.sh            固定リリースの取得とパッチ適用
scripts/compile.sh                    プロジェクト全体のコンパイル検査
scripts/selftest.sh                   コンパイル検査 + ヘッドレス自己テスト
scripts/make_assets.py                Resources/demo/*.png の再生成
scripts/capture.sh                    上のスクリーンショットの再取得（4D 本体を使用）
Documentation/findings.md             途中で踏んだ制約・不具合・回避策
```

すべての UI 操作は `ShadowDemo_Apply` に集約されます。オプションの組み立て
（`ShadowDemo_Options`）、レンダリング（`ShadowDemo_Render`）、表示
（`ShadowDemo_Present` / `ShadowDemo_Describe`）の順に流れます。ヘッドレス自己テストも
同じ `ShadowDemo_Render` をファイルモードで呼ぶため、フォームとテストが乖離しません。

## クレジットとライセンス

`miyako/shadow` と `shadow-cli` は MIT ライセンス（© Keisuke Miyako）。このデモ
プロジェクトも MIT ライセンスです — [LICENSE](LICENSE) を参照してください。
