# Kumo — DET 形式の英語練習アプリ（Android）

雲のマスコット **Kumo** と一緒に、Duolingo English Test（DET）と同じ **問題形式** を毎日少しずつ練習する Flutter 製のネイティブアプリです。

> **非公式**: Kumo は Duolingo および Duolingo English Test とは関係のない個人プロジェクトです。問題・イラスト・効果音はすべてオリジナルで、公式の問題や素材は含みません。アプリ内の推定スコアは練習の目安であり、公式スコアの予測ではありません。

## できること
- 9 形式: Read and Select / Read and Complete / Fill in the Blanks / Listen and Type / Read Aloud / Interactive Reading / Write About the Photo / Read, Then Write / Speak About the Topic
- 読み上げ（端末の TTS）と音声認識（端末の Speech-to-Text）。使えない端末ではキーボード入力や自己採点に切り替わります。
- 本番と同じ制限時間（設定でオフにできます）

## 続けられる仕組み
| 仕組み | 中身 |
| --- | --- |
| 間隔反復 | 間違えた問題は 1→2→4→8→16→32 日後に再出題 |
| インターリーブ | 形式を混ぜて出題し、切り替えに慣れる |
| 適応難易度 | 形式ごとの正答率でレベル 1〜3 を自動調整 |
| その場で再挑戦 | ミスした問題はレッスン末尾でもう一度 |
| 実行意図 | 「毎日何時にやるか」を決めて通知 |
| ストリークとフリーズ | 7 日続けるごとにフリーズ 1 個（最大 2）。1 日休んでも記録を守れる |
| 目標 XP・コンボ・演出 | 1 日の目標リング、連続正解ボーナス、紙吹雪とマスコットの反応 |

## プライバシー
学習データは端末内だけに保存し、外部へ送信しません。Android のクラウドバックアップ対象からも外しています。マイクは Speak / Read Aloud の録音中だけ使います。

## ビルドとインストール（ストアは使いません）
```sh
flutter pub get
flutter analyze && flutter test
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk を端末にコピーしてインストール
```
APK は Git にコミットしません。署名鍵もコミットしません（[AGENTS.md](AGENTS.md)）。

## 開発ルール
[AGENTS.md](AGENTS.md)（禁止事項）と [CONTRIBUTING.md](CONTRIBUTING.md) を参照してください。課題は GitHub Issues で管理します。

## ライセンス
未定です（Issue で検討中）。それまでは著作権者に無断での再利用はできません。
