# CloudShop - End-to-End DevOps CI/CD on AWS EKS

A portfolio project demonstrating a production-oriented CI/CD pipeline with GitHub Actions,
Docker, Trivy, Terraform, Helm and Amazon EKS. The app is intentionally small: the pipeline is the point.

## Architecture
React + Nginx frontend -> FastAPI backend -> PostgreSQL (RDS in later phases).
_Add architecture diagram here (docs/architecture.png)._

## Run locally
```bash
docker compose up --build
# frontend: http://localhost:8080   backend: http://localhost:8000/docs
```

## Run tests
```bash
cd backend && pip install -r requirements-dev.txt && ruff check . && pytest --cov=app
```

## Pipeline (current)
`ci.yml`: lint + tests (Python 3.11/3.12 matrix, pip cache, coverage artifact) -> frontend build ->
Trivy filesystem scan -> Docker build (buildx cache) -> Trivy image scan gating on HIGH/CRITICAL.

## Roadmap
- [x] Phase 1: app + CI + security scanning
- [ ] Phase 2: Terraform (VPC, EKS, ECR), OIDC auth, push to ECR, Helm deploy to dev, prod with approval
- [ ] Phase 3: SSM Parameter Store, RDS, monitoring (Prometheus/Grafana/Alertmanager), self-hosted runner
# github-actions-cloudshop
