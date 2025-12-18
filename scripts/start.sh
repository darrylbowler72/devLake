#!/bin/bash
# Start DevLake services

echo "Starting Podman machine (if on Windows)..."
podman machine start podman-machine-default 2>/dev/null || echo "Podman machine already running or not on Windows"

echo "Starting DevLake services..."
podman-compose up -d

echo ""
echo "DevLake is starting up. Please wait about 60 seconds for all services to initialize."
echo ""
echo "Access points:"
echo "  - Config UI: http://localhost:4000"
echo "  - Grafana:   http://localhost:3002 (admin/admin)"
echo "  - API:       http://localhost:8080"
echo ""
echo "To check service status: podman ps"
echo "To view logs: podman logs -f devlake_devlake_1"
