$ErrorActionPreference = "Stop"

$clusterName = "k8-learning"
$image = "k8-learning-demo:1.0"

if (-not (Get-Command kind -ErrorAction SilentlyContinue)) {
    throw "Kind is required. Install it first: https://kind.sigs.k8s.io/"
}
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw "Docker is required and must be running."
}
if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
    throw "kubectl is required. Install it first: https://kubernetes.io/docs/tasks/tools/"
}

$clusters = kind get clusters
if ($clusters -notcontains $clusterName) {
    kind create cluster --config .\k8s\kind-config.yaml
    if ($LASTEXITCODE -ne 0) { throw "Kind cluster creation failed." }
}

docker build -t $image .
if ($LASTEXITCODE -ne 0) { throw "Docker image build failed." }

kind load docker-image $image --name $clusterName
if ($LASTEXITCODE -ne 0) { throw "Loading the image into Kind failed." }

kubectl apply -k .\k8s\base
if ($LASTEXITCODE -ne 0) { throw "Applying Kubernetes resources failed." }

kubectl rollout status deployment/demo-web --namespace k8-learning --timeout=120s
if ($LASTEXITCODE -ne 0) { throw "The demo Deployment did not become ready." }

Write-Host ""
Write-Host "Demo is ready: http://localhost:8080"
Write-Host "Try: kubectl get all -n k8-learning"
