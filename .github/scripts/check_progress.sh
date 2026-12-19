#!/usr/bin/env bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
STEP_FILE="$REPO_ROOT/.github/current_step.txt"
STEPS_DIR="$REPO_ROOT/.github/steps"
README_FILE="$REPO_ROOT/README.md"

cd "$REPO_ROOT"

CURRENT_STEP="1"
if [ -f "$STEP_FILE" ]; then
  CURRENT_STEP=$(tr -d '[:space:]' < "$STEP_FILE")
fi

BRANCH_NAME="${GITHUB_REF_NAME:-$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo main)}"

echo "============================================================"
echo "🤖 CCD Week 11 Evaluator — Docker & Kubernetes (CaaS)"
echo "   Current Step: $CURRENT_STEP | Branch: $BRANCH_NAME"
echo "============================================================"

ADVANCED=false
NEXT_STEP=""

if [ "$CURRENT_STEP" = "1" ]; then
  echo "🔍 Evaluating Step 1: Dockerfile & Container Build..."
  python3 tests/validate_k8s.py --step 1
  docker build -t ccd-k8s-app:test .
  echo "✅ Step 1 passed!"
  if [ "$BRANCH_NAME" = "main" ]; then
    echo "2" > "$STEP_FILE"
    cp "$STEPS_DIR/step-2.md" "$README_FILE"
    ADVANCED=true
    NEXT_STEP="Step 2: Kubernetes Deployment & Service Manifests"
  else
    echo "ℹ️  Passed on '$BRANCH_NAME'. Merge into 'main' and push to unlock Step 2."
  fi

elif [ "$CURRENT_STEP" = "2" ]; then
  echo "🔍 Evaluating Step 2: Kubernetes Manifests & Container Build..."
  python3 tests/validate_k8s.py --step 2
  docker build -t ccd-k8s-app:test .
  echo "✅ Step 2 passed!"
  if [ "$BRANCH_NAME" = "main" ]; then
    echo "3" > "$STEP_FILE"
    cp "$STEPS_DIR/step-3.md" "$README_FILE"
    ADVANCED=true
    NEXT_STEP="Step 3: Cluster Deployment & Self-Healing"
  else
    echo "ℹ️  Passed on '$BRANCH_NAME'. Merge into 'main' and push to unlock Step 3."
  fi

elif [ "$CURRENT_STEP" = "3" ]; then
  echo "🔍 Evaluating Step 3: Kubernetes Deployment Evidence..."
  python3 tests/validate_k8s.py --step 2
  docker build -t ccd-k8s-app:test .
  if [ ! -f "K8S_DEPLOYMENT.md" ] || grep -qi "TODO" K8S_DEPLOYMENT.md; then
    echo "❌ Please replace all TODO placeholders in K8S_DEPLOYMENT.md."
    exit 1
  fi
  if [ "$(wc -l < K8S_DEPLOYMENT.md)" -lt 12 ]; then
    echo "❌ K8S_DEPLOYMENT.md looks incomplete."
    exit 1
  fi
  echo "✅ Step 3 verified!"
  if [ "$BRANCH_NAME" = "main" ]; then
    echo "completed" > "$STEP_FILE"
    cp "$STEPS_DIR/completed.md" "$README_FILE"
    ADVANCED=true
    NEXT_STEP="Exercise Completed"
  fi

else
  echo "🎉 Lab already completed. Running full validation..."
  python3 tests/validate_k8s.py --step 2
  docker build -t ccd-k8s-app:test .
fi

if [ "$ADVANCED" = "true" ]; then
  git config user.name "github-actions[bot]"
  git config user.email "github-actions[bot]@users.noreply.github.com"
  git add "$README_FILE" "$STEP_FILE"
  git commit -m "🤖 [CCD Lab] Advance to $NEXT_STEP [skip ci]"
  git push origin main
  echo "✅ Advanced to: $NEXT_STEP"
fi
