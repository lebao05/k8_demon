# Kubernetes Learning Demo

A small JavaScript HTTP app plus a local Kind cluster to explore core Kubernetes concepts. The app uses only Node.js built-ins, so there is no npm install step.

## What this demo covers

| Concept | Where to look |
| --- | --- |
| Namespace and declarative resources | `k8s/base/namespace.yaml`, `k8s/base/kustomization.yaml` |
| Pods, Deployments, labels, replicas, rolling updates | `k8s/base/deployment.yaml` |
| ClusterIP/NodePort Service and service discovery | `k8s/base/service.yaml` |
| ConfigMaps and Secrets as environment variables | `k8s/base/configmap.yaml`, `k8s/base/secret.yaml` |
| Startup, liveness, and readiness probes | `k8s/base/deployment.yaml` |
| Resource requests and limits | `k8s/base/deployment.yaml` |
| Horizontal autoscaling | `k8s/base/hpa.yaml` |
| One-off and scheduled work | `k8s/base/job.yaml`, `k8s/base/cronjob.yaml` |
| PersistentVolumeClaim and volume mount | `k8s/optional/storage-demo.yaml` |
| Ingress routing | `k8s/optional/ingress.yaml` |
| Service accounts and least-privilege RBAC | `k8s/optional/rbac.yaml` |
| Container image and non-root runtime | `Dockerfile` |

This is a hands-on starter, not an exhaustive catalog of every Kubernetes API. The manifests demonstrate common learning concepts; production clusters need additional operational, security, and availability design.

## Prerequisites

- Windows with PowerShell
- Docker Desktop installed and running
- `kubectl` installed
- Kind installed

Verify the tools:

```powershell
docker version
kubectl version --client
kind version
```

Install guides: [Docker Desktop](https://docs.docker.com/desktop/), [kubectl](https://kubernetes.io/docs/tasks/tools/), [Kind](https://kind.sigs.k8s.io/docs/user/quick-start/).

## Start the demo

From the project directory:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\start.ps1
```

The script creates a local cluster if needed, builds the JavaScript app image, loads it into Kind, applies the base manifests, and waits for the Deployment. Open [http://localhost:8080](http://localhost:8080). Refresh several times to see the Service route requests to different pods. The response includes the pod name and demo configuration values.
The execution-policy override applies only to this PowerShell process; it does not change your machine's policy.

## Guided exploration

Run these commands in PowerShell:

```powershell
# See the objects created in the learning namespace
kubectl get all -n k8-learning
kubectl get configmap,secret,hpa,cronjob -n k8-learning

# Inspect the two application pods and their labels
kubectl get pods -n k8-learning --show-labels
kubectl describe deployment demo-web -n k8-learning

# Follow logs and see which pod served a request
kubectl logs -n k8-learning -l app=demo-web --all-containers=true
Invoke-RestMethod http://localhost:8080

# Change the desired replica count (the HPA may later reconcile it)
kubectl scale deployment/demo-web --replicas=3 -n k8-learning
kubectl get pods -n k8-learning -w

# See the completed Job and its output
kubectl get jobs -n k8-learning
kubectl logs job/hello-job -n k8-learning

# Observe the scheduled task
kubectl get cronjobs,jobs -n k8-learning
```

To try a rolling update, edit `app/server.js`, then rebuild and reload the image:

```powershell
docker build -t k8-learning-demo:1.0 .
kind load docker-image k8-learning-demo:1.0 --name k8-learning
kubectl rollout restart deployment/demo-web -n k8-learning
kubectl rollout status deployment/demo-web -n k8-learning
kubectl rollout history deployment/demo-web -n k8-learning
```

The Secret is intentionally a fake learning value. The app reports only whether the variable was injected, never its value. Kubernetes Secret data is base64-encoded by default, not encrypted just because it is a Secret. Never use real credentials in this repository or expose secrets in an application response.

## Optional labs

### Persistent storage

Create a PVC and a small writer Pod:

```powershell
kubectl apply -f .\k8s\optional\storage-demo.yaml
kubectl get pvc,pod -n k8-learning
kubectl exec -n k8-learning storage-demo -- cat /data/visits.log
```

Delete and recreate the `storage-demo` Pod (but keep the PVC) to see that the file remains:

```powershell
kubectl delete pod storage-demo -n k8-learning
kubectl apply -f .\k8s\optional\storage-demo.yaml
kubectl exec -n k8-learning storage-demo -- cat /data/visits.log
```

### RBAC

```powershell
kubectl apply -f .\k8s\optional\rbac.yaml
kubectl auth can-i list pods --as=system:serviceaccount:k8-learning:read-pods -n k8-learning
kubectl auth can-i delete pods --as=system:serviceaccount:k8-learning:read-pods -n k8-learning
```

Expected answers: `yes`, then `no`.

### Ingress

An Ingress resource needs an Ingress controller; Kubernetes does not provide one by default. Install an NGINX Ingress controller compatible with Kind first, then apply:

```powershell
kubectl apply -f .\k8s\optional\ingress.yaml
kubectl get ingress -n k8-learning
```

The host in this example is `demo.local`; configure that name to resolve to your local cluster/controller before testing it. The default NodePort route at `http://localhost:8080` works without an Ingress controller.

### Horizontal Pod Autoscaler

The HPA manifest is applied with the base demo. CPU-based scaling requires a metrics API (usually metrics-server) in the cluster. Without it, inspect `kubectl describe hpa demo-web -n k8-learning` to see the missing-metrics condition. Add a metrics-server appropriate for your Kind setup before expecting automatic scaling.

## Cleanup

Remove the namespace and the Kind cluster:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\stop.ps1
```
