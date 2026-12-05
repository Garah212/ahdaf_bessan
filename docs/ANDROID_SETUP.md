# Android setup for reminders (Phase 5)

`flutter_local_notifications` needs a few one-time changes in the `android/`
folder. They are not part of the Dart sources, so apply them by hand.
Nothing here needs the exact-alarm permission or an internet permission.

## 1. `android/app/src/main/AndroidManifest.xml`

Add these two permissions inside `<manifest>` (before `<application>`):

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

Add these two receivers inside `<application>` (next to `<activity>`).
They show scheduled reminders and re-schedule them after a reboot or an
app update:

```xml
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```

`SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` are deliberately **not** added:
reminders use inexact scheduling, so Android may deliver one a few minutes
late, but no special permission is needed.

## 2. Core library desugaring

The plugin needs Java 8+ APIs on older Android versions.

**Kotlin DSL** (`android/app/build.gradle.kts`):

```kotlin
android {
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_11   // keep what you already have
        targetCompatibility = JavaVersion.VERSION_11   // keep what you already have
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

**Groovy** (`android/app/build.gradle`):

```groovy
android {
    compileOptions {
        coreLibraryDesugaringEnabled true
        // keep your existing sourceCompatibility / targetCompatibility
    }
}

dependencies {
    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'
}
```

If `dependencies { }` does not exist yet, add the block at the bottom of the
file. Only add what is missing; keep your existing settings.

## 3. Check it works

1. `flutter clean`, `flutter pub get`, `flutter run`.
2. In the app: Settings → Notifications → **Allow notifications**.
3. Create a task with a due date tomorrow and reminders on, set the reminder
   time a couple of minutes ahead on the due date, and wait.
4. Restart the phone; the reminder should still arrive.

## Phones with aggressive battery savers (Xiaomi, Huawei, Oppo, ...)

These can delay or block scheduled notifications for apps that are closed.
If reminders do not arrive, in the phone's settings allow **Autostart** for
the app and set its battery mode to **No restrictions**.
