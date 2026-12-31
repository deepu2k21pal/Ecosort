# EcoSort – Azure DevOps Project

Static recycling intake application deployed on Microsoft Azure using Nginx. This project demonstrates Terraform infrastructure, GitHub Actions CI/CD, secure Azure deployment, monitoring, alerting and rollback.

The frontend uses HTML, CSS and JavaScript. It has no backend or database; application data is synthetic and stored in browser localStorage.
Browser localStorage is per browser and origin, not shared with other users or sites.

## Windows CMD

Extract the ZIP and open CMD in the extracted folder.

```cmd
py --version
node --version
node --test tests/logic.test.js
py -m http.server 8000 --bind 127.0.0.1 --directory site
```

Requires Python 3 and Node.js 20+. On Linux/macOS use python3 in place of py.
Open http://127.0.0.1:8000/ and keep the server running; stop with Ctrl+C.
Do not open index.html via file://.

## V1 acceptance
- Confirm release 1.0.0 / local-starter and empty totals.
- Register RB-101, Paper, 25.50 kg. Try the same ID in lowercase; reject the duplicate.
- Register RB-102, Plastic, 10.25 kg. Total weight should be 35.75 kg.
- Mark RB-101 processed and try to register its ID again (must reject).
- Filter Pending and Processed; refresh to verify persistence. Totals cover all records.
- Verify invalid weights (zero, negative, more than 1000 kg) are rejected.
- Open /health.json and /version.json; both should return HTTP 200 and valid JSON.
- Run all seven unit tests and capture results.

## Structure
- site/: web root (index.html, styles.css, logic.js, app.js, health.json, version.json).
- tests/: Node built-in test runner tests; not published to web root.
- README.md: local execution procedure.


## Azure DevOps Implementation

- Azure infrastructure managed through Terraform.
- Ubuntu 22.04 virtual machine running Nginx.
- GitHub Actions CI for tests, syntax checks and release packaging.
- GitHub Actions CD using Azure OIDC authentication.
- Private Azure Blob Storage for release artifacts.
- VM User-Assigned Managed Identity for secure artifact downloads.
- SHA256 checksum verification.
- Versioned releases and automatic rollback.
- Prometheus and Grafana monitoring.
- Node Exporter and Blackbox Exporter.
- Website availability and high-latency alerts.

## Application Endpoints

| Endpoint | Purpose |
|---|---|
| `/` | EcoSort application |
| `/health.json` | Health verification |
| `/version.json` | Version and commit information |

## Documentation

- `docs/architecture.md` – system architecture.
- `docs/deployment-runbook.md` – deployment and monitoring procedures.
