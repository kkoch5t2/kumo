# AGENTS.md / ルール（人間・AI エージェント共通）

このリポジトリは **公開（public）** です。push したものは世界中から読め、履歴から消しても複製やキャッシュが残る前提で扱ってください。
作業前に必ずこのファイルを読み、下の禁止事項に一つでも当たる変更はコミットしないこと。

## 禁止事項（例外なし）

### 1. 秘密情報・署名鍵
- API キー、アクセストークン、パスワード、Cookie、秘密鍵、証明書、Webhook URL、接続文字列をコミットしない。テスト用・期限切れ・ダミーに見えるものも含む。
- Android の署名鍵（`*.jks` / `*.keystore`）、`key.properties`、`local.properties`、`google-services.json` / `GoogleService-Info.plist`、`.env` をコミットしない（`.gitignore` 済み。外さないこと）。
- API キーをアプリに埋め込まない（`--dart-define` の既定値やアセットに書くのも不可）。外部 API が必要な機能は、利用者が自分のキーを端末内で入力する方式にする。
- 秘密情報をコード、コメント、Issue、PR、コミットメッセージ、スクリーンショットに書かない。
- 誤って push したら、履歴の書き換えより先に **そのキーを失効・再発行** する。その後 Issue で報告する。

### 2. 個人情報・学習データ
- 学習者の進捗データ、回答、音声、文字起こし、エクスポート、端末のログをコミットしない。
- 実在の人物の氏名・メールアドレス・電話番号・住所、端末名、自宅/社内のホスト名やパスをコード・ドキュメント・テストデータに書かない。
- コミットの author には GitHub の noreply アドレス（`<id>+<login>@users.noreply.github.com`）を使う。個人メールを使わない。
- 学習データは端末内（SharedPreferences）だけに保存する。解析・広告・クラッシュ収集などの SDK を追加しない。クラウドバックアップの除外設定（`data_extraction_rules.xml`、`allowBackup="false"`）を外さない。
- 新しい権限（位置情報・連絡先など）を足さない。必要な場合は Issue で理由を説明してから。

### 3. 公式テスト・第三者の著作物
- Duolingo English Test の **実際の問題、公式練習問題、画面のスクリーンショット、公式の音声・画像** をコピー・転記・スクレイピングしない。言い換えや一部改変も不可。
- Duolingo の商標・ロゴ・キャラクター・配色・効果音・フォントを使わない。アプリ名や見た目に「Duolingo 公式」と誤認させる表現を入れない。形式名（Read and Select など）の言及と「公式教材ではない」旨の表示は可。
- 書籍・ニュース・Web 記事・他の問題集の文章や画像・音源を流用しない。問題文・イラスト・効果音・アイコンはすべてこのリポジトリ用のオリジナルにする。
- AI で生成した問題は、人が内容と正誤を確認してから入れる。実在の人物・企業を題材にしない。

### 4. Git・配布と運用
- `main` への force push、履歴の書き換え、ブランチ保護や CI の無効化をしない。
- 秘密情報スキャン（`.github/workflows/secret-scan.yml`、GitHub の secret scanning / push protection）を止める・迂回する変更をしない。検出を `.gitleaks.toml` で黙らせる場合は理由を PR に書く。
- ビルド成果物（`*.apk` / `*.aab` / `build/`）をコミットしない。配布はストアを使わず、手元でビルドした APK をサイドロードする。
- 課題は必ず GitHub Issue で管理する（背景と完了条件を書く）。PR には対応する Issue 番号を付ける（例: `Closes #3`）。
- `flutter analyze` と `flutter test` を通さずに「完了」と書かない。実機で確認していないこと（音声認識・読み上げ・通知など）は確認していないと書く。

## push 前チェック
```sh
flutter analyze && flutter test
gitleaks git --config .gitleaks.toml --redact .   # 履歴全体の秘密情報スキャン
git log --format='%an <%ae>' | sort -u            # author に個人メールがないか
```

## 構成
- `lib/data/` … 問題データ（オリジナル）。追加時はレベル（1〜3）と一意な id を付ける。
- `lib/core/` … 学習エンジン（間隔反復・適応難易度・ストリーク・推定スコア）。UI に依存しない。テストは `test/`。
- `lib/services/` … 端末機能（効果音・読み上げ・音声認識・通知）。
- `lib/ui/` … 画面とアニメーション。マスコット Kumo は `kumo.dart` の CustomPainter で描く。
