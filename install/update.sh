#!/bin/bash
set -e

# STIG Tracker Update Script (run inside the LXC container)
cd /opt/stig-tracker

echo "Pulling latest changes..."
git pull

echo "Rebuilding container..."
docker compose down
docker compose up -d --build

echo "Update complete. STIG Tracker is running."
