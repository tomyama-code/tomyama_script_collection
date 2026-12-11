# tomyama_script_collection

自作のスクリプトをまとめたリポジトリです。

* * *

## 配布スクリプト

配布スクリプト、及びツールの一覧と概要は、 [CATALOG.md](./docs/CATALOG.md) をご覧ください。

ここでは画面キャプチャのみ貼付します。

### c -- 関数電卓スクリプト ( The Flat-Text Calculator )

![Image of the c command execution](docs/img/c.jpg)

- [POD](docs/c.md) \[ Plain Old Documentation \]
- blog:『[計算スクリプト c](https://tomyama.hatenablog.jp/entry/2025/11/16/153643)』

#### cprintf -- 計算結果を整形するスクリプト

![Image of the c command execution](docs/img/cprintf.jpg)

- [POD](docs/cprintf.md) \[ Plain Old Documentation \]

#### FTCalc.pm -- The Flat-Text Calculator 用 Perl インターフェース

![Image of the c command execution](docs/img/FTCalc.pm.jpg)

- [POD](docs/FTCalc.pm.md) \[ Plain Old Documentation \]

### cl -- 時計スクリプト

![Image of the cl command execution](docs/img/cl.jpg)

- リモート操作中にアクティブなトラフィックを維持することで TCP セッションのタイムアウトを防ぐ、Keep-Alive 機能が欲しくて作成しました。シンプルなクロック スクリプトです。
- [POD](docs/cl.md) \[ Plain Old Documentation \]
- blog:『[CLIで使える時計コマンド、cl](https://tomyama.hatenablog.jp/entry/2026/01/09/173137)』

### domsort -- ドメイン や IP アドレス の階層順に並べ替える

![Image of the domsort command execution](docs/img/domsort.jpg)

- ドメイン名，電子メールアドレス，IP アドレスのリストを、階層に従って並べ替えます。
- [POD](docs/domsort.md) \[ Plain Old Documentation \]
- blog:『[ドメインの階層順に並べ替えるコマンド、domsort](https://tomyama.hatenablog.jp/entry/2026/01/11/031654)』

### fill -- オートフィル風コマンド

![Image of the fill command execution](docs/img/fill.jpg)

- [POD](docs/fill.md) \[ Plain Old Documentation \]
- blog:『[オートフィルっぽいコマンド、fill](https://tomyama.hatenablog.jp/entry/2025/12/19/131224)』

### holiday -- 次の休日はいつか？などを確認するためのスクリプト

![Image of the fill command execution](docs/img/holiday.jpg)

- clスクリプトが参照している休日データのファイル（cl.holiday）を閲覧できるようにする為に書いたスクリプトです。
- [POD](docs/holiday.md) \[ Plain Old Documentation \]
- blog:『[日本の祝日を確認するコマンド、holiday](https://tomyama.hatenablog.jp/entry/2026/01/10/000000)』

### mark -- パターンに一致する部分をマーカーペンのように強調表示

![Image of the mark command execution](docs/img/mark.jpg)

- [POD](docs/mark.md) \[ Plain Old Documentation \]
- blog:『[検索にマッチした行の前後を表示する](https://tomyama.hatenablog.jp/entry/2022/09/29/235346)』

### timezone_id -- タイムゾーンIDなどを表示する

![Image of the timezone_id command execution](docs/img/timezone_id.jpg)

- [POD](docs/timezone_id.md) \[ Plain Old Documentation \]
- blog:『[タイムゾーンIDなどを表示するコマンド、timezone_id](https://tomyama.hatenablog.jp/entry/2026/08/28/070328)』

* * *

## インストール方法

利用者はインストール方法を選べます。

### 方法 1: `./configure && make install`
```sh
./configure
make install
```
!!! `make install` は、ユーザー環境に応じて `sudo make install` とするか、
システムではなく、ユーザー固有のパスに置くなどの工夫をしてください。 !!!

↓ホームディレクトリのbin配下に置く例。

```sh
./configure --bindir=${HOME}/bin
make install
```

### 方法 2: 自分でパスを通す
```sh
git clone https://github.com/tomyama-code/tomyama_script_collection
cd tomyama_script_collection/bin
export PATH="$PWD:$PATH"
```

### 方法 3: 一部を手動でコピーする
お好みの方法で、必要なスクリプトを `$PATH` の通ったディレクトリに配置してください。

```sh
例）
curl -o /usr/local/bin/fill 'https://raw.githubusercontent.com/tomyama-code/tomyama_script_collection/refs/heads/main/fill'
chmod +x /usr/local/bin/fill
```

* * *

## テスト

このリポジトリには簡単なテストが含まれています。
基本的には Perl のコアモジュール（ `Test::More` など ）のみを使っています。
テストだけではなくカバレッジを計測する場合は、`Devel::Cover` も必要です。

```sh
make check
```

必須ではありませんが、開発や動作確認の際に利用できます。
また、テストを参照する事で、使い方の参考にもなるかもしれません。

* * *

## ディレクトリ構造

配布するスクリプトは、テスト用のスクリプトとドキュメントを持っています。
そして、それらのファイルは、それぞれ、"tests", "docs"ディレクトリに置いています。

![ディレクトリ構造図](docs/img/README_dir_struct.svg)

"tools"ディレクトリには、このプロジェクトを管理する為のツールが入っています。
例えば、"docs"配下のドキュメントを出力するスクリプト等です。
"tools"ディレクトリのスクリプトは、開発を目的にして作成しました。
ユーザーが意識する必要はありません。

"docs"内のドキュメントの一覧を [CATALOG.md](./docs/CATALOG.md) にまとめています。
最初に参照するドキュメントとしてご利用ください。

* * *

## 既知の問題（Known Issues）

### c -- 関数電卓スクリプト ( The Flat-Text Calculator )

#### リストを返す式同士の演算が正しく評価されない
リストを生成する関数（`linstep` など）同士を演算子（`/` など）で結合した際、期待しない結果（不完全なリストなど）が返される不具合があります。

**再現例:**
```text
\$ ./c 'linstep( 5, -1, 3 ) / linstep( 3, -1, 3 )' -v
linstep( 5, -1, 3 ) = ( 5, 4, 3 )
linstep( 3, -1, 3 ) = ( 3, 2, 1 )
2 / 1 = 2
Formula: 'linstep( 5, -1, 3 ) / linstep( 3, -1, 3 ) ='
    RPN: '# 5 -1 3 linstep # 3 -1 3 linstep /'
 Result: ( 5, 4, 3, 3, 2 )
```

**技術的なメモ・今後の課題:**
- `/` を処理する時点で、左オペランド（`linstep`）が「リスト」と「スカラ」のどちらなのかを動的に判別する仕組みが必要。
- 演算子、もしくはリストに `#`（終端）の概念を導入する案を検討中。

* * *

## 開発者向け情報

docsディレクトリの [Developer_Manual.md](docs/Developer_Manual.md) を参照してください。

* * *

## ライセンス

本リポジトリのスクリプトは **BSD 2-Clause License** の下で配布されています。
詳細は [LICENSE](./LICENSE) ファイルをご覧ください。


このリポジトリ内の自作スクリプトは BSD 2-Clause ライセンスで公開しています。

なお、GNU Autotools により生成される補助スクリプト
（例: `install-sh`, `missing`, `test-driver` など）が同梱されています。
これらのファイルは、それぞれのファイル先頭に記載されたライセンス
（例: GPL など）に従います。
当リポジトリの BSD 2-Clause ライセンスの対象外です。
