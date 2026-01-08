# vLLM Infra Capstone

This repo is a learning project focused on **vLLM serving + the infra around it**.
Local development is done on **macOS (Apple Silicon)** using **kind** and **port-forward**.
GPU/vLLM validation will be done later on an external Linux GPU box [Vast.ai](https://vast.ai/).

---

## Day 1 — Local infra setup (kind + Helm + repo skeleton)

### 1) Install Xcode Command Line Tools
```bash
xcode-select --install || true
```

### 2) Install Homebrew (skip if already installed)
```bash
which brew >/dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 3) Install required tools
```bash
brew update
brew install kubectl helm kind jq yq
brew install k6
```

Verify:
```bash
kubectl version --client
helm version
kind version
k6 version
```

### 4) Install and start Docker Desktop
- Install Docker Desktop for Mac (Apple Silicon)
- Start Docker Desktop

Verify Docker is running:
```bash
docker info >/dev/null && echo "Docker is running ✅"
```

### 5) Create the project repo
```bash
mkdir -p ~/projects
cd ~/projects
mkdir vllm-infra-capstone
cd vllm-infra-capstone
git init
```

Create `.gitignore`:
```bash
cat > .gitignore <<'EOF'
.DS_Store
**/__pycache__/
*.pyc
.venv/
.env
EOF
```

### 6) Create the folder structure
```bash
mkdir -p charts/llm charts/observability loadtest scripts docs mock_server results
```

### 7) Add a Makefile for common commands
Create `Makefile`:
```bash
cat > Makefile <<'EOF'
KIND_CLUSTER ?= vllm-kind
NAMESPACE ?= llm

kind-up:
	kind create cluster --name $(KIND_CLUSTER)

kind-down:
	kind delete cluster --name $(KIND_CLUSTER)

ns:
	kubectl create namespace $(NAMESPACE) --dry-run=client -o yaml | kubectl apply -f -

ctx:
	kubectl cluster-info
	kubectl get nodes
EOF
```

### 8) Create a local Kubernetes cluster (kind)
```bash
make kind-up
```

Verify cluster health:
```bash
make ctx
kubectl get pods -A
```

### 9) Create the working namespace
```bash
make ns
kubectl get ns | grep llm
```

### 10) Sanity check: deploy nginx and port-forward (recommended)
Deploy nginx:
```bash
kubectl -n llm create deployment hello --image=nginx
kubectl -n llm expose deployment hello --port 80
kubectl -n llm get pods,svc
```

Port-forward:
```bash
kubectl -n llm port-forward svc/hello 8080:80
```

In another terminal:
```bash
curl -I http://127.0.0.1:8080
```

Cleanup:
```bash
kubectl -n llm delete svc/hello
kubectl -n llm delete deployment/hello
```
