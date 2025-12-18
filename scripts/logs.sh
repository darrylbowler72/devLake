#!/bin/bash
# View DevLake logs

SERVICE=${1:-devlake}

case $SERVICE in
  devlake|api)
    podman logs -f devlake_devlake_1
    ;;
  mysql|db)
    podman logs -f devlake_mysql_1
    ;;
  grafana)
    podman logs -f devlake_grafana_1
    ;;
  config|ui)
    podman logs -f devlake_config-ui_1
    ;;
  all)
    podman-compose logs -f
    ;;
  *)
    echo "Usage: $0 {devlake|mysql|grafana|config|all}"
    echo "Example: $0 devlake"
    exit 1
    ;;
esac
