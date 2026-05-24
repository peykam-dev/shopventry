#!/bin/bash
adb uninstall dev.quomira.shopventry
#flutter clean
#flutter pub get
flutter build apk --split-per-abi
adb install -r $(pwd)/build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
