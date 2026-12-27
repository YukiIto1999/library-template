# このテンプレートの使い方

`library-template` は、YukiIto1999 のライブラリに置くファイルのコピー元である。
この文書以外のファイルは、すべて新しいライブラリのリポジトリに置く形で書いてある。
コピーした後は各リポジトリのファイルになり、ここから自動で反映される仕組みは無い。

## 新しいライブラリを作る

1. GitHub の「Use this template」か、次のコマンドでリポジトリを作る。

   ```sh
   cd ~/projects/libraries
   gh repo create YukiIto1999/<リポジトリ名> --public --template YukiIto1999/library-template --clone
   cd <リポジトリ名>
   ```

2. .NET のライブラリなら、`dotnet/` の中身をルートへ重ねる。`devenv.nix` は .NET 用のものに置き換わる。

   ```sh
   cp -r dotnet/. .
   ```

   .NET でなければ、`devenv.nix` の `packages` に言語の道具を足し、`verify` と `verify-push` を定義する。
   `.gitignore`、`.gitattributes`、`.editorconfig` からは、使わない言語の節を消す。

3. テンプレートにだけ要るものを消す。

   ```sh
   rm -r dotnet TEMPLATE.md
   ```

   `README.md` の先頭の、テンプレートであることを断る引用も消す。

4. `{{` と `}}` で囲んだ箇所を書き換える。次のコマンドが何も出さなくなれば終わりである。

   ```sh
   grep -rnF '{{' . --exclude-dir=.git --exclude-dir=.devenv
   ```

   | 印 | 書くもの |
   | --- | --- |
   | `{{LIBRARY}}` | 文書に出すライブラリの名前（例: `TypeModeling`） |
   | `{{REPOSITORY}}` | リポジトリ名（例: `typemodeling-dotnet`） |
   | それ以外 | 囲みの中の説明に沿った、そのライブラリの文章 |

5. README の「システムの性質」を、そのライブラリの実際に合わせて直す。初めの値は、自分のプロセスを持たないライブラリのものである。

6. `direnv allow` か `devenv shell` で開発環境を起動し、`devenv.lock` を作る。このファイルは Git で追跡する。

7. ここまでの変更を `main` にコミットしてプッシュし、統合ブランチ `develop` を作り、脆弱性の非公開の報告を有効にする。
   `main` へ直接コミットするのは、この初回だけである。

   ```sh
   git add -A
   git commit -m 'chore: ライブラリの初期構成の追加'
   git push origin main
   git switch -c develop
   git push -u origin develop
   gh api -X PUT repos/YukiIto1999/<リポジトリ名>/private-vulnerability-reporting
   ```

## ファイルの一覧

| ファイル | コピーした後の扱い |
| --- | --- |
| `LICENSE`、`SECURITY.md` | そのまま使う。 |
| `README.md`、`README.ja.md` | 骨組みを使い、中身はライブラリごとに書く。 |
| `CONTRIBUTING.md` | ブランチ、コミット、マージ、文書、リリースの規則はそのまま使い、構成と検証の節に固有の内容を足す。 |
| `CHANGELOG.md` | 形式だけを使う。 |
| `.gitignore`、`.gitattributes`、`.editorconfig` | 使わない言語の節を消し、固有の行を足す。 |
| `.envrc`、`devenv.yaml` | そのまま使う。`devenv.yaml` には上流のライブラリの固定を足す。 |
| `devenv.nix` | 言語の道具と検証の入口を足す。 |
| `.github/ISSUE_TEMPLATE/`、`.github/pull_request_template.md` | 印だけを書き換える。 |
| `.github/workflows/osv-scheduled.yml` | そのまま使う。リリースのタグが無い間は、照合せずに成功で終わる。 |
| `dotnet/` | .NET のライブラリのビルドの設定。ルートへ重ねて使う。 |

## テンプレートを変える

どのライブラリにも当てはまる変更だけをここに入れる。
既存のライブラリにも要る変更は、それぞれのリポジトリで同じ変更をコミットする。
