# EternalMotion

Flutter Android app project. One APK contains five tabs: Home, Motion Editor, EternalMusic, EternalDesign AI, and Celenganku.

## Build
Requires Flutter 3.27.4 stable and Android SDK.

```bash
flutter pub get
flutter build apk --release
```

APK output:
`build/app/outputs/flutter-apk/app-release.apk`

## Build from a phone using GitHub Actions
1. Create a GitHub repository and upload the contents of this folder.
2. Open the repository's **Actions** tab.
3. Run **Build EternalMotion APK** (or push to `main`).
4. Open the completed workflow run and download the `EternalMotion-APK` artifact.

## Current feature scope
- Editor: import a photo, apply monochrome/vivid filters, import and preview video.
- Music: import local audio files and play them without in-app ads.
- Design Studio: prompt-driven poster text/layout concept and PNG export, fully offline. This is not a cloud generative-image model.
- Celenganku: local savings balance, target, deposit history persisted with SharedPreferences.

This is a first functional foundation. It does not contain a full multi-track video editor, cloud AI image generation, or a licensed streaming music catalog. All included functionality is implemented as native app features; no paid third-party app is unlocked or modified.
