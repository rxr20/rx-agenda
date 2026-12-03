<p align="center">
  <img src="resources/img/topbanner.jpg" alt="rx-agenda banner" width="100%">
</p>
# rx-agenda
📅 Flutter based agenda app for Android &amp; Windows

![Flutter](https://img.shields.io/badge/Flutter-3.22%2B-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13%2B-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-local--first-003B57?logo=sqlite&logoColor=white)
![Windows](https://img.shields.io/badge/Platform-Windows-0078D6?logo=windows&logoColor=white)
![Android](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)

## About

RX-Agenda is my personal app for daily calendar events, habits, notes and more. It has a gamification twist to make it a little more interactive. Besides achievements and stats, there's points that add up every day. These points can be used to get items that you can place on a persistent map, to decorate it. It's still in development and features might change with future updates. Suggestions are welcomed!




## Run on Windows

**Requirements**

- [Flutter SDK](https://docs.flutter.dev/get-started/install/windows/desktop) 3.22 or newer
- Windows desktop support enabled: `flutter config --enable-windows-desktop`
- Visual Studio 2022 with the **Desktop development with C++** workload

**Run from source**

```powershell
git clone https://github.com/rxr20/rx-agenda.git
cd rx-agenda
flutter pub get
flutter run -d windows
```

**Build a release**

```powershell
flutter build windows --release
```

The app is in `build\windows\x64\runner\Release\`. Keep the whole folder together (the `.exe` needs the DLLs and `data\` folder next to it), then zip it to share.

## Run on Phone/Tablet

Android only for now.

**Requirements**

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.22 or newer
- An Android phone or tablet with **Developer options** and **USB debugging** turned on, or an Android emulator

**Run from source**

```bash
git clone https://github.com/rxr20/rx-agenda.git
cd rx-agenda
flutter pub get
flutter devices          # confirm your device is listed
flutter run
```

**Install a release APK**

```bash
flutter build apk --release
```

Copy `build/app/outputs/flutter-apk/app-release.apk` to your device and open it. You may need to allow installs from unknown sources.


<p align="center">
  <img src="resources/img/screensbanner.jpg" alt="rx-agenda banner" width="100%">
</p>

## App Store

- TBD
