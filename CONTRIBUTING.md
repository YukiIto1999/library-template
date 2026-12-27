# CONTRIBUTING

この文書の読み手は、このリポジトリを変更する開発者である。

## 開発環境

devenv が言語の道具と検証の入口を管理する。
作業前に、リポジトリの root で `devenv shell` を実行する。
direnv を使うなら、初回に `direnv allow` を実行すると、root へ移るだけで同じ環境になる。

## 構成

| path | 内容 |
| --- | --- |
| `src/` | {{公開するライブラリのコードと、その分け方}} |
| `tests/` | {{テストの分け方}} |

## 検証

検証の入口は [`devenv.nix`](./devenv.nix) に定義し、リポジトリの root で `devenv shell -- <入口>` として実行する。

| 入口 | 目的 | 実行する時点 |
| --- | --- | --- |
| `verify` | 作業中の確認 | 変更した内容を確かめるとき |
| `verify-push` | 受入 | `develop` へ統合する候補とリリースする候補に一度 |
| `scan-dependencies` | 既知の脆弱性の照合 | 依存を変えたとき（`verify-push` が走らせる）とリリースの前 |

受入は `verify-push` が決める。
受入はコミット済みの内容に対して走らせ、未コミットの変更か未追跡のファイルがあれば失敗する。
同じ内容に対して繰り返さない。

依存の既知の脆弱性は、lock file を OSV と照合する `scan-dependencies` だけで判定する。
依存を変えたときは、書き換わった lock file を同じコミットに含める。
リリースした版に後から見つかった脆弱性は、毎週の workflow（`.github/workflows/osv-scheduled.yml`）が最新のリリースタグを照合して見つけ、修正した版のリリースで直す。
公開リポジトリの定時の workflow は、60 日間リポジトリに活動が無いと GitHub が止める。
止まったかどうかは `gh workflow list --all` で確かめ、`gh workflow enable osv-scheduled.yml` で再開する。

## ブランチ

統合ブランチは `develop`、リリースブランチは `main` である。
変更は `develop` から枝を切り、作業後に `develop` へ戻す。
`main` へは直接コミットしない。

ブランチ名には、コミットの型と同じ prefix を付ける。

| prefix | 用途 |
| --- | --- |
| `feat/` | 機能追加 |
| `fix/` | バグ修正 |
| `refactor/` | 挙動を変えない構造改善 |
| `docs/` | ドキュメント |
| `test/` | テスト |
| `style/` | 挙動に影響しない表記の統一 |
| `chore/` | 雑務・依存更新・リリース準備 |
| `build/` | ビルドと検証の構成 |
| `ci/` | CI 設定 |

## コミット

コミットの件名は `型: 要約` の一行で書き、型はブランチの prefix に揃え、本文は付けない。
要約の書き方は、[README](./README.ja.md#アーキテクチャの標準) が宣言する architecture-standard の `means/git.md` の「コミットの件名には、変更の対象と、そこで成り立つ結果を書く」と `principles/documentation/sentence-endings.md` に従う。
一つのコミットには一つの関心だけを含め、無関係な変更は分ける。
`Co-authored-by` のような自動生成の痕跡は残さない。

## マージ

`develop` へは `--no-ff` でマージし、マージコミットの件名も一行で `chore: <作業名>の枝の統合` と書く。
作業ブランチは、マージした後に削除する。

## 文書

公開する文書は、README（英語）、README.ja（日本語）、CHANGELOG（英語）、CONTRIBUTING、SECURITY、LICENSE である。
README は英語版を正本とし、日本語版を同じ変更で正本に合わせる。
日本語の文書は、architecture-standard の `principles/documentation/sentence-endings.md` に従い、段落と箇条書きを句点で終わる完結した文で書き、一つの文を一行に置く。
継続する読み手のための文書は `docs/` に置いて Git で追跡し、計画、調査、実験、下書きは Git の追跡対象から除外した `work/` に置く。
設計判断の理由は、`work/` だけに残さず、コード、テスト、コミット、実装コメントから辿れるようにする。

## リリース

1. `develop` から切った `chore/vX.Y.Z` の枝で、`CHANGELOG.md` の Unreleased の内容を、セマンティックバージョニングに従う該当バージョンの節へ移し、空の Unreleased の節を残す。
2. `chore: X.Y.Z のリリース準備` でコミットし、`develop` へマージする。
3. マージしたコミットで `devenv shell -- verify-push` を実行し、通ることを確かめる。
4. `main` をそのコミットへ fast-forward で進め、`git tag -a vX.Y.Z -m X.Y.Z` で注釈タグを付け、`main`、`develop`、タグをプッシュする。

パッケージレジストリへは配布せず、利用側はチェックアウトしたリポジトリのリリースタグを参照する。

### 公開した版

公開したタグは消さず、別のコミットへ付け直さない。
利用側はタグの名前で中身を固定しているので、直すときは新しい版を新しいタグで出す。

公開した版の取り下げは、タグをプッシュする所有者（YukiIto1999）が判断する。
所有者でない者が中身を作った版は、修正版を待たずに直ちに取り下げる。
重大な欠陥か脆弱性のある版は、修正版が出るまで使わせ続ける害のほうが大きいときに取り下げる。
それ以外の欠陥は取り下げず、次の版で直して CHANGELOG に書く。

取り下げるときは、タグを残したまま、README（英日）の導入の節に、取り下げた版、理由、代わりの版を書いて `main` へ出す。
脆弱性と侵害は、GitHub のセキュリティアドバイザリでも知らせる。
