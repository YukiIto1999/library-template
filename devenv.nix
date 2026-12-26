{ pkgs, ... }:

{
  packages = [
    pkgs.git
    pkgs.osv-scanner
  ];

  # lock file の依存と OSV の既知脆弱性の照合
  # 検出があるときと lock file が無いときは非零の終了
  scripts.scan-dependencies.exec = ''
    exec osv-scanner scan source --recursive "$DEVENV_ROOT"
  '';

  # 作業中の確認（build、format、lint、速いテスト）
  scripts.verify.exec = ''
    echo "verify: devenv.nix に未定義" >&2
    exit 1
  '';

  # 受入（コミット済みの内容だけが対象）
  scripts.verify-push.exec = ''
    set -euo pipefail
    cd "$DEVENV_ROOT"

    if [ -n "$(git status --porcelain)" ]; then
      echo "verify-push: 未コミットの変更か未追跡のファイルがある" >&2
      git status --short >&2
      exit 1
    fi

    verify
    scan-dependencies
  '';
}
