# Apache DevLake Architecture

## Overview

Apache DevLake is a comprehensive development data platform that collects, transforms, and analyzes data from various development tools. This document outlines the architecture of our local DevLake installation.

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    User/Browser                              │
└─────────────┬──────────────────────┬────────────────────────┘
              │                      │
              │ :4000               │ :3002
              ▼                      ▼
┌─────────────────────┐   ┌──────────────────────┐
│   Config UI         │   │    Grafana           │
│  (Web Interface)    │   │  (Dashboards)        │
└──────────┬──────────┘   └──────────┬───────────┘
           │                         │
           │ :8080                   │ :3306
           ▼                         ▼
┌─────────────────────────────────────────────────────────────┐
│                    DevLake Core API                          │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │ Plugins  │  │  Data    │  │ Pipeline │  │   API    │   │
│  │ Manager  │  │Transform │  │  Engine  │  │ Gateway  │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────┬───────────────────────────────────────────────┘
              │
              │ :3306
              ▼
┌─────────────────────────────────────────────────────────────┐
│                    MySQL Database                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ Raw Data     │  │ Domain Layer │  │ Config Data  │      │
│  │ (Tool Tables)│  │ (Normalized) │  │ (Connections)│      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│              External Data Sources (via API)                 │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │  GitHub  │  │  GitLab  │  │   Jira   │  │ Jenkins  │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────────────────────────────────────────┘
```

## Components

### 1. Config UI (Port 4000)

**Purpose**: Web-based configuration interface for DevLake

**Responsibilities**:
- Connection management (GitHub, GitLab, Jira, etc.)
- Project setup and configuration
- Data collection pipeline creation
- Blueprint management
- Transformation rule configuration

**Technology**: React.js-based single-page application

**Communication**:
- Communicates with DevLake Core API via REST (port 8080)
- Communicates with Grafana for dashboard management (port 3000)

### 2. DevLake Core API (Port 8080)

**Purpose**: Core backend service that orchestrates data collection and processing

**Key Modules**:

#### a. Plugin Manager
- Loads and manages data source plugins
- Handles plugin lifecycle (initialization, execution, cleanup)
- Supports both Go and Python plugins
- Current plugins: GitHub, GitLab, Jira, Jenkins, Bitbucket, and more

#### b. Data Collection Pipeline
- Schedules and executes data collection tasks
- Manages parallel execution of subtasks
- Handles incremental data collection
- Implements retry logic and error handling
- Rate limiting and API quota management

#### c. Data Transformation Engine
- Converts raw tool data to domain layer models
- Normalizes data from different sources
- Calculates derived metrics
- Implements data enrichment rules

#### d. API Gateway
- RESTful API for external access
- Authentication and authorization
- Request routing and validation
- Response formatting

**Technology**:
- Backend: Go (Golang)
- Framework: Gin (HTTP router)
- ORM: GORM
- Plugin system: Go plugin architecture

**Key Features**:
- Parallel pipeline execution
- Automatic migration system
- Comprehensive logging
- Prometheus metrics endpoint

### 3. MySQL Database (Port 3306)

**Purpose**: Primary data store for DevLake

**Database Structure**:

#### Raw Data Layer
- `_tool_*` tables: Store raw data from each plugin
- Examples: `_tool_github_repos`, `_tool_github_pull_requests`, `_tool_jira_issues`
- Preserves original data structure from source APIs

#### Domain Layer
- Normalized tables across different tools
- Examples: `repos`, `commits`, `pull_requests`, `issues`, `builds`
- Enables cross-tool analysis and metrics

#### Configuration Layer
- `_devlake_*` tables: Store system configuration
- `connections`: Data source connections and credentials
- `blueprints`: Data collection configurations
- `pipelines`: Execution history and status

**Storage**:
- Data persisted in Docker volume: `mysql-storage`
- Character set: UTF-8 MB4 (full Unicode support)
- Collation: utf8mb4_bin (case-sensitive)

### 4. Grafana (Port 3002)

**Purpose**: Data visualization and dashboard platform

**Features**:
- Pre-built dashboards for common metrics
- Custom dashboard creation
- Multiple visualization types (graphs, tables, heatmaps)
- Dashboard templating and variables
- Alert configuration

**Data Source**:
- Connects directly to MySQL database
- Reads from domain layer tables
- Supports complex SQL queries

**Pre-configured Dashboards**:
- Engineering Overview
- DORA Metrics (Deployment Frequency, Lead Time, etc.)
- Sprint Metrics
- Issue Tracking
- PR Review Analytics
- Code Review Quality
- Developer Productivity

**Storage**:
- Configuration persisted in Docker volume: `grafana-storage`

## Data Flow

### 1. Data Collection Flow

```
External API → DevLake Plugin → Raw Data Tables →
Domain Layer → Grafana Dashboards
```

**Step-by-step**:

1. **Configuration**: User configures connection and project in Config UI
2. **Pipeline Creation**: Config UI creates a blueprint defining what data to collect
3. **Scheduling**: DevLake Core schedules pipeline execution
4. **Data Collection**:
   - Plugin authenticates with external API
   - Fetches data in batches (pagination)
   - Stores raw data in `_tool_*` tables
   - Handles rate limiting and retries
5. **Transformation**:
   - Reads raw data from `_tool_*` tables
   - Applies transformation rules
   - Writes to domain layer tables
6. **Enrichment**:
   - Calculates derived metrics
   - Creates relationships between entities
   - Generates aggregated data
7. **Visualization**: Grafana queries domain layer tables

### 2. API Request Flow

```
Config UI → DevLake API → Business Logic → Database → Response
```

## Data Model

### Domain Layer Entities

#### Core Entities

1. **Repos**: Git repositories
   - `id`, `name`, `url`, `description`
   - Links to commits, PRs, and issues

2. **Commits**: Individual code commits
   - `sha`, `message`, `author`, `committer`
   - `additions`, `deletions`, `commit_date`

3. **Pull Requests**: Code review requests
   - `number`, `title`, `status`, `author`
   - `created_date`, `merged_date`, `closed_date`
   - Links to reviews and commits

4. **Issues**: Issue/ticket tracking
   - `number`, `title`, `status`, `type`
   - `created_date`, `resolved_date`, `priority`

5. **Builds**: CI/CD builds
   - `name`, `status`, `duration`
   - `started_date`, `finished_date`

6. **Users**: Developers and contributors
   - `name`, `email`, `login`
   - Normalized across tools

### Relationships

```
Repo ──┬─→ Commits ──→ Commit Parents
       ├─→ Pull Requests ──┬─→ PR Commits
       │                   ├─→ PR Reviews
       │                   └─→ PR Comments
       └─→ Issues ──┬─→ Issue Comments
                    └─→ Issue Changelogs

