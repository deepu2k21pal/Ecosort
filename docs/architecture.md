# EcoSort – System Architecture

## 1. High-Level Architecture

```mermaid
flowchart TB
    DEV[Developer] --> GH[GitHub Repository]
    GH --> CI[GitHub Actions CI]
    CI --> TEST[Unit Tests and Smoke Tests]
    TEST --> ART[Versioned ZIP and SHA256 Checksum]
    ART --> CD[GitHub Actions CD]
    CD --> OIDC[Azure OIDC Authentication]
    OIDC --> BLOB[Private Azure Blob Storage]
    CD --> RC[Azure VM Run Command]
    RC --> SCRIPT[VM Deployment Script]
    MI[VM Managed Identity] --> BLOB
    SCRIPT --> MI
    MI --> VERIFY[Download and SHA256 Verification]
    VERIFY --> RELEASE[Versioned Release Directory]
    RELEASE --> LINK[Current Release Symlink]
    LINK --> NGINX[Nginx Web Server]
    NGINX --> APP[EcoSort Web Application]

    subgraph Monitoring
        NODE[Node Exporter] --> PROM[Prometheus]
        BLACK[Blackbox Exporter] --> PROM
        PROM --> GRAF[Grafana Dashboard]
    end

## 2. Continuous Integration

The CI workflow runs on pushes and pull requests targeting main.

It performs:
- Node.js unit tests.
- JavaScript syntax checks.
- HTTP smoke tests.
- Version and commit stamping.
- ZIP packaging.
- SHA256 checksum generation.
- GitHub Actions artifact publishing.

## 3. Continuous Deployment

The CD workflow starts after successful CI completion for a push to main.

It performs:
- Artifact download using the matching CI workflow run ID.
- Azure authentication using OIDC.
- Private Blob Storage upload.
- Azure VM Run Command execution.
- VM Managed Identity authentication.
- Release download and checksum verification.
- Versioned release installation.
- Nginx symlink switching.
- Health and version verification.
- Automatic rollback on deployment failure.

## 4. Azure VM

The VM runs Ubuntu 22.04 and Nginx.

Application releases are stored under:

`/var/www/ecosort/releases/`

The active release is selected through:

`/var/www/ecosort/current`

## 5. Monitoring

Prometheus collects metrics from Node Exporter and Blackbox Exporter.

Grafana queries Prometheus and presents six dashboard panels:
- Website availability
- CPU utilization
- Memory utilization
- Disk utilization
- HTTP response time
- HTTP status code

Monitoring services listen on localhost:

| Service | Port |
|---|---:|
| Grafana | 3000 |
| Prometheus | 9090 |
| Node Exporter | 9100 |
| Blackbox Exporter | 9115 |

## 6. Security

- GitHub Actions uses Azure OIDC authentication.
- VM accesses private Blob Storage through User-Assigned Managed Identity.
- Azure NSG restricts SSH to the approved source IP.
- HTTP is exposed through port 80.
- Monitoring interfaces listen on localhost.
- SHA256 checksums verify release integrity.
- Terraform state files are excluded from Git.
