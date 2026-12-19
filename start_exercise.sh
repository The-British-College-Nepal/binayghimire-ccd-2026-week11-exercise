#!/usr/bin/env bash
set -e

echo "============================================================"
echo "🚀 Welcome to CCD Week 11: Docker & Kubernetes (CaaS)!"
echo "   Cloud Computing Development (CRN 17561) · Level 6"
echo "============================================================"

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "unknown")
if [ "$CURRENT_BRANCH" = "main" ]; then
  git checkout -b feature/step1-dockerfile
  echo "✅ Created and switched to branch: feature/step1-dockerfile"
else
  echo "ℹ️  Currently on branch: $CURRENT_BRANCH"
fi

echo "👉 Open README.md and follow Step 1 instructions!"
