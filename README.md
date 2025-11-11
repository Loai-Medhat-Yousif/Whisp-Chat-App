# Whisp

A lightweight Flutter chat prototype using Supabase for realtime messaging, user profiles, and simple Cubit state management.

## Summary

Whisp is a small messaging app built with Flutter + Supabase. It demonstrates:

- Real-time chat threads and messages via Supabase Realtime
- User profiles with avatar upload/edit
- Bloc/Cubit state management
- Responsive UI via `flutter_screenutil`

## Key Features

- Realtime messages and thread subscriptions
- Profile view & edit (avatar, username)
- Chat list with unread counts and latest message preview
- Chat detail screen with message sending and auto-scroll

## Tech Stack

- Flutter (Dart)
- Supabase (Auth, Postgres, Realtime)
- flutter_bloc / cubit
- flutter_screenutil
- awesome_dialog and other utility packages

## Project Layout (high level)

- lib/
  - main.dart
  - Cubits/ — cubit classes (HomeCubit, ChatDetailCubit, etc.)
  - Views/ — UI screens (HomeView, UserEditView, ChatDetailView)
  - SplashView/ — splash/navigation init
  - Constants/ — theme and constants
  - Utilities/ — shared widgets/helpers

## Contributing

- Open issues for bugs/feature requests.
- Use feature branches and PRs.
- Do not commit credentials or sensitive data.

## Notes

- Replace hard-coded Supabase keys in the repo with secure configuration (dart-define or local config).
- Consider unit and widget tests for Cubits and views.
