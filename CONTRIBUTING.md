# Contributing

1. 変更の前に [AGENTS.md](AGENTS.md) の禁止事項を読む（秘密情報・署名鍵・個人情報・公式テスト問題や第三者著作物の持ち込み禁止）。
2. 課題は Issue に「背景」と「完了条件」を書いて登録する。既存の Issue があればそれを更新する。
3. ブランチを切って作業し、PR 本文に `Closes #<Issue番号>` を書く。
4. push 前に `flutter analyze`、`flutter test`、`gitleaks git --config .gitleaks.toml --redact .` を実行する。CI でも同じものが走る。
5. 問題を追加するときは、オリジナルであること・正解が一意であること・レベル（1〜3）を確認する。
