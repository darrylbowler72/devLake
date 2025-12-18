#!/bin/bash
# Stop DevLake services

echo "Stopping DevLake services..."
podman-compose down

echo ""
echo "DevLake services stopped."
echo "Data is preserved in volumes: mysql-storage, grafana-storage, devlake-log"
echo ""
echo "To completely remove data: podman-compose down -v"
