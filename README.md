# Watchn - Istio Service Mesh Demo

Watchn is a microservices demo application (7 services, 4 languages) with **Istio service mesh** implementation for traffic management, mTLS security, and observability.

## Architecture

```
                    [Istio Ingress Gateway]
                            |
                    [VirtualService: ui]
                            |
                     +-----+------+
                     |     |      |
                   [UI] [Cart] [Catalog ...]
                    |     |      |
               [Redis] [Mongo] [MySQL ...]
```

| Component | Language | Dependencies  | Description |
|-----------|----------|---------------|-------------|
| UI | Java | - | Aggregates API calls, renders HTML UI |
| Catalog | Go | MySQL | Product catalog API |
| Carts | Java | MongoDB | Shopping cart API |
| Orders | Java | MySQL | Orders API |
| Checkout | Node.js | Redis | Checkout orchestration |
| Payments | Node.js | MySQL | Payment processing |
| Assets | Nginx | - | Serves static product images |

## Istio Features

- **mTLS STRICT** — `PeerAuthentication` enforces mutual TLS between all services
- **Ingress Gateway** — Routes external traffic to the UI via `Gateway` + `VirtualService`
- **Destination Rules** — `ISTIO_MUTUAL` TLS policies for all 7 services
- **Observability** — Kiali (topology graph), Prometheus (metrics), Grafana (dashboards), Jaeger (tracing)

## Prerequisites

- Docker Desktop (Windows) with Kubernetes enabled, or Minikube
- Helm CLI
- `kubectl` configured

## Setup

### 1. Start Cluster

```bash
minikube start --memory=6g --cpus=4
```

### 2. Install Istio (v1.25.2)

```bash
kubectl create namespace istio-system

helm install istio-base istio/base -n istio-system --version 1.25.2
helm install istiod istio/istiod -n istio-system --version 1.25.2 --wait
helm install istio-ingress istio/gateway -n istio-system --version 1.25.2 --wait
```

### 3. Deploy Application

```bash
kubectl label namespace watchn istio-injection=enabled
kubectl apply -f deploy/kubernetes/
```

### 4. Apply Istio Configuration

```bash
kubectl apply -f deploy/istio/peer-authentication.yaml   # mTLS STRICT
kubectl apply -f deploy/istio/watchn-gateway.yaml        # Gateway + VirtualService
kubectl apply -f deploy/istio/destination-rules.yaml     # ISTIO_MUTUAL policies
```

### 5. Install Addons (Observability)

```bash
kubectl apply -f istio-addons/prometheus.yaml
kubectl apply -f istio-addons/grafana.yaml
kubectl apply -f istio-addons/kiali.yaml
kubectl apply -f istio-addons/jaeger.yaml
```

## Accessing Services

```bash
# UI (via Istio Ingress Gateway)
kubectl port-forward svc/istio-ingress -n istio-system 8080:80

# Kiali
kubectl port-forward svc/kiali -n istio-system 20001:20001

# Grafana (admin/admin)
kubectl port-forward svc/grafana -n istio-system 3000:3000

# Prometheus
kubectl port-forward svc/prometheus -n istio-system 9090:9090
```

| Service | URL |
|---------|-----|
| UI | http://localhost:8080 |
| Kiali | http://localhost:20001 |
| Grafana | http://localhost:3000 |
| Prometheus | http://localhost:9090 |

## Verifying Istio

Check sidecar injection (all pods should show `2/2 READY`):

```bash
kubectl get pods -n watchn
```

Check Kiali workload graph — every service should show `istioSidecar: true`.

Verify mTLS:

```bash
kubectl exec -n watchn deploy/ui -c istio-proxy -- curl -s http://cart:8082/health
```

## Project Structure

```
deploy/
  kubernetes/        - K8s Deployment + Service manifests for all services
  istio/             - Istio configs (PeerAuthentication, Gateway, DestinationRules)
istio-addons/        - Prometheus, Grafana, Kiali, Jaeger addon YAMLs
src/                 - Application source code (7 microservices)
```
