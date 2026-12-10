# README 用の画面

`test/preview/screens_preview_test.dart` のウィジェットテストで描画した画面です。表示しているデータは、テスト内で作った架空の学習記録です。実機やエミュレーターの記録は使っていません。

```bash
KUMO_PREVIEW=1 flutter test test/preview/screens_preview_test.dart
```

`/tmp/kumo_preview` に出力されたファイルを、次の名前でこのフォルダにコピーします。

| ファイル | 元の画像 |
|---|---|
| home.png | home.png |
| lesson.png | session_lt.png |
| review.png | review_fb.png |
| result.png | result.png |
| streak.png | streak.png |
| dark.png | home_dark.png |
