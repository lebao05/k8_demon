# Kubernetes Demo Setup

## Overview

This repository contains a small JavaScript HTTP application and a local Kubernetes learning environment powered by Kind. The app uses Node.js built-in modules, so there is no package installation step.

The project is published at [github.com/lebao05/k8_demon](https://github.com/lebao05/k8_demon).

## Application

- `app/server.js` serves a JSON response with the app name, configurable greeting, pod hostname, Node.js version, and whether a demo secret was injected.
- `/healthz` and `/readyz` return `ok` for Kubernetes health checks.
- Unknown paths return HTTP 404.
- `Dockerfile` packages the app in a Node.js 22 Alpine image and runs it as a non-root user.

The demo intentionally does not return the value of the Kubernetes Secret. The committed Secret value is for learning only and is not a real credential.

## Kubernetes resources

The base manifests in `k8s/base/` are installed in the `k8-learning` namespace:

- **Namespace** separates the demo's resources.
- **Deployment** runs two app replicas, with labels, resource requests and limits, startup/liveness/readiness probes, and container security settings.
- **NodePort Service** routes traffic to app Pods and exposes the demo on port `8080` of the local machine through the Kind port mapping.
- **ConfigMap and Secret** provide environment variables to the application.
- **HorizontalPodAutoscaler** demonstrates CPU-based scaling from two to five replicas. Automatic scaling requires a metrics API such as metrics-server.
- **Job** runs a one-off command.
- **CronJob** runs a command every five minutes.
- **Kustomization** groups the base resources for a single `kubectl apply -k` operation.

Optional manifests in `k8s/optional/` demonstrate:

- **PersistentVolumeClaim and Pod** for storage that remains after the Pod is recreated.
- **RBAC** with a ServiceAccount and a Role restricted to reading Pods in the namespace.
- **Ingress** routing. An Ingress controller must be installed separately before it can route traffic.

## Local cluster and scripts

`k8s/kind-config.yaml` creates a Kind cluster named `k8-learning` and maps host port `8080` to NodePort `30080`.

The `scripts/start.ps1` script checks for Docker, Kind, and kubectl, creates the cluster if needed, builds the image, loads it into Kind, applies the base manifests, and waits for the Deployment to become ready. `scripts/stop.ps1` removes the demo namespace and deletes the Kind cluster.

## Prerequisites

- Windows and PowerShell
- Docker Desktop, running
- Kind
- kubectl

The startup instructions use a process-scoped PowerShell execution-policy override; this does not change the machine-wide policy.

## Run the demo

From the repository directory:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\start.ps1
```

Open [http://localhost:8080](http://localhost:8080). The app response includes the serving Pod's name, so repeated requests can show Service load balancing.

Useful commands:

```powershell
kubectl get all -n k8-learning
kubectl get pods -n k8-learning --show-labels
kubectl describe deployment demo-web -n k8-learning
kubectl logs -n k8-learning -l app=demo-web --all-containers=true
kubectl get jobs,cronjobs,hpa -n k8-learning
```

For detailed guided exercises and optional labs, see [README.md](README.md).

## Stop and clean up

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\stop.ps1
```

The cleanup script deletes the `k8-learning` namespace and the `k8-learning` Kind cluster.
