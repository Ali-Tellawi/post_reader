# Post Reader

Lab 2 – Calling a REST API from Flutter
(Smart Mobile App Development with AI, Kinneret Academic College)

Post Reader is a Flutter app that:

- fetches 100 posts from [JSONPlaceholder](https://jsonplaceholder.typicode.com/posts) with `http.get` and shows them in a list,
- handles the three `FutureBuilder` states: loading, error (with **Retry**) and data,
- supports pull-to-refresh,
- sends a new post with `http.post` (the send button) and shows the new id in a SnackBar,
- **Challenge:** has an **Ask AI** screen (robot icon in the app bar) that sends a question to the Google Gemini API and shows the answer.

Lab questions: see [ANSWERS.md](ANSWERS.md)

## Project structure

| File | Purpose |
|---|---|
| `lib/post.dart` | `Post` model with `fromJson` / `toJson` |
| `lib/api_service.dart` | `ApiService`: `fetchPosts()` (GET) and `createPost()` (POST) |
| `lib/main.dart` | `PostListScreen` with `FutureBuilder`, Retry, pull-to-refresh and the send button |
| `lib/ai_service.dart` | `AiService.ask()`: POST to Gemini `generateContent` |
| `lib/ask_ai_screen.dart` | Ask AI screen: text field, Send button, answer area |

## Run

```bash
flutter pub get
flutter run
```

The posts part needs no key. The Ask AI screen needs a Gemini API key
(free from [Google AI Studio](https://aistudio.google.com/apikey)).

### Pass the AI key (never commit it)

The key is read at build time with `String.fromEnvironment('AI_API_KEY')`.
It is **not** stored in the source code.

**Option A: terminal**

```bash
flutter run --dart-define=AI_API_KEY=your_key_here
```

Optional, to use a different Gemini model (default `gemini-3.8-flash`):

```bash
flutter run --dart-define=AI_API_KEY=your_key_here --dart-define=AI_MODEL=gemini-3.5-flash-lite
```

**Option B: VS Code (F5)**

1. Copy `dart_defines.example.json` to `dart_defines.json` (same folder).
2. Replace the placeholder with your real key.
3. Press F5 and choose the **post_reader** configuration.

`dart_defines.json` is listed in `.gitignore`, so the key stays on your machine.
If the file does not exist, the **post_reader** configuration fails to start;
use **post_reader (no AI key)** instead, or create the file first.
You can also use the file from the terminal:

```bash
flutter run --dart-define-from-file=dart_defines.json
```

Without a key the app still runs; the Ask AI screen shows a message instead of calling the API.

> A key inside a shipped app can still be extracted. Real apps call their own backend, and only the backend holds the key.

## Screenshots

| Loading | Post list | Created post | AI answer |
|---|---|---|---|
| ![Loading](screenshots/loading.png) | ![Post list](screenshots/list.png) | ![Created post](screenshots/created.png) | ![AI answer](screenshots/ai_answer.png) |
