# EcoSort Deployment Runbook

## 1. Project Overview

EcoSort is a static recycling intake application deployed on an Azure Linux Virtual Machine using Nginx.

The project demonstrates infrastructure management, automated CI/CD, secure release delivery, monitoring, alerting and rollback.

## 2. Infrastructure

| Component | Configuration |
|---|---|
| Cloud Provider | Microsoft Azure |
| Resource Group | RG-Birlasoft29 |
| Region | Central India |
| VM | ecosort-vm |
| Operating System | Ubuntu 22.04 |
| Web Server | Nginx |
| Infrastructure as Code | Terraform |
| Release Storage | Azure Blob Storage |
| CI/CD | GitHub Actions |
| Authentication | OIDC and Managed Identity |
| Monitoring | Prometheus and Grafana |
| Exporters | Node Exporter and Blackbox Exporter |

## 3. Continuous Integration

Workflow: `.github/workflows/ci.yml`

The CI pipeline performs:

1. Repository checkout.
2. Node.js setup.
3. Application unit tests.
4. JavaScript syntax validation.
5. HTTP smoke testing.
6. Release version and commit SHA stamping.
7. ZIP release packaging.
8. SHA256 checksum generation.
9. GitHub Actions artifact publishing.

## 4. Continuous Deployment

Workflow: `.github/workflows/cd.yml`

The CD workflow starts after successful CI completion for a push to main.

Deployment sequence:

1. Checkout deployment script from the CI commit.
2. Download the matching CI artifact.
3. Verify ZIP and checksum files.
4. Authenticate to Azure using GitHub Actions OIDC.
5. Upload release to private Azure Blob Storage.
6. Execute deployment through Azure VM Run Command.
7. Obtain a Storage access token using VM Managed Identity.
8. Download the ZIP and SHA256 checksum.
9. Verify checksum integrity.
10. Validate release version and commit SHA.
11. Extract into a version-specific release directory.
12. Update the current release symlink.
13. Validate and reload Nginx.
14. Verify application health and deployed commit.

Both alert rules were tested for firing and recovery.

## 8. Security Configuration

- SSH access is restricted through Azure NSG to the approved source IP.
- HTTP access is allowed through port 80.
- Monitoring services are restricted to localhost.
- GitHub Actions uses Azure OIDC authentication.
- VM uses User-Assigned Managed Identity for private Blob Storage access.
- SHA256 checksum verification protects release integrity.
- Terraform state and sensitive variable files are ignored by Git.

The Azure NSG is the active inbound network security boundary. UFW is currently inactive.

## 9. Verified Project Status

- Azure infrastructure managed through Terraform.
- GitHub Actions CI and CD pipelines.
- Azure OIDC authentication.
- Private Blob Storage release upload.
- VM Managed Identity release download.
- SHA256 release verification.
- Versioned deployment directories.
- Nginx release switching and automatic rollback.
- Health and version verification.
- Prometheus monitoring and Grafana dashboard.
- Website availability and latency alert testing.

## 10. Operational Notes

Keep SSH private keys, Azure credentials, Terraform state and sensitive configuration files out of the Git repository.
