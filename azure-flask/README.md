# Azure infrastructure (Terraform)

Flask app platform on Azure, built step by step: network → VM → ACR → AKS.

Kubernetes manifests: [kubernetes/flask/aks](https://github.com/SathishKumar-21/kubernetes/tree/main/flask/aks) · App image: [docker/flask-app](https://github.com/SathishKumar-21/docker/tree/main/flask-app)

## Layout

```
azure-flask/
├── bootstrap/              State storage (tfstate-rg, storage account, container). Local state.
├── modules/                Reusable building blocks — no provider config, no hard-coded values
│   ├── network/            VNet, app-subnet + NSG, aks-subnet (AKS manages its own NSG)
│   ├── vm/                 Public IP, NIC, Ubuntu VM (key-only SSH)
│   ├── platform/           Container registry (ACR)
│   └── aks/                AKS cluster (Azure CNI Overlay, BYO subnet) + AcrPull / Network Contributor roles
└── environments/
    └── dev/                One root per component, each with its own state file
        ├── network/        Resource group + network module   → dev/network.tfstate
        ├── vm/             VM module (reads RG + subnet)      → dev/vm.tfstate
        ├── platform/       Platform module (reads RG)         → dev/platform.tfstate
        └── aks/            AKS module (reads RG, subnet, ACR) → dev/aks.tfstate
```

**Modules** say *what* to build. **Environments** say *where* and *with which values*
(`terraform.tfvars`). A prod environment would reuse the same modules with different values.

## Usage

```bash
az login --tenant <your-tenant-domain>
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)

cd environments/dev/network && terraform init && terraform apply
cd ../platform               && terraform init && terraform apply
cd ../aks                    && terraform init && terraform apply   # costs money
cd ../vm                     && terraform init && terraform apply   # optional, costs money

az aks get-credentials -g flask-dev-rg -n flask-dev-aks   # then deploy manifests from the kubernetes repo
```

Apply order: **bootstrap → network → platform → aks / vm**. Destroy in reverse order.

**Cost:** destroy the `aks` stack at the end of each session (`terraform destroy` in `environments/dev/aks`).
Network and ACR are cheap and stay up.

## Conventions

- Names: `<project>-<environment>-<resource>` (e.g. `flask-dev-vnet`); ACR has no hyphens.
- Tags on everything: `project`, `environment`, `managed_by`, `owner`.
- Cross-stack references use `data` sources by name, so stacks stay loosely coupled.
- No subscription IDs or secrets in code: the subscription comes from `ARM_SUBSCRIPTION_ID`.
- The state backend uses Entra ID auth (`use_azuread_auth`). Your identity needs
  **Storage Blob Data Contributor** on the state storage account (data plane).
