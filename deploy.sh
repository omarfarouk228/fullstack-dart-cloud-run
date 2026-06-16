#!/usr/bin/env bash
# Builds the Flutter web frontend, bundles it into the Dart Frog backend's
# public/ folder, and deploys the single resulting service to Cloud Run.
#
# Uses `gcloud run deploy --source`, which builds the container image via
# Cloud Build -- no local Docker installation required.
#
# Usage: ./deploy.sh <gcp-project-id> [region]
set -euo pipefail

PROJECT_ID="${1:?Usage: ./deploy.sh <gcp-project-id> [region]}"
REGION="${2:-europe-west1}"
SERVICE_NAME="fullstack-dart-feedback-board"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRONTEND_DIR="$ROOT_DIR/packages/frontend"
BACKEND_DIR="$ROOT_DIR/packages/backend"

echo "==> Building Flutter web frontend (same-origin API calls)..."
(cd "$FRONTEND_DIR" && flutter build web --dart-define=API_BASE_URL=)

echo "==> Bundling frontend build into backend public/..."
rm -rf "$BACKEND_DIR/public"
mkdir -p "$BACKEND_DIR/public"
cp -r "$FRONTEND_DIR/build/web/." "$BACKEND_DIR/public/"

echo "==> Deploying to Cloud Run (builds via Cloud Build, no local Docker needed)..."
gcloud run deploy "$SERVICE_NAME" \
  --source="$BACKEND_DIR" \
  --project="$PROJECT_ID" \
  --region="$REGION" \
  --allow-unauthenticated \
  --set-env-vars="GOOGLE_CLOUD_PROJECT=$PROJECT_ID"

echo "==> Done. The service serves both the API and the Flutter web app on the same URL."
