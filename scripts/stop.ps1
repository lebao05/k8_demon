$ErrorActionPreference = "Stop"

kubectl delete namespace k8-learning --ignore-not-found
if ($LASTEXITCODE -ne 0) { throw "Could not delete the demo namespace." }

kind delete cluster --name k8-learning
if ($LASTEXITCODE -ne 0) { throw "Could not delete the Kind cluster." }
