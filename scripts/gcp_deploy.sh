#!/usr/bin/env bash
# Build the image, push it to Artifact Registry, and deploy it to Cloud Run.
#
# Needs GCP_PROJECT.  Everything else has a default and can be overridden
# from the environment.  The one-time project setup this assumes (APIs,
# repository, admin-token secret) is in docs/docker-usage.md.
set -euo pipefail

cd "$(dirname "$0")/.."

: "${GCP_PROJECT:?set GCP_PROJECT to the Google Cloud project id}"
GCP_REGION="${GCP_REGION:-us-central1}"
GCP_REPO="${GCP_REPO:-pinochle}"
GCP_SERVICE="${GCP_SERVICE:-pinochle}"
GCP_SECRET="${GCP_SECRET:-pinochle-admin-token}"

# An immutable tag per release, so a rollback names exactly what it means.
version="$(sed -n 's/^version = "\(.*\)"/\1/p' pyproject.toml)"
tag="${IMAGE_TAG:-${version}-$(git rev-parse --short HEAD)}"
image="${GCP_REGION}-docker.pkg.dev/${GCP_PROJECT}/${GCP_REPO}/pinochle:${tag}"

# Join links must name the address players use.  Cloud Run's own URL is
# predictable from the project number, so the first deploy can already be
# given it; set PINOCHLE_PUBLIC_BASE_URL instead for a custom domain.
if [[ -z "${PINOCHLE_PUBLIC_BASE_URL:-}" ]]; then
  number="$(gcloud projects describe "${GCP_PROJECT}" --format='value(projectNumber)')"
  PINOCHLE_PUBLIC_BASE_URL="https://${GCP_SERVICE}-${number}.${GCP_REGION}.run.app"
fi

# Cloud Run runs linux/amd64, whatever this machine is.
docker build --platform linux/amd64 -f docker/Dockerfile -t "${image}" .
docker push "${image}"

# Every flag below follows from game state living in one process's memory:
#   --min/--max-instances 1  exactly one copy, never scaled to zero, never two
#   --no-cpu-throttling      timers (computer moves, trick clears) run
#                            between requests, not only during them
#   --timeout 3600           the longest an event stream may stay open; the
#                            client reconnects and resumes when it is cut
gcloud run deploy "${GCP_SERVICE}" \
  --project "${GCP_PROJECT}" \
  --region "${GCP_REGION}" \
  --image "${image}" \
  --allow-unauthenticated \
  --min-instances 1 --max-instances 1 \
  --no-cpu-throttling \
  --concurrency 100 \
  --timeout 3600 \
  --cpu 1 --memory 512Mi \
  --set-env-vars "PINOCHLE_PUBLIC_BASE_URL=${PINOCHLE_PUBLIC_BASE_URL}" \
  --set-secrets "PINOCHLE_ADMIN_TOKEN=${GCP_SECRET}:latest"

echo
echo "console: ${PINOCHLE_PUBLIC_BASE_URL}/admin"
