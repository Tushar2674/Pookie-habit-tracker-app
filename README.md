# Pookie Habits (stage 1)

Personal habit tracker for Android. Built with Flutter. All data stays on your phone. Free.

## Stage 1 includes
- Cute dashboard with the dot-arc "goals reached today" ring, streak flame, quote preview
- Water tracker (glasses, ml, 7-day chart)
- Sleep tracker (bedtime, wake time, quality faces, recent nights)
- Insights (current and best streak, weekly chart, averages)
- Settings (your name, water / step / sleep goals)

Coming next: voice alarm, water and eye reminders, eye exercise, step counter, daily quote and words.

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
