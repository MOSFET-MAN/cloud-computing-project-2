#!/usr/bin/env bash
set -euo pipefail

# Configuration (override any of these via environment variables)
IMAGE_NAME="${IMAGE_NAME:-random-number-generator}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
CONTAINER_NAME="${CONTAINER_NAME:-random-app}"
HOST_PORT="${HOST_PORT:-8080}"
CONTAINER_PORT="${CONTAINER_PORT:-80}"
ECR_REPO_URI="${ECR_REPO_URI:-}"
AWS_REGION="${AWS_REGION:-}"

# Verify Docker is installed and running
if ! command -v docker >/dev/null 2>&1; then
  echo "Error: Docker is not installed or not in PATH." >&2
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo "Error: Docker daemon is not running. Start Docker and try again." >&2
  exit 1
fi

if [[ -n "$ECR_REPO_URI" ]]; then
  # ---------------------------------------------------------------------------
  # CLOUD MODE: Build for linux/amd64 and push to Amazon ECR
  # ---------------------------------------------------------------------------
  if ! command -v aws >/dev/null 2>&1; then
    echo "Error: AWS CLI is required when ECR_REPO_URI is set." >&2
    exit 1
  fi

  ECR_REGISTRY="${ECR_REPO_URI%%/*}"

  # Auto-detect AWS region from ECR URI if AWS_REGION is not explicitly set
  if [[ -z "$AWS_REGION" ]]; then
    AWS_REGION="$(echo "$ECR_REGISTRY" | awk -F'.' '{print $4}')"
    AWS_REGION="${AWS_REGION:-us-east-1}"
  fi

  # Support ECR_REPO_URI with or without an explicit tag
  if [[ "$ECR_REPO_URI" == *:* ]]; then
    FULL_IMAGE_URI="$ECR_REPO_URI"
  else
    FULL_IMAGE_URI="${ECR_REPO_URI}:${IMAGE_TAG}"
  fi

  echo "==> ECR_REPO_URI detected. Running in AWS ECR push mode."
  echo "==> Region: $AWS_REGION"
  echo "==> Target: $FULL_IMAGE_URI"

  echo "==> Authenticating Docker with Amazon ECR..."
  aws ecr get-login-password --region "$AWS_REGION" \
    | docker login --username AWS --password-stdin "$ECR_REGISTRY"

  echo "==> Building Docker image for linux/amd64 (AWS Fargate X86_64)..."
  docker build --platform linux/amd64 -t "${IMAGE_NAME}:${IMAGE_TAG}" .

  echo "==> Tagging image..."
  docker tag "${IMAGE_NAME}:${IMAGE_TAG}" "$FULL_IMAGE_URI"

  echo "==> Pushing image to Amazon ECR..."
  docker push "$FULL_IMAGE_URI"

  echo "==> Done! Image pushed to: $FULL_IMAGE_URI"
else
  # ---------------------------------------------------------------------------
  # LOCAL MODE: Build image and run container on host port
  # ---------------------------------------------------------------------------
  echo "==> ECR_REPO_URI not set. Running in local mode."

  echo "==> Building local Docker image (${IMAGE_NAME}:${IMAGE_TAG})..."
  docker build -t "${IMAGE_NAME}:${IMAGE_TAG}" .

  # Remove any previously running container with the same name
  if docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER_NAME"; then
    echo "==> Stopping and removing existing container '${CONTAINER_NAME}'..."
    docker rm -f "$CONTAINER_NAME" >/dev/null
  fi

  echo "==> Starting container '${CONTAINER_NAME}' on port${HOST_PORT}..."
  docker run -d \
    --name "$CONTAINER_NAME" \
    -p "${HOST_PORT}:${CONTAINER_PORT}" \
    "${IMAGE_NAME}:${IMAGE_TAG}" >/dev/null

  echo "==> App is running at: http://localhost:${HOST_PORT}"
  echo "    Stop it with: docker rm -f ${CONTAINER_NAME}"
fi
