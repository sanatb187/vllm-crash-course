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