User ──┬─→ Authored Commits
       ├─→ Created PRs
       ├─→ Created Issues
       └─→ PR Reviews
```

## Security Architecture

### Authentication & Authorization

1. **External APIs**:
   - Personal Access Tokens (GitHub, GitLab)
   - OAuth tokens (where supported)
   - API keys (Jenkins, Jira)
   - Stored encrypted in database using `ENCRYPTION_SECRET`

2. **Grafana**:
   - User/password authentication
   - Default: admin/admin (should be changed)
   - Supports LDAP/OAuth integration

3. **DevLake API**:
   - Currently uses direct access
   - Can be configured with authentication middleware

### Data Security

1. **Encryption at Rest**:
   - Sensitive credentials encrypted in database
   - Uses AES encryption with `ENCRYPTION_SECRET`

2. **Network Security**:
   - All services run in isolated container network
   - Only necessary ports exposed to host
   - HTTPS recommended for production

3. **Secrets Management**:
   - Environment variables in `.env` file
   - `.env` excluded from version control
   - `.env.example` provided as template

## Plugin Architecture

### Plugin Types

1. **Data Collection Plugins**: Fetch data from external APIs
   - GitHub, GitLab, Bitbucket, Gitee
   - Jira, Tapd, Zentao
   - Jenkins, GitHub Actions, GitLab CI
   - SonarQube, Feishu, Teambition

2. **Data Transformation Plugins**: Process and enrich data
   - GitExtractor: Clone and analyze git repositories
   - RefDiff: Detect and analyze code changes
   - DORA: Calculate DORA metrics

### Plugin Lifecycle

```
Register → Initialize → Collect → Extract →
Convert → Enrich → Complete
```

1. **Register**: Plugin registers with core system
2. **Initialize**: Setup connection and configuration
3. **Collect**: Fetch raw data from API
4. **Extract**: Parse API responses
5. **Convert**: Transform to domain layer
6. **Enrich**: Add calculated fields
7. **Complete**: Cleanup and finalization

### Plugin Configuration

Plugins are configured via:
- Connection settings (API endpoint, credentials)
- Collection scope (repositories, date ranges)
- Transformation rules (field mapping, enrichment)
- Scheduling (frequency, cron expressions)

## Scalability Considerations

### Current Setup (Single Node)

- All services run on single machine
- Suitable for small to medium teams (< 50 developers)
- Limited by machine resources

### Scaling Options

1. **Horizontal Scaling**:
   - Multiple DevLake instances with load balancer
   - Shared MySQL database
   - Requires session management

2. **Database Scaling**:
   - MySQL replication (master-slave)
   - Read replicas for Grafana
   - Database partitioning for large datasets

3. **Plugin Parallelization**:
   - Configure `PIPELINE_MAX_PARALLEL` in `.env`
   - Run multiple pipelines concurrently
   - Limited by API rate limits

## Monitoring & Observability

### Logs

- **Location**: `devlake-log` volume
- **Format**: Structured JSON logs
- **Levels**: Debug, Info, Warn, Error
- **Configuration**: `LOGGING_LEVEL` in `.env`

### Metrics

- DevLake exposes Prometheus metrics
- Endpoint: http://localhost:8080/metrics
- Includes pipeline execution times, API call counts, error rates

### Health Checks

- **DevLake**: http://localhost:8080/health
- **Database**: Connection status in logs
- **Container Status**: `podman ps`

## Backup & Recovery

### Database Backup

```bash
# Backup
podman exec devlake_mysql_1 mysqldump -u merico -pmerico lake > backup.sql

