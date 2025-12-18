# Apache DevLake - Local Installation

This repository contains a local installation of Apache DevLake using Podman for development metrics and analytics.

## What is Apache DevLake?

Apache DevLake is an open-source dev data platform that ingests, analyzes, and visualizes data from various development tools to help teams understand their engineering processes and productivity.

## Prerequisites

- Windows with WSL2 or Linux/macOS
- Podman 5.0+ installed
- podman-compose installed
- At least 4GB of RAM available
- Ports 3002, 3306, 4000, and 8080 available

## Installation

### 1. Clone the Repository

```bash
git clone https://github.com/darrylbowler72/devLake.git
cd devLake
```

### 2. Start Podman Machine (Windows Only)

If you're on Windows, ensure the Podman machine is running:

```bash
podman machine start podman-machine-default
```

### 3. Configure Environment Variables

The `.env` file is already configured with a secure encryption key. If you need to modify any settings, edit the `.env` file.

Key configuration options:
- `ENCRYPTION_SECRET`: Encryption key for sensitive data (already set)
- `DB_URL`: MySQL connection string (default: mysql://merico:merico@mysql:3306/lake)
- `PORT`: DevLake API port (default: 8080)
- `LOGGING_LEVEL`: Log verbosity (options: Debug, Info, Warn, Error)

### 4. Start DevLake Services

```bash
podman-compose up -d
```

This will start four containers:
- **mysql**: MySQL database (port 3306)
- **devlake**: DevLake API service (port 8080)
- **grafana**: Grafana dashboards (port 3002)
- **config-ui**: Configuration UI (port 4000)

### 5. Verify Installation

Check that all containers are running:

```bash
podman ps
```

You should see four running containers: devlake_mysql_1, devlake_grafana_1, devlake_devlake_1, and devlake_config-ui_1.

## Accessing DevLake

- **Configuration UI**: http://localhost:4000
- **Grafana Dashboards**: http://localhost:3002 (credentials: admin/admin)
- **DevLake API**: http://localhost:8080

## Configuring GitHub Integration

### 1. Create a GitHub Personal Access Token

1. Go to GitHub Settings → Developer settings → Personal access tokens → Tokens (classic)
2. Click "Generate new token (classic)"
3. Name: "DevLake Integration"
4. Select scopes:
   - `repo` (all)
   - `read:org`
   - `read:user`
   - `user:email`
5. Click "Generate token" and copy the token

### 2. Add GitHub Connection in DevLake

1. Open http://localhost:4000 in your browser
2. Click "Connections" in the left sidebar
3. Click "Add Connection" and select "GitHub"
4. Fill in:
   - **Name**: GitHub-darrylbowler72
   - **Endpoint**: https://api.github.com/
   - **Personal Access Token**: Paste your token
5. Click "Test Connection" to verify
6. Click "Save"

### 3. Create a Project

1. In the Config UI, click "Projects"
2. Click "New Project"
3. Name: "My GitHub Projects"
4. Click "Create"

### 4. Configure Data Collection

1. Open your project
2. Click "Add Data Source"
3. Select "GitHub"
4. Search for and select your repositories (e.g., devLake)
5. Configure collection settings:
   - Select data types to collect (commits, PRs, issues)
   - Set collection frequency
6. Click "Save" and "Run Collection"

### 5. View Dashboards

1. Go to http://localhost:3002 (Grafana)
2. Login with admin/admin (change password when prompted)
3. Browse available dashboards:
   - Engineering Overview
   - PR Review
   - Issue Tracking
   - DORA Metrics

## Managing the Installation

### Stop Services

```bash
podman-compose down
```

### Start Services

```bash
podman-compose up -d
```

### View Logs

```bash
# All services
podman-compose logs

# Specific service
podman logs devlake_devlake_1

# Follow logs
podman logs -f devlake_devlake_1
```

### Update DevLake

```bash
podman-compose down
podman-compose pull
podman-compose up -d
```

### Clean Installation (Remove All Data)

```bash
podman-compose down -v
podman volume prune
podman-compose up -d
```

## Troubleshooting

### Containers won't start

```bash
# Check Podman machine status (Windows)
podman machine list
podman machine start podman-machine-default

# Check container logs
podman logs devlake_devlake_1
```

### Port already in use

If ports 3002, 3306, 4000, or 8080 are already in use, edit `docker-compose.yml` to use different ports:

```yaml
services:
  config-ui:
    ports:
      - 4001:4000  # Change 4000 to 4001
```

### Database connection issues

Verify MySQL is running and healthy:

```bash
podman logs devlake_mysql_1
```

### GitHub rate limiting

If you hit GitHub API rate limits:
1. Use a GitHub token with appropriate scopes
2. Adjust `API_REQUESTS_PER_HOUR` in `.env`
3. Increase collection intervals

## Data Persistence

All data is stored in named Podman volumes:
- `mysql-storage`: MySQL database
- `grafana-storage`: Grafana configurations
- `devlake-log`: DevLake logs

These volumes persist even when containers are stopped.

## Security Notes

- The `.env` file contains sensitive information and is excluded from git
- Default MySQL credentials are `merico/merico` (change for production)
- Default Grafana credentials are `admin/admin` (change on first login)
- GitHub tokens have read-only access to your repositories

## Additional Resources

- [Apache DevLake Documentation](https://devlake.apache.org/)
- [GitHub Integration Guide](https://devlake.apache.org/docs/Plugins/github)
- [Grafana Dashboard Customization](https://devlake.apache.org/docs/UserManuals/Dashboards)
- [API Documentation](https://devlake.apache.org/docs/UserManuals/APIReference)

## Support

For issues and questions:
- DevLake GitHub: https://github.com/apache/incubator-devlake
- DevLake Slack: https://join.slack.com/t/devlake-io/shared_invite/zt-18uayb6ut-cHOjiYcBYpQtubT7~~j03rQ

## License

This project uses Apache DevLake which is licensed under the Apache License 2.0.
