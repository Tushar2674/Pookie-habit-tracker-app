# Pookie Habits (stage 2)

Personal habit tracker for Android. Built with Flutter. All data stays on your phone. Free.

## What it does now
- Cute dashboard: dot-arc "goals reached today" ring, streak flame, quote, tiles for water / sleep / steps / eyes
- Water, sleep and insights tabs
- Voice wake-up alarm: "Hey <name>, good morning..." then the quote in English and Hindi (phone's built-in voice, free)
- Water reminders, eye-break reminders and a bedtime wind-down reminder (all adjustable in Settings)
- Guided 2.5 minute eye exercise (tap the Eyes tile or the eye reminder)
- Step counter using the phone's step sensor

Coming next: daily quote plus 5 words (English and Hindi), mood check-in, weekly recap, widget, badges.

## Updating from stage 1
Upload and replace these in your GitHub repo: the whole `lib` folder, `pubspec.yaml`, the new `tool` folder, and replace the contents of `.github/workflows/build-apk.yml` with the new one.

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
