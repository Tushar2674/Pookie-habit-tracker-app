# Pookie Habits (stage 3)

Personal habit tracker for Android. Built with Flutter. All data stays on your phone. Free.

## What it does now
- Cute dashboard: dot-arc "goals reached today" ring, streak flame, quote, tiles for water / sleep / steps / eyes
- Water, sleep and insights tabs
- Voice wake-up alarm: "Hey <name>, good morning..." then the quote in English and Hindi (phone's built-in voice, free)
- Water reminders, eye-break reminders and a bedtime wind-down reminder (all adjustable in Settings)
- Guided 2.5 minute eye exercise (tap the Eyes tile or the eye reminder)
- Step counter using the phone's step sensor

- Daily tab: quote plus 5 English and 5 Hindi words with meaning, example and a speaker button
- Mood check-in and gratitude note, weekly recap, badges
- Tap a water or bedtime reminder and the app speaks it; Test buttons in Settings

Daily content lives in `assets/daily.json`. Edit that file on GitHub and phones pick up the new words when online (no rebuild needed). Add a dated entry under "days" (for example "2026-12-25") to control a specific day.

Not built yet: home-screen widget.

## Updating from the previous stage
Upload and replace these in your GitHub repo: the whole `lib` folder, `pubspec.yaml`, the `tool` folder and the new `assets` folder.

## Get the APK for free (no setup on your PC)
1. Create a free GitHub account and a new empty repository (private is fine).
2. Upload this whole folder to it (drag and drop on the GitHub website works; keep the `.github` folder).
3. Open the **Actions** tab, choose **Build APK**, press **Run workflow**.
4. After a few minutes, open the finished run and download the `pookie-habits-apk` artifact (a zip containing `app-release.apk`).
5. Copy the APK to your phone and install it (allow "install unknown apps" when asked).

## Or build on your own PC
Install Flutter, then in this folder run:

    flutter create --platforms=android --org com.tushar --project-name pookie_habits .
    flutter pub get
    flutter run          # phone connected with USB debugging
    flutter build apk --release
