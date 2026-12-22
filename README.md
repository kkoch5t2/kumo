<p align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" alt="Kumoの相棒・雲のKumo" width="128">
</p>

<h1 align="center">Kumo（くも）</h1>

<p align="center"><strong>Kumoと、毎日少しずつDET対策。</strong><br>Duolingo English Test の9つの問題形式を練習できる、Android向け英語学習アプリ。</p>

<p align="center">Android 7.0+ · v1.0.0 · 学習データは端末内だけ · 広告・アカウント登録なし</p>

1回5〜20分のレッスンで、読む・聞く・書く・話すを毎日少しずつ。Kumoは、DETと同じ9つの問題形式を毎回ランダムな組み合わせで出題し、間違えたところを具体的に解説して、忘れかけた頃にもう一度出します。雲の相棒「Kumo」が、聞いている時は耳を澄まし、正解すると跳ねて喜びます。

## 画面イメージ

ウィジェットテストで描画した画面です。連続日数・XP・スコアなどはすべて表示用の架空データです。時計・通知バー・Androidのナビゲーションバーは含めていません。

<table>
  <tr>
    <th>今日のレッスン</th>
    <th>9つの問題形式</th>
    <th>間違いの解説</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/home.png" width="250" alt="目標リングとスキル別の練習スコアの目安が並ぶホーム画面"></td>
    <td><img src="docs/screenshots/lesson.png" width="250" alt="ヘッドホンをつけたKumoとListen and Typeの問題"></td>
    <td><img src="docs/screenshots/review.png" width="250" alt="空欄ごとに入力と正解を並べた答え合わせ"></td>
  </tr>
  <tr>
    <th>レッスン完了</th>
    <th>連続記録とフリーズ</th>
    <th>ダーク表示</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/result.png" width="250" alt="獲得XP・正答率・時間と連続日数のレッスン完了画面"></td>
    <td><img src="docs/screenshots/streak.png" width="250" alt="4週間分の練習カレンダーとストリークフリーズ"></td>
    <td><img src="docs/screenshots/dark.png" width="250" alt="ダーク配色で表示したホーム画面"></td>
  </tr>
</table>

## できること

| 機能 | 内容 |
|---|---|
| 9つの問題形式 | DETと同じ形式を、レベル1〜3でそれぞれ練習（下の表） |
| 毎回ちがう出題 | 形式の組み合わせと順番をレッスンごとにランダムに組み、最近出た問題と単語は出にくくする |
| 間違いの解説 | 自分の答えと正解を並べ、綴り違いの文字、聞き逃した語、言い間違い、選んだ選択肢と根拠まで表示 |
| 読み上げと音声認識 | 端末の読み上げ（TTS）と音声認識を使用。使えない端末ではキーボード入力や自己評価に切り替え |
| 適応難易度 | 形式ごとの正答率に合わせて、出題レベルを自動で調整 |
| 練習スコアの目安 | Literacy・Comprehension・Conversation・Production の4項目と総合を、直近の正答と難易度から計算 |
| スキル別の練習 | 苦手な形式だけを集中して練習 |
| 復習 | 復習の時期が来た問題と単語だけを集めたレッスン |
| リマインダー | 毎日決めた時刻に1回だけ通知 |
| 表示 | ライト・ダーク（端末の設定に合わせて切り替え） |

| 形式 | 練習すること | 問題数 |
|---|---|---|
| Read and Select | 実在する英単語を見分ける | 単語540（実在270・作り語270） |
| Read and Complete | 文章中の単語の欠けた文字を補う | 42 |
| Fill in the Blanks | 文の空所の単語を完成させる | 108 |
| Listen and Type | 聞いた文を書き取る | 90 |
| Read Aloud | 英文を声に出して読む | 54 |
| Interactive Reading | 長文を読んで3問に答える | 18 |
| Write About the Photo | イラストを1〜2文で描写する | 12 |
| Read, Then Write | お題に50語以上で答える | 30 |
| Read, Then Speak | お題について話す | 30 |

問題・イラスト・効果音はすべてこのプロジェクトのために作ったオリジナルです。イラストもKumoも画像ファイルを使わず、Flutterの描画命令で描いています。

## 続けられる仕組み

