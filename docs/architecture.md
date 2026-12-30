flowchart TB
    A[Developer] --> B[GitHub Repository]
    B --> C[GitHub Actions CI]
    C --> D[Tests and Release ZIP]

    D -. Pending OIDC .-> E[Azure Blob Storage]
    E -. Managed Identity .-> F[Azure Linux VM]

    F --> G[Nginx]
    G --> H[EcoSort Web Application]

    F --> I[Prometheus]
    I --> J[Grafana Dashboard]
    F --> K[Node Exporter]
    F --> L[Blackbox Exporter]
