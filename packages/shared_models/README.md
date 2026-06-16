# shared_models

Plain Dart package with the data models shared by `backend` and `frontend`
via the repo's [Dart Workspace](https://dart.dev/tools/pub/workspaces) --
the single source of truth for the feedback board's shape, so the API
contract can't drift between the two sides.

## Contents

- `FeedbackItem` -- a piece of feedback: `id`, `message`, `rating` (1-5),
  `category`, `createdAt`, optional `authorId` (the Firebase UID, set once
  the backend verifies the request).
- `FeedbackCategory` -- enum: `uiUx`, `performance`, `featureRequest`, `bug`,
  `other`.
- `CreateFeedbackRequest` -- the payload accepted by `POST /feedback`
  (everything in `FeedbackItem` except the server-assigned `id`/`createdAt`).
- `FeedbackStats` -- the payload returned by `GET /feedback/stats`:
  `totalCount`, `averageRating`, `countByCategory`.

All four are `@JsonSerializable()`, so both Dart Frog (server side) and
Flutter (client side) decode/encode them the same way.

## Regenerating serialization code

Whenever a model changes, regenerate `*.g.dart`:

```bash
dart run build_runner build
```

## Why this package exists

Without it, the backend and frontend would each define their own version of
"what a feedback item looks like," and a field rename on one side wouldn't
be caught until a request failed at runtime. With a shared package, the
Dart analyzer catches that mismatch at compile time on both sides.