| 仕組み | 中身 |
|---|---|
| 間隔反復 | 解いた問題と判定を間違えた単語を復習に登録。間違えた問題（80点未満）は翌日、正解するたびに2→4→8→16→32日後に再出題 |
| インターリーブ | 1回のレッスンで形式を混ぜて出題し、切り替えに慣れる |
| その場で再挑戦 | ミスした問題は、レッスンの最後にもう一度 |
| 実行意図 | 「毎日何時にやるか」を最初に決め、その時刻に通知 |
| ストリークとフリーズ | 7日続けるごとにフリーズを1個獲得（最大2個）。1日休んでも連続記録を守れる |
| 目標XP・コンボ | 1日の目標リング、連続正解ボーナス、紙吹雪とKumoのリアクション |

## インストール

ストアでは配布していません。下の「ビルドと検証」の手順でAPKを作り、Android端末にコピーして開くとインストールできます。配布元の許可を求められる場合があります。記録を残したまま更新するときは、アンインストールせずに上書きインストールしてください。

## 使い始める

1. 初回はKumoの案内に沿って、目標スコア・1日の目標（約5〜20分）・毎日やる時刻を選びます。あとから設定で変更できます。
2. ホームの「今日のレッスン」を押すと、6〜8問のレッスンが始まります。
3. 答えたら「チェック」を押します。間違えたときは、下に出る解説で正解とどこが違ったかを確認します。
4. 苦手な形式は「スキル別に練習」から、復習の時期が来た問題はホームの「復習」から練習できます。
5. 連続日数を押すと、4週間分のカレンダーとフリーズの数を確認できます。

通知を受け取るにはAndroid側の通知許可が必要です。省電力設定などにより、通知が遅れたり届かなかったりする場合があります。

## データとプライバシー

学習の記録・設定・復習の予定は、すべて端末内に保存します。Kumoのアカウント登録、広告、独自サーバーへの送信はありません。Androidの自動バックアップも無効にしています。

マイクは Read Aloud と Read, Then Speak で録音している間だけ使います。音声の読み上げと認識には端末に入っている音声エンジンを使うため、端末の設定によっては、そのエンジンの提供元で処理される場合があります。

## ビルドと検証

| 項目 | 設定 |
|---|---|
| 対応OS | Android 7.0以上（API 24+） |
| コンパイルSDK | Android SDK 37 |
| ターゲットSDK | Android SDK 36 |
| Flutter | 3.50.2（Dart 3.14） |
| アプリID | `io.github.kkoch5t2.kumo` |

Flutter SDK と Android SDK を用意して、次を実行します。

```bash
flutter pub get
flutter analyze && flutter test
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

画面のプレビューは、通常のテストとは別に描画できます（`/tmp/kumo_preview` に出力）。

```bash
KUMO_PREVIEW=1 flutter test test/preview
```

APK・署名鍵・`key.properties`・`local.properties` はGitに追加しません。push の前に gitleaks で秘密情報が含まれていないかを確認します。詳しくは [AGENTS.md](AGENTS.md) と [CONTRIBUTING.md](CONTRIBUTING.md) を参照してください。不具合や改善は GitHub Issues で管理しています。

## ライセンス・制作について

Kumo独自のソース・文書・問題・キャラクターは権利留保です（ライセンスは [Issue #6](https://github.com/kkoch5t2/kumo/issues/6) で検討中）。フォントは [M PLUS Rounded 1c](https://fonts.google.com/specimen/M+PLUS+Rounded+1c)（SIL Open Font License 1.1）を使用しており、ライセンス本文はアプリの設定 →「ライセンス」から確認できます。

学習の仕組みは次の研究を参考にしていますが、スコアの向上や学習効果を保証するものではありません。アプリ内の練習スコアは練習の目安です。

- [Cepedaほか（2006）：分散学習](https://doi.org/10.1037/0033-2909.132.3.354)
- [Roediger & Karpicke（2006）：想起練習](https://doi.org/10.1111/j.1467-9280.2006.01693.x)
- [Rohrer & Taylor（2007）：インターリーブ](https://doi.org/10.1007/s11251-007-9015-8)
- [Gollwitzer & Sheeran（2006）：実行意図](https://doi.org/10.1016/S0065-2601(06)38002-1)
- [Lallyほか（2010）：習慣形成](https://doi.org/10.1002/ejsp.674)