# Restore
podman exec -i devlake_mysql_1 mysql -u merico -pmerico lake < backup.sql
```

### Volume Backup

```bash
# Backup volumes
podman volume export mysql-storage > mysql-backup.tar
podman volume export grafana-storage > grafana-backup.tar

# Restore volumes
podman volume import mysql-storage < mysql-backup.tar
podman volume import grafana-storage < grafana-backup.tar
```

## Configuration Management

### Environment Variables

Key configuration in `.env`:

- **Database**: `DB_URL`
- **API**: `PORT`, `API_TIMEOUT`, `API_RETRY`
- **Security**: `ENCRYPTION_SECRET`, `IN_SECURE_SKIP_VERIFY`
- **Logging**: `LOGGING_LEVEL`, `LOGGING_DIR`
- **Pipelines**: `PIPELINE_MAX_PARALLEL`, `RESUME_PIPELINES`
- **Plugins**: `DISABLED_REMOTE_PLUGINS`, `ENABLE_SUBTASKS_BY_DEFAULT`

### Container Configuration

Defined in `docker-compose.yml`:

- Service definitions
- Port mappings
- Volume mounts
- Environment variables
- Dependencies
- Restart policies

## Integration Points

### GitHub Integration

**Connection Type**: REST API v3 + GraphQL v4

**Authentication**: Personal Access Token

**Data Collected**:
- Repositories metadata
- Commits and commit history
- Pull requests and reviews
- Issues and comments
- GitHub Actions workflows
- Repository contributors

**API Endpoints Used**:
- REST: `/repos`, `/pulls`, `/issues`, `/commits`
- GraphQL: Complex queries for related data

**Rate Limits**:
- 5,000 requests/hour (authenticated)
- GraphQL: 5,000 points/hour
- Handled by DevLake rate limiter

### Future Integrations

DevLake supports 30+ data sources including:
- GitLab, Bitbucket, Gitee (VCS)
- Jira, Tapd, Zentao (Project Management)
- Jenkins, CircleCI, GitLab CI (CI/CD)
- SonarQube (Code Quality)
- Feishu, Slack (Communication)

## Deployment Architecture

### Local Development (Current)

```
Local Machine
├── Podman Machine (WSL2)
│   ├── MySQL Container
│   ├── DevLake Container
│   ├── Grafana Container
│   └── Config UI Container
└── Host Ports (3002, 3306, 4000, 8080)
```

### Production Recommendations

1. **Kubernetes Deployment**:
   - Use Helm chart
   - Separate namespace
   - Resource limits
   - Auto-scaling

2. **External Database**:
   - Managed MySQL (AWS RDS, Azure Database)
   - Better availability and backups
   - Performance optimization

3. **Load Balancing**:
   - Multiple DevLake instances
   - Nginx/Traefik ingress
   - SSL/TLS termination

4. **Secrets Management**:
   - Kubernetes Secrets
   - HashiCorp Vault
   - AWS Secrets Manager

## Performance Optimization

### Database Optimization

- Indexes on frequently queried columns
- Partitioning for large tables
- Query optimization for Grafana dashboards
- Regular vacuum/optimize operations

### API Optimization

- Implement caching for frequently accessed data
- Use connection pooling
- Batch API requests where possible
- Optimize transformation queries

### Container Resources

Recommended resource allocation:
- MySQL: 2 CPU, 4GB RAM
- DevLake: 2 CPU, 2GB RAM
- Grafana: 1 CPU, 1GB RAM
- Config UI: 1 CPU, 512MB RAM

## Troubleshooting

### Common Issues

1. **Container startup failures**: Check logs with `podman logs`
2. **Database connection errors**: Verify MySQL is healthy
3. **API rate limiting**: Adjust collection frequency
4. **Memory issues**: Increase Podman machine resources
5. **Port conflicts**: Change port mappings in docker-compose.yml

### Debug Mode

Enable debug logging:
```bash
# In .env file
LOGGING_LEVEL=Debug
```

Restart services:
```bash
podman-compose restart devlake
```

## References

- [Apache DevLake Documentation](https://devlake.apache.org/)
- [DevLake GitHub Repository](https://github.com/apache/incubator-devlake)
- [Podman Documentation](https://docs.podman.io/)
- [Grafana Documentation](https://grafana.com/docs/)
