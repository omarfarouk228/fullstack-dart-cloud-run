# Full-Stack Dart Feedback Board

A demo proving out the codelab pitch in
[`../../codelabs/03-fullstack-dart-cloud-run.md`](../../codelabs/03-fullstack-dart-cloud-run.md):
a Flutter Web frontend and a Dart backend, sharing one language end-to-end,
deployed as a single Cloud Run service.

## Architecture

```
packages/
  shared_models/   Dart package with models shared by both sides
                    (FeedbackItem, FeedbackCategory, FeedbackStats),
                    JSON-serializable via json_serializable.
  backend/          Dart Frog API (Cloud Firestore-backed) that also
                    serves the compiled Flutter web app as static files
                    from its public/ folder -- one container, one port.
  frontend/         Flutter Web app (Material 3, Firebase Auth,
                    fl_chart stats dashboard).
```

The three packages are tied together with a [Dart Workspace](https://dart.dev/tools/pub/workspaces)
(`pubspec.yaml` at the repo root) -- one `flutter pub get` resolves
dependencies for all of them.

### Backend

- **Framework**: [Dart Frog](https://dart-frog.dev).
- **Database**: Cloud Firestore, accessed via the official `googleapis`
  Dart client (there's no server-side Firebase Admin SDK for Dart -- the
  `cloud_firestore` package is Flutter/client-only). Authenticated through
  Application Default Credentials, which Cloud Run injects automatically via
  its attached service account in production.
- **Routes**:
  - `GET /feedback?search=&category=` -- public, list/search/filter.
  - `GET /feedback/stats` -- public, aggregate stats.
  - `POST /feedback` -- requires a valid Firebase ID token.
  - `DELETE /feedback/<id>` -- requires a valid Firebase ID token.
- **Auth verification**: no Firebase Admin SDK for Dart exists, so tokens
  are verified via the Identity Toolkit REST API's `accounts:lookup`
  endpoint (`lib/src/firebase_auth_verifier.dart`) -- the approach Firebase's
  own docs recommend for backends without an Admin SDK. A faster
  alternative for high-traffic services is local JWT/JWKS verification;
  not implemented here for simplicity.
- **Static hosting**: the Flutter web build is copied into `public/` before
  `dart_frog build`; Dart Frog serves it automatically. `routes/index.dart`
  redirects `/` to `/index.html` since Dart Frog's static handler doesn't
  do that on its own.

### Frontend

- Firebase Auth (email/password + anonymous "guest" sign-in) gates the
  board; reads stay public, writes require sign-in.
- Stats dashboard (total count, average rating, per-category bar chart via
  `fl_chart`), search + category filter chips, category-badged feedback
  cards. Material 3, light/dark theme.

## Local development

```bash
# 1. Resolve workspace dependencies (run once, from repo root)
flutter pub get

# 2. Generate shared_models JSON serialization code
(cd packages/shared_models && dart run build_runner build)

# 3. Run the backend (needs `gcloud auth application-default login` once,
#    with access to a GCP project that has a Firestore Native database)
(cd packages/backend && dart_frog dev)

# 4. Run the frontend against it
(cd packages/frontend && flutter run -d chrome \
  --dart-define=API_BASE_URL=http://localhost:8080)
```

## Deploying

```bash
./deploy.sh <gcp-project-id> [region]
```

This builds the Flutter web app with a same-origin `API_BASE_URL` (empty,
so it calls `/feedback` relatively), copies it into the backend's `public/`
folder, and runs `gcloud run deploy --source` -- which builds the container
via Cloud Build, so **no local Docker installation is required**.

## Known limitation as of 2026-06-16

This demo's GCP project (`fsdart-codelab-demo`) hit a **billing-account
linking quota** (too many projects already linked under the available
account) while setting this up. A quota increase request is pending with
Google. Until it clears:

- Firestore works (it doesn't require billing).
- Identity Platform initialization -- required even for free providers
  like email/password and anonymous auth -- is blocked, so real sign-in
  can't be exercised end-to-end yet. The auth UI and backend verification
  code are complete and were confirmed to fail gracefully with the
  expected `CONFIGURATION_NOT_FOUND` error rather than crashing.
- Cloud Run and Cloud Build APIs also require billing, so `./deploy.sh`
  can't be run for real yet either.

Once billing is linked, no code changes are needed -- just run:

```bash
./scripts/init-identity-platform.sh fsdart-codelab-demo
./deploy.sh fsdart-codelab-demo
```

The first script checks billing is actually enabled, enables the Cloud Run/
Cloud Build/Artifact Registry APIs, initializes Identity Platform, and turns
on the Email/Password and Anonymous sign-in providers -- everything that was
blocked.
