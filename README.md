# MoonBit Sandbox

MoonBit で書いたタスク管理アプリです。フロントは [Rabbita](https://moonbit-community.github.io/rabbita/)、サーバーは [MoonBack](https://mooncakes.io/docs/moonbitlang/moonback) を使います。タスクの追加と完了・未完了の切り替えを、SQLite に保存します。

## 起動

[MoonBit 公式のインストール手順](https://www.moonbitlang.com/download/)を参照し、MoonBit 1.0 RC1 以降を用意します。ビルドには C コンパイラと SQLite 3.37 以降の開発用ヘッダー・ライブラリも必要です。Ubuntu/Debian では `build-essential` と `libsqlite3-dev`、macOS では Xcode Command Line Tools を使います。

リポジトリのルートでビルドして起動します。

```sh
moonx scripts/build.mbtx
./dist/server
```

[http://127.0.0.1:3000](http://127.0.0.1:3000) を開くと、新しい順に最大100件を表示します。

| 環境変数 | 既定値 | 用途 |
| --- | --- | --- |
| `HOST` | `127.0.0.1` | 待ち受けアドレス |
| `PORT` | `3000` | 待ち受けポート |
| `DB_PATH` | `tasks.sqlite3` | SQLite ファイル。親ディレクトリには書き込み権限が必要 |
| `ASSET_DIR` | `dist` | HTML、CSS、ビルド済み JavaScript の配置先 |

初回起動時に SQLite ファイルとスキーマを作成します。サーバーを入れ替えるときは `DB_PATH` を永続ストレージに向けます。運用想定は単一サーバープロセスです。複数ユーザーで公開運用する場合は、認証とデータの分離が別途必要です。

## パッケージ構成

| パス | 担当 |
| --- | --- |
| `frontend/` | Rabbita のコンポーネント、状態遷移、HTTP コマンド |
| `server/` | 実行時設定、DB と HTTP サーバーの起動 |
| `server/http/` | MoonBack のルートと静的ファイル配信、API の入力検証 |
| `server/store/` | SQLite C API との接続、マイグレーション、パラメーター化 SQL |
| `shared/` | フロントとサーバーで共有する API 型 |

## API

| メソッド | パス | 処理 |
| --- | --- | --- |
| GET | `/api/status` | サーバーの稼働確認 |
| GET | `/api/tasks` | タスク一覧 |
| POST | `/api/tasks` | `{"title":"タスク名"}` で追加 |
| PATCH | `/api/tasks/{id}` | `{"completed":true}` または `false` を設定 |

## 検証

```sh
moon fmt --check
moon fmt --check scripts/build.mbtx
moon check --deny-warn --target js
moon test --deny-warn --target native
```
