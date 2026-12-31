{ pkgs, ... }:

{
  packages = [
    # PATH の dotnet で起動する csharpier のための runtime の同梱
    (pkgs.dotnetCorePackages.combinePackages [
      pkgs.dotnetCorePackages.sdk_10_0
      pkgs.csharpier.dotnet-runtime
    ])
    pkgs.csharpier
    pkgs.git
    pkgs.osv-scanner
  ];

  env = {
    DOTNET_CLI_TELEMETRY_OPTOUT = "1";
    DOTNET_NOLOGO = "1";
  };

  # lock file の依存と OSV の既知脆弱性の照合
  # 検出があるときと lock file が無いときは非零の終了
  # 走査の対象は git が無視しないファイルの repository の外への写し
  # 理由は osv-scanner が外側の repository の .gitignore まで適用し .devenv の下の clone で lock file を見つけないこと
  # 作業木で消した追跡ファイルは写しの対象外
  # 読めないファイルがあるときは失敗
  scripts.scan-dependencies.exec = ''
    set -euo pipefail
    tree=$(mktemp -d)
    trap 'rm -rf "$tree"' EXIT
    cd "$DEVENV_ROOT"
    export LC_ALL=C
    comm -z -23 \
      <(git ls-files -z --cached --others --exclude-standard | sort -z -u) \
      <(git ls-files -z --deleted | sort -z -u) \
      | tar --create --null --files-from=- \
      | tar --extract --directory="$tree"
    osv-scanner scan source --recursive "$tree"
  '';

  # 作業中の確認（書式・警告をエラーにした build・テスト）
  scripts.verify.exec = ''
    set -euo pipefail
    cd "$DEVENV_ROOT"
    csharpier check .
    dotnet build
    dotnet test --no-build
  '';

  # 受入（コミット済みの内容だけが対象）
  # lock file と依存の宣言の食い違いは restore の失敗
  scripts.verify-push.exec = ''
    set -euo pipefail
    cd "$DEVENV_ROOT"

    if [ -n "$(git status --porcelain)" ]; then
      echo "verify-push: 未コミットの変更か未追跡のファイルがある" >&2
      git status --short >&2
      exit 1
    fi

    dotnet restore --locked-mode
    verify
    scan-dependencies
  '';
}
