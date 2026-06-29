# AI Expense Tracker FE

Flutter frontend v1 for the AI Expense Tracker.

## Scope

- Google Sign-In with `email`, `profile`, and Google Drive file scopes.
- Manual expense creation with `POST /expenses`.
- Current-month expense listing with `GET /expenses?month=YYYY-MM`.
- Logout clears the in-memory access token and signs out of Google.

SMS parsing, chatbot, and charts are intentionally not exposed in FE v1.

## Run The App

Install dependencies:

```sh
flutter pub get
```

Run with the default backend URL (`http://127.0.0.1:8000`):

```sh
flutter run
```

Override the backend URL when needed:

```sh
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

For Android emulator builds, use your host machine alias:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

Make sure the backend is running and that Google Sign-In is configured for the target platform before signing in.
