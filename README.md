# MoonBit Sandbox

フロントは MoonBit の JavaScript ターゲット、サーバーは MoonBit のネイティブターゲットで動きます。画面のボタンを押すと `GET /api/status` を呼び、MoonBit サーバーから返った JSON を表示します。

## 起動

[MoonBit 公式インストール手順](https://www.moonbitlang.com/download/)で MoonBit 1.0 RC1 以降をインストールし、リポジトリのルートで実行します。

```sh
moon build --target js --release frontend
moon run --target native server
```

[http://127.0.0.1:3000](http://127.0.0.1:3000) を開きます。ポートを変更するには `PORT=3001 moon run --target native server` のように指定します。フロントを編集した場合は再ビルドしてサーバーを起動し直します。

| ディレクトリ | 内容 |
| --- | --- |
| `frontend/` | 画面の状態更新と HTTP クライアント。ブラウザの DOM 操作は JavaScript FFI を使用 |
| `server/` | 画面と JavaScript の配信、JSON API。標準ライブラリの `moonbitlang/core/async/http` を使用 |
| `shared/` | API のパスとレスポンス型。フロント・サーバーで共通 |

依存は MoonBit ツールチェーン同梱の標準ライブラリのみです。動作確認には `moon check --target js` と `moon check --target native` を使えます。
