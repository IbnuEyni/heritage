#!/bin/bash
# Cloud Run Deployment Script for Kebena Heritage Backend
# Run this from the server/ directory

PROJECT_ID="alumni-registration-email"
REGION="us-central1"
SERVICE_NAME="kebena-heritage-server"
IMAGE="gcr.io/$PROJECT_ID/$SERVICE_NAME"

echo "==> Setting GCP project..."
gcloud config set project $PROJECT_ID

echo "==> Enabling required APIs..."
gcloud services enable \
  run.googleapis.com \
  cloudbuild.googleapis.com \
  containerregistry.googleapis.com \
  secretmanager.googleapis.com

echo "==> Building and pushing Docker image..."
gcloud builds submit --tag $IMAGE .

echo "==> Deploying to Cloud Run..."
gcloud run deploy $SERVICE_NAME \
  --image $IMAGE \
  --platform managed \
  --region $REGION \
  --allow-unauthenticated \
  --port 8080 \
  --memory 512Mi \
  --cpu 1 \
  --min-instances 0 \
  --max-instances 5 \
  --set-env-vars "DATABASE_URL=${DATABASE_URL}" \
  --set-env-vars "JWT_SECRET_KEY=${JWT_SECRET_KEY}" \
  --set-env-vars "SECRET_KEY=${SECRET_KEY}" \
  --set-env-vars "TELEGRAM_BOT_TOKEN=${TELEGRAM_BOT_TOKEN}" \
  --set-env-vars "TELEGRAM_CHANNEL_ID=${TELEGRAM_CHANNEL_ID}" \
  --set-env-vars "TELEGRAM_WEBHOOK_SECRET=${TELEGRAM_WEBHOOK_SECRET}" \
  --set-env-vars "R2_ACCESS_KEY_ID=${R2_ACCESS_KEY_ID}" \
  --set-env-vars "R2_SECRET_ACCESS_KEY=${R2_SECRET_ACCESS_KEY}" \
  --set-env-vars "R2_ENDPOINT_URL=${R2_ENDPOINT_URL}" \
  --set-env-vars "R2_BUCKET_NAME=${R2_BUCKET_NAME}" \
  --set-env-vars "R2_PUBLIC_URL=${R2_PUBLIC_URL}" \
  --set-env-vars "FIREBASE_CREDENTIALS=${FIREBASE_CREDENTIALS}"

echo "==> Getting service URL..."
gcloud run services describe $SERVICE_NAME \
  --platform managed \
  --region $REGION \
  --format "value(status.url)"

echo "==> Done!"
