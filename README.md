# CI/CD Pipelines — Jenkins + GitHub Actions

[![CI Pipeline](https://github.com/Vaibhwongithub/cicd-jenkins-githubactions/actions/workflows/ci.yml/badge.svg)](https://github.com/Vaibhwongithub/cicd-jenkins-githubactions/actions/workflows/ci.yml)
[![Security Scan](https://github.com/Vaibhwongithub/cicd-jenkins-githubactions/actions/workflows/security.yml/badge.svg)](https://github.com/Vaibhwongithub/cicd-jenkins-githubactions/actions/workflows/security.yml)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A complete, real-world CI/CD project demonstrating both **Jenkins** and **GitHub Actions** pipelines for a containerized Python application. Built for learning and portfolio demonstration.

---

## What This Project Does

Every time code is pushed:

```
Developer pushes code
        │
        ▼
  ┌─────────────┐
  │  Lint Code  │  flake8 checks code style
  └──────┬──────┘
         │
         ▼
  ┌─────────────┐
  │  Run Tests  │  pytest + coverage report
  └──────┬──────┘
         │
         ▼
  ┌──────────────────┐
  │  Build Docker    │  multi-stage, tagged with git SHA
  └──────┬───────────┘
         │
         ▼
  ┌──────────────────┐
  │  Security Scan   │  Trivy scans image for CVEs
  └──────┬───────────┘
         │
         ▼
  ┌──────────────────┐
  │  Push to Registry│  only on main branch
  └──────┬───────────┘
         │
         ▼
  ┌──────────────────┐
  │  Deploy Staging  │  automatic
  └──────┬───────────┘
         │ (manual approval gate)
         ▼
  ┌──────────────────┐
  │ Deploy Production│  requires approval
  └──────────────────┘
```

---

## Repository Structure

```
cicd-jenkins-githubactions/
│
├── app/
│   ├── app.py              ← Flask application
│   ├── requirements.txt    ← Python dependencies
│   ├── Dockerfile          ← Container build instructions
│   └── tests/
│       └── test_app.py     ← pytest test suite
│
├── .github/
│   └── workflows/
│       ├── ci.yml          ← GitHub Actions CI (lint, test, build)
│       ├── cd.yml          ← GitHub Actions CD (push, deploy)
│       └── security.yml    ← Security scanning workflow
│
├── jenkins/
│   ├── Jenkinsfile         ← Full declarative Jenkins pipeline
│   └── run-jenkins-local.sh← Run Jenkins locally with Docker
│
└── README.md
```

---

## GitHub Actions Pipelines

### CI Pipeline (`.github/workflows/ci.yml`)

Triggers on: every push to `main` or `develop`, every PR to `main`

| Job | What it does |
|---|---|
| `lint` | Runs flake8 on Python code |
| `test` | Runs pytest, publishes coverage report |
| `build` | Builds Docker image (no push in CI) |

Jobs run in sequence: `lint` → `test` → `build`. If lint fails, tests don't run.

### CD Pipeline (`.github/workflows/cd.yml`)

Triggers on: push to `main`, or version tags like `v1.2.3`

| Job | Environment | Approval needed? |
|---|---|---|
| `deploy-staging` | staging | No — automatic |
| `deploy-production` | production | Yes — manual approval in GitHub UI |

### Security Pipeline (`.github/workflows/security.yml`)

Triggers on: push to main + every Monday at 6 AM

| Job | Tool | What it checks |
|---|---|---|
| `dependency-scan` | safety | Known CVEs in Python packages |
| `docker-scan` | Trivy | Vulnerabilities in the Docker image |
| `secret-scan` | Gitleaks | Hardcoded secrets in code/git history |

---

## Jenkins Pipeline (`jenkins/Jenkinsfile`)

A full declarative pipeline with 7 stages:

| Stage | Description |
|---|---|
| Checkout | Gets the code from SCM |
| Lint | Runs flake8 |
| Test | Runs pytest, publishes JUnit results |
| Build Docker Image | Builds and tags with git SHA |
| Security Scan | Runs Trivy against built image |
| Push to Registry | Pushes to Docker Hub (main branch only) |
| Deploy | Staging = auto, Production = requires `input` approval |

### Key Jenkins features shown:
- `parameters` block — choose env from Jenkins UI
- `when` conditions — only deploy from main branch
- `withCredentials` — secrets never in code
- `post` block — notifications on success/failure/always
- `input` gate — human approval before production
- `timeout` and `buildDiscarder` options
- Slack/email notification stubs

---

## How to Run Locally

### GitHub Actions
Just push to GitHub — Actions run automatically. View results in the **Actions** tab.

### Jenkins (local with Docker)

**Requires Docker Desktop installed.**

```bash
# Start Jenkins
chmod +x jenkins/run-jenkins-local.sh
./jenkins/run-jenkins-local.sh

# Open http://localhost:8080
# Paste the initial password printed in the terminal
# Install suggested plugins, create admin user

# Create a Pipeline job:
# New Item → Pipeline → Pipeline script → paste jenkins/Jenkinsfile content
# Build Now!
```

### Run the app locally

```bash
cd app
pip install -r requirements.txt
python app.py

# Open http://localhost:5000
# curl http://localhost:5000/health
```

### Run tests locally

```bash
cd app
pip install -r requirements.txt
pytest tests/ -v --cov=.
```

### Build Docker image locally

```bash
cd app
docker build -t cicd-demo-app:local .
docker run -p 5000:5000 cicd-demo-app:local
# Open http://localhost:5000
```

---

## Setting Up GitHub Environments (for CD approval gates)

1. Go to your repo → **Settings** → **Environments**
2. Create environment: `staging` (no protection rules)
3. Create environment: `production`
   - Check **Required reviewers** → add yourself
   - This makes the production deploy wait for your approval

Now when CD runs, it deploys to staging automatically but pauses and emails you for production approval.

---

## Key Concepts Demonstrated

| Concept | GitHub Actions | Jenkins |
|---|---|---|
| Trigger on push | `on: push` | `triggers { pollSCM }` |
| Parallel jobs | `needs:` dependencies | `parallel {}` block |
| Secrets | `${{ secrets.MY_SECRET }}` | `withCredentials([])` |
| Approval gate | GitHub Environment protection | `input {}` step |
| Conditional run | `if:` / `when:` | `when { branch 'main' }` |
| Artifact storage | `upload-artifact` action | `archiveArtifacts` |
| Test results | `upload-artifact` | `junit` publisher |
| Docker build | `docker/build-push-action` | `docker build` in `sh` |

---

## Interview Talking Points

- **"Why use GitHub Actions over Jenkins?"** — GitHub Actions has zero infrastructure to manage, free for public repos, native GitHub integration. Jenkins gives more control, better for complex enterprise pipelines, works with any SCM.
- **"How do you store secrets securely?"** — Never in code. GitHub Actions uses encrypted Secrets. Jenkins uses Credentials store with `withCredentials`. Both mask values in logs automatically.
- **"What is a pipeline as code?"** — Jenkinsfile and `.yml` workflow files live in the repo alongside the app code. Changes go through code review, have full history, are reproducible.
- **"How do you prevent bad code reaching production?"** — Each stage is a gate. Lint failure blocks tests. Test failure blocks Docker build. Security scan runs before push. Manual approval required for production.

---

## License

MIT
