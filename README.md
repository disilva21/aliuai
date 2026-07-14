# aliuai

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

flutter build appbundle --release



## Deploy PROD
flutter build web -t lib/main_prod.dart html --release --no-tree-shake-icons
firebase deploy --only hosting:aliuai --project aliuai

flutter build appbundle -t lib/main_prod.dart --release --no-tree-shake-icons

## Deploy DEV
flutter build web -t lib/main_dev.dart html --release
firebase deploy --only hosting:aliuai-dev --project aliuai-dev


