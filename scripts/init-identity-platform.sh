#!/usr/bin/env bash
# Initializes Identity Platform and enables the Email/Password and Anonymous
# sign-in providers, then enables the Cloud Run/Cloud Build APIs needed for
# deploy.sh. All of this requires a billing account linked to the project --
# it was blocked by a billing-account quota when this demo was built (see
# README.md "Known limitation"). Re-run this once that quota increase clears.
#
# Usage: ./scripts/init-identity-platform.sh [project-id]
set -euo pipefail

PROJECT_ID="${1:-fsdart-codelab-demo}"

echo "==> Checking billing status for $PROJECT_ID..."
BILLING_ENABLED=$(gcloud billing projects describe "$PROJECT_ID" --format="value(billingEnabled)")
if [ "$BILLING_ENABLED" != "True" ]; then
  echo "Billing is not enabled on $PROJECT_ID yet."
  echo "Link a billing account first, e.g.:"
  echo "  gcloud billing projects link $PROJECT_ID --billing-account=<ACCOUNT_ID>"
  exit 1
fi

echo "==> Enabling Cloud Run / Cloud Build / Artifact Registry APIs..."
gcloud services enable \
  run.googleapis.com \
  cloudbuild.googleapis.com \
  artifactregistry.googleapis.com \
  --project="$PROJECT_ID"

TOKEN="$(gcloud auth print-access-token)"

echo "==> Initializing Identity Platform..."
curl -sf -X POST \
  "https://identitytoolkit.googleapis.com/v2/projects/$PROJECT_ID/identityPlatform:initializeAuth" \
  -H "Authorization: Bearer $TOKEN" \
  -H "X-Goog-User-Project: $PROJECT_ID" \
  -H "Content-Type: application/json" \
  -d '{}'
echo

echo "==> Enabling Email/Password and Anonymous sign-in providers..."
curl -sf -X PATCH \
  "https://identitytoolkit.googleapis.com/v2/projects/$PROJECT_ID/config?updateMask=signIn.email,signIn.anonymous" \
  -H "Authorization: Bearer $TOKEN" \
  -H "X-Goog-User-Project: $PROJECT_ID" \
  -H "Content-Type: application/json" \
  -d '{"signIn": {"email": {"enabled": true, "passwordRequired": true}, "anonymous": {"enabled": true}}}'
echo

echo "==> Done. Email/Password and Anonymous sign-in are enabled on $PROJECT_ID."
echo "    You can now sign in for real in the frontend, and run ./deploy.sh."
