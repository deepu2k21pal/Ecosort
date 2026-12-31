# EcoSort Deployment Runbook

## 1. Project Overview
EcoSort is a static recycling intake application deployed on an Azure Linux Virtual Machine using Nginx.

## 2. Infrastructure
- Cloud Provider: Microsoft Azure
- Operating System: Ubuntu 22.04
- Web Server: Nginx
- Infrastructure as Code: Terraform
- Monitoring: Prometheus, Grafana, Node Exporter and Blackbox Exporter
- CI/CD: GitHub Actions

## 3. Continuous Integration
The GitHub Actions CI workflow performs:
1. Node.js application tests.
2. JavaScript syntax validation.
3. HTTP smoke testing.
4. Release version and commit SHA stamping.
5. ZIP packaging of application files.
6. SHA256 checksum generation.
7. GitHub artifact publishing.

## 4. Deployment Process
1. Developer pushes reviewed code to the main branch.
2. GitHub Actions runs CI checks.
3. A versioned ZIP release is generated.
4. The deployment pipeline authenticates to Azure using trainer-provided OIDC access.
5. The release package is uploaded to the private Azure Blob Storage container.
6. The VM runtime managed identity downloads the release.
7. SHA256 checksum is verified.
8. The release is extracted into a version-specific directory.
9. Nginx is switched to the new release.

## 5. Health Verification
- Check `/health.json` returns HTTP 200.
- Check `/version.json` displays the expected release version and commit SHA.
- Verify the website loads correctly through Nginx.

## 6. Rollback Procedure
If deployment verification fails:
1. Restore the previous release symlink.
2. Reload Nginx.
3. Verify the previous application version.
4. Investigate the failed release before retrying.

## 7. Monitoring and Alerting

Prometheus collects infrastructure and website metrics.
Grafana displays:
- Website availability
- CPU utilization
- Memory utilization
- Disk utilization
- HTTP response time
- HTTP status code

Two Prometheus alerts are configured:
- EcoSortWebsiteDown: fires when the website probe fails for 1 minute.
- EcoSortHighLatency: fires when response time exceeds 500ms for 1 minute.

### Alert Testing Evidence
- Website downtime test: stopped Nginx; EcoSortWebsiteDown entered firing state.
- Recovery test: restarted Nginx; the alert returned to inactive.
- High-latency test: temporarily lowered the threshold to 0.1ms; EcoSortHighLatency entered firing state.
- Restored the original 500ms threshold and verified the alert returned to inactive.
- Both alert rules reported healthy status in Prometheus.

## 8. Security
- SSH access is restricted to the approved IP.
- Monitoring services listen on localhost.
- VM downloads private releases using its attached Azure User-Assigned Managed Identity.
- Blob access was tested successfully using the VM managed identity.
- No credentials or Terraform state files are stored in Git.

## 9. Remaining Work
- Configure and verify automated GitHub Actions OIDC deployment authentication.
- Automate private Blob release upload from the GitHub Actions pipeline.
- Automate deployment through Azure Run Command.
- Complete final end-to-end automated CI/CD verification.
