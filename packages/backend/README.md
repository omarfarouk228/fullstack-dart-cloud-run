# backend

[![Powered by Dart Frog](https://img.shields.io/endpoint?url=https://tinyurl.com/dartfrog-badge)](https://dart-frog.dev)

The feedback board's API, built with [Dart Frog](https://dart-frog.dev). Also
serves the compiled Flutter web app as static files, so the whole app ships
as a single Cloud Run service.

## Routes

| Route                          | Method | Auth required | Description                          |
|---------------------------------|--------|----------------|---------------------------------------|
| `/feedback`                     | GET    | No             | List feedback. Supports `?search=` and `?category=`. |
| `/feedback`                     | POST   | Yes            | Create feedback (body: `CreateFeedbackRequest` JSON). |
| `/feedback/<id>`                 | DELETE | Yes            | Delete a feedback item.               |
| `/feedback/stats`               | GET    | No             | `{ totalCount, averageRating, countByCategory }`. |
| `/`                              | GET    | --             | Redirects to `/index.html` (the Flutter web app). |

"Auth required" means a valid Firebase ID token in `Authorization: Bearer
<token>`; missing/invalid tokens get `401`.

## Key files

- `main.dart` -- Dart Frog's custom server-startup hook. Connects to
  Firestore and constructs the auth verifier *before* the server starts
  accepting requests (see [Dart Frog's docs on custom entrypoints]
  (https://dart-frog.dev)).
- `lib/src/firestore_feedback_repository.dart` -- talks to Cloud Firestore
  via the official `googleapis` client (there's no Firebase Admin SDK for
  Dart). Handles list/search/filter, create, delete, and stats aggregation.
- `lib/src/firebase_auth_verifier.dart` -- verifies Firebase ID tokens via
  the Identity Toolkit REST API's `accounts:lookup` (the documented
  workaround for backends without an Admin SDK).
- `routes/feedback/_middleware.dart` -- extracts the `Authorization` header
  for every route under `/feedback` and resolves it to a verified UID (or
  `null`), without itself blocking the request -- each route decides
  whether it requires that UID to be non-null.
- `routes/_middleware.dart` -- CORS headers, applied globally.
- `public/` -- generated; the Flutter web build gets copied here before
  `dart_frog build` (see `../../deploy.sh`). Don't edit by hand.

## Running locally

Requires `gcloud auth application-default login` once, with access to a GCP
project that has a Firestore Native database.

```bash
dart_frog dev
```

## Environment variables

- `GOOGLE_CLOUD_PROJECT` -- Firestore project ID. Defaults to
  `fsdart-codelab-demo`.
- `FIREBASE_API_KEY` -- Web API key used to call the Identity Toolkit
  REST API. Defaults to this demo's key (Firebase web API keys are not
  secret; they're scoped by Firebase Security Rules, not by being hidden).
- `PORT` -- set automatically by Cloud Run in production.
