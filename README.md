# Membership App

A Flutter app where users sign up, choose a membership tier (Starter, Plus or Premium), see the features of their current membership, and upgrade to a higher tier. Sign-in and upgrades are simulated, and all data is stored locally on the device.

## Setup

**Requirements:** Flutter 3.50 or newer (stable channel). Check with `flutter --version`; update with `flutter upgrade`.

```bash
git clone https://github.com/Lesego-Mollo/membership_app.git
cd membership_app
flutter pub get
flutter run
```

Run on an Android emulator, the iOS simulator or desktop. Avoid Chrome when checking persistence, because `flutter run -d chrome` starts a fresh browser profile each time, so saved data does not survive a restart there.

## Test accounts

These five profiles are loaded from `assets/data/users.json` on first launch. Sign in with the email only.

| Name           | Email                      | Membership |
| -------------- | -------------------------- | ---------- |
| Naledi Mokoena | naledi.mokoena@example.com | Starter    |
| Thabo Dlamini  | thabo.dlamini@example.com  | Plus       |
| Aisha Jacobs   | aisha.jacobs@example.com   | Premium    |
| Lerato Nkosi   | lerato.nkosi@example.com   | Starter    |
| Sipho Khumalo  | sipho.khumalo@example.com  | Plus       |

## How to verify the main flows

1. **Different tiers show different features.** Sign in as Naledi (Starter), Thabo (Plus) and Aisha (Premium), signing out between each with the account menu at the top right. Compare the Home, Membership and Upgrade Membership tabs. Aisha's Upgrade tab says she is on the highest tier.
2. **Sign up.** On the sign-in screen tap "Don't have an account? Sign up". Enter a name and a new email, choose a membership, and tap "Create account". Using an existing email shows an error.
3. **Upgrade.** Sign in as Naledi, open the Upgrade tab, tap "Upgrade to Plus" and confirm. The Home, Membership and Upgrade tabs update straight away.
4. **Persistence.** Sign out, fully close the app, run it again, and sign in as Naledi. She is still on Plus.
5. **Deletion.** Sign in as Lerato, open the account menu, choose "Delete profile" and confirm. You return to sign-in, and Lerato can no longer sign in. Fully close and restart the app: Lerato still cannot sign in, and Sipho can.

To reset all data, uninstall the app from the device and run it again.

## Running the tests

```bash
flutter test
```

There are 17 tests: unit tests for the upgrade rules and the user repository (seeding once, duplicate emails, persistence across a simulated restart, deletion), and widget tests that run the app on in-memory storage.

## Project structure

```
lib/
├── main.dart          Entry point: creates the real data sources and repositories
├── app.dart           Root widget: providers, theme, first screen
├── core/              Constants, error types, validators, theme
├── domain/            Models, repository contracts, upgrade rules (no Flutter UI or storage)
├── data/              JSON and SharedPreferences data sources, repository implementations
└── presentation/      Providers, screens and reusable widgets
assets/data/           users.json and memberships.json (the supplied data)
test/                  Unit and widget tests
```

## Architecture decisions

- **Layered structure.** Screens only talk to providers, providers only talk to repository contracts, and only the data layer knows about SharedPreferences and the JSON files. Replacing local storage with an API would only change the data layer.
- **Layer-first folders.** The app has one feature area (users and memberships), so feature folders would mostly duplicate empty structure.
- **Provider for state.** Required by the brief. `SessionProvider` holds the signed-in user and derives their membership, features and eligible upgrades. All three tabs watch it, so one `notifyListeners()` after an upgrade updates every tab.
- **Seed once.** `users.json` is copied into SharedPreferences on first launch and a `has_seeded_users` flag is set. The flag is never reset, so deleted sample users stay deleted, even if every profile is deleted.
- **Upgrade rules from data.** Tiers are ranked by their order in `memberships.json` (lowest to highest), so no tier names are hard-coded.
- **Sessions.** Signing out ends the session. The app opens on the sign-in screen after a restart; each user's profile and latest membership are loaded from storage when they sign in.
- **Errors.** Expected failures (duplicate email, unknown email, unreadable storage) are typed exceptions with friendly messages, shown in a SnackBar. Buttons are disabled while an action is running.
- **Packages.** Only `provider` and `shared_preferences`.
