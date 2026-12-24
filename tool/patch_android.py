"""Patches the Android project that `flutter create` generates in CI.

Adds the permissions, receivers and Gradle settings that the alarm,
reminders and step counter need. Fails loudly if something is not found,
so a broken patch never produces a silently broken APK.
"""
import pathlib
import re
import sys

app = pathlib.Path("android/app")


def fail(msg):
    print("PATCH FAILED:", msg)
    sys.exit(1)


# ---------------------------------------------------------------- manifest
manifest = app / "src/main/AndroidManifest.xml"
if not manifest.exists():
    fail("AndroidManifest.xml not found")
m = manifest.read_text(encoding="utf-8")

permissions = [
    '<uses-permission android:name="android.permission.INTERNET"/>',
    '<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>',
    '<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>',
    '<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" android:maxSdkVersion="32"/>',
    '<uses-permission android:name="android.permission.USE_FULL_SCREEN_INTENT"/>',
    '<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>',
    '<uses-permission android:name="android.permission.VIBRATE"/>',
    '<uses-permission android:name="android.permission.WAKE_LOCK"/>',
    '<uses-permission android:name="android.permission.ACTIVITY_RECOGNITION"/>',
]
block = "".join(
    "    " + p + "\n"
    for p in permissions
    if re.search(re.escape(p.split('"')[1]), m) is None
)
if "<application" not in m:
    fail("<application> tag not found in manifest")
m = m.replace("<application", block + "    <application", 1)

receivers = """
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
"""
if "ScheduledNotificationReceiver" not in m:
    if "</application>" not in m:
        fail("</application> not found")
    m = m.replace("</application>", receivers + "    </application>", 1)

# let the alarm screen appear over the lock screen
if "android:showWhenLocked" not in m:
    if not re.search(r"<activity\b", m):
        fail("<activity> tag not found")
    m = re.sub(
        r"<activity\b",
        '<activity android:showWhenLocked="true" android:turnScreenOn="true"',
        m,
        count=1,
    )

# friendly app name
m = re.sub(r'android:label="[^"]*"', 'android:label="Pookie Habits"', m, count=1)
manifest.write_text(m, encoding="utf-8")
print("manifest patched")

# ------------------------------------------------------------------ gradle
kts = app / "build.gradle.kts"
groovy = app / "build.gradle"

if kts.exists():
    g = kts.read_text(encoding="utf-8")
    if "isCoreLibraryDesugaringEnabled" not in g:
        if "compileOptions {" not in g:
            fail("compileOptions block not found in build.gradle.kts")
        g = g.replace(
            "compileOptions {",
            "compileOptions {\n        isCoreLibraryDesugaringEnabled = true",
            1,
        )
        g += (
            '\ndependencies {\n'
            '    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n'
            '}\n'
        )
    g, n = re.subn(
        r"(buildTypes\s*\{\s*release\s*\{)",
        r"\1\n            isMinifyEnabled = false\n            isShrinkResources = false",
        g,
        count=1,
    )
    if n == 0:
        print("note: release block not found, leaving minify settings alone")
    # some plugins (permission_handler) need a newer compile SDK than Flutter's default
    g, n = re.subn(r"compileSdk(?:Version)?\s*=\s*[^\n]+", "compileSdk = 37", g, count=1)
    if n == 0:
        fail("compileSdk line not found in build.gradle.kts")
    kts.write_text(g, encoding="utf-8")
    print("build.gradle.kts patched")
elif groovy.exists():
    g = groovy.read_text(encoding="utf-8")
    if "coreLibraryDesugaringEnabled" not in g:
        if "compileOptions {" not in g:
            fail("compileOptions block not found in build.gradle")
        g = g.replace(
            "compileOptions {",
            "compileOptions {\n        coreLibraryDesugaringEnabled true",
            1,
        )
        g += (
            "\ndependencies {\n"
            "    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'\n"
            "}\n"
        )
    g, n = re.subn(
        r"(buildTypes\s*\{\s*release\s*\{)",
        r"\1\n            minifyEnabled false\n            shrinkResources false",
        g,
        count=1,
    )
    g, n = re.subn(r"compileSdk(?:Version)?\s*=?\s*[^\n]+", "compileSdk = 37", g, count=1)
    if n == 0:
        fail("compileSdk line not found in build.gradle")
    groovy.write_text(g, encoding="utf-8")
    print("build.gradle patched")
else:
    fail("no android/app/build.gradle(.kts) found")
