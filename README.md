# VerseAid

A Flutter mobile app that offers comfort through Bible verses. The user types how they feel (or taps an emotion), and VerseAid detects the emotion and shows a matching verse with a short video. Verses can be saved and shared, and the app collects user feedback — all stored locally on the device.

<img src="flutter_03.png" alt="VerseAid home screen" width="280">

## Features

- **Emotion detection** — keyword matching in `lib/main.dart` sorts what the user writes into Sadness, Anxiety, Fear, Hopelessness, Anger, Gratitude or General.
- **Quick emotion buttons** for users who would rather tap than type.
- **Matching verse + video** — a verse for the detected emotion is picked from a local SQLite database and its video plays in-app (`video_player` + `chewie`).
- **Saved verses** — keep favourite verses and replay their videos later.
- **Share** a verse with its reference through the phone's share sheet (`share_plus`).
- **Feedback page** — feedback is stored with a timestamp in the local database.

## Tech stack

Flutter (Dart 3.8), sqflite, video_player, chewie, share_plus, google_fonts.

## How it works

```
User text / emotion button
        │
        ▼
detectEmotion()  (main.dart)
        │
        ▼
SQLite "verses" table (by emotion)  ──►  verse + reference + video URL
        │
        ├──► Save  → "saved_verses" table
        └──► Share → system share sheet
```

`lib/db_helper.dart` creates the `verses`, `saved_verses` and `feedback` tables on first launch and seeds the verses.

## Project structure

```
lib/
  main.dart                 App, emotion detection, home and saved-verses screens
  services/chat_brain.dart  Experimental chat replies (not wired into the UI yet)
  db_helper.dart            SQLite setup, seeding and queries
  verse_video_player.dart   In-app video player
  feedback_page.dart        Feedback form
  models/                   Verse and Feedback models
assets/                     App icon, avatars and bundled verses database
```

## Running locally

Requirements: [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x and an Android emulator or device.

```bash
flutter pub get
flutter run
```

## Possible next steps

- Grow the verse library beyond the current seed set.
- Offline caching for videos.
- Widget and unit tests for emotion detection.

## Author

**Jim Tresballes** — [GitHub](https://github.com/jimtresballes0506)
