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
  # 一つの検査が落ちた後の残りの検査の続行（一回の走行での失敗の集合の返却）
  # build の成果物が無いときのテストは未実行としての記録
  # 引数は dotnet build への引き渡し
  scripts.verify.exec = ''
    set -euo pipefail
    cd "$DEVENV_ROOT"

    failed=()
    csharpier check . || failed+=("不合格 csharpier check")
    if ! dotnet build "$@"; then
      failed+=("不合格 dotnet build" "未実行 dotnet test（原因 dotnet build）")
    elif ! dotnet test --no-build; then
      failed+=("不合格 dotnet test")
    fi
    if [ "''${#failed[@]}" -gt 0 ]; then
      printf 'verify: %s\n' "''${failed[@]}" >&2
      exit 1
    fi
  '';

  # 受入（コミット済みの内容だけが対象）
  # 一つの検査が落ちた後の残りの検査の続行（一回の走行での失敗の集合の返却）
  # lock file と依存の宣言の食い違いは build の restore の失敗（プロジェクトの設定より優先される引数での指定）
  scripts.verify-push.exec = ''
    set -euo pipefail
    cd "$DEVENV_ROOT"

    if [ -n "$(git status --porcelain)" ]; then
      echo "verify-push: 未コミットの変更か未追跡のファイルがある" >&2
      git status --short >&2
      exit 1
    fi

    failed=()
    scan-dependencies || failed+=(scan-dependencies)
    verify -p:RestoreLockedMode=true || failed+=(verify)
    if [ "''${#failed[@]}" -gt 0 ]; then
      echo "verify-push: 不合格 ''${failed[*]}" >&2
      exit 1
    fi
  '';
}
