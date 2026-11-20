# Terraform

Infrastructure as code. One folder per project; `labs/` holds smaller learning exercises.

| Folder | What | Cloud |
|---|---|---|
| [azure-flask/](azure-flask/) | Flask platform: network, ACR, AKS (modules + per-component dev stacks, remote state) | Azure |
| [labs/k8s-basics/](labs/k8s-basics/) | Flask app on minikube via the Kubernetes provider (dev/prod tfvars) | Local |

Related repos:
- [docker](https://github.com/SathishKumar-21/docker): app images
- [kubernetes](https://github.com/SathishKumar-21/kubernetes): manifests deployed to the AKS cluster built here

State files are never committed. Remote state lives in Azure Storage (see `azure-flask/bootstrap`).
