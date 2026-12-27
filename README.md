> This repository is a template. The guide is [TEMPLATE.md](TEMPLATE.md) (Japanese). Delete this quote after copying.

[English](README.md) | [日本語](README.ja.md)

# {{LIBRARY}}

{{One or two sentences: what the library lets its user do, and for which language or platform.}}
This README is for developers who use the library in their projects.

## Requirements

- {{Language, runtime, or SDK version that the consumer needs}}

## Installation

Check out the repository into the same workspace and pin the version with a `vX.Y.Z` tag on `main`.
The library is not published to a package registry.

{{How the consuming project references the checkout}}

## Usage

{{The smallest example that runs, followed by the main features}}

## Limitations

{{What the library does not do, and the cases it cannot handle}}

## Contributing and security

Development conventions are in [CONTRIBUTING.md](CONTRIBUTING.md) (Japanese), and released changes in [CHANGELOG.md](CHANGELOG.md).
Report vulnerabilities as described in [SECURITY.md](SECURITY.md), not in public issues.

## Architecture standard

The architecture standard is [architecture-standard](https://github.com/YukiIto1999/architecture-standard) (Japanese).
Conformance is always judged against the current text of the standard.
Application follows the section 適用のしかた (how to apply) in the standard's README.
The current contracts and reader-facing documents start at this README.

### System properties

The values use the vocabulary of the standard's README.

- 利用者: 不特定多数
- 権限の差: なし
- UI: なし
- 配布: する
- アクセス元: 同じマシン
- 呼び出し元: 同じプロセスだけ
- 永続データ: なし
- 保存義務: なし
- 個人情報: なし
- 法令や契約の要求: なし
- 外部の利用者: いる
- 可用性の合意: なし
- 同時更新: なし
- 寿命: 継続する
- AI モデル: なし
- 金額: 扱わない
- 在庫: 扱わない

{{LIBRARY}} runs inside the consumer's process and is distributed as release tags of this public repository.
Having no process and no UI of its own, it has no value for 実行形態, 計画停止, テナント, ロケール, and 正本の所在.

### Deviations from the standard

There is no current deviation.
A deviation is listed here with the default it leaves and what replaces it, the reason, who decided, and what triggers its review.

## License

[MIT](LICENSE)
