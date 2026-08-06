# Enterprise Private AKS Platform — Workload Identity, ACR Private Endpoint & Flux v2 GitOps

Production-hardened **Azure Kubernetes Service (AKS)** landing zone featuring a **Private API Server**, **Azure CNI Overlay**, **Microsoft Entra ID RBAC** (local accounts disabled), **OIDC Workload Identity**, **Azure Key Vault Secrets Store CSI Driver**, **Private Azure Container Registry (ACR)**, **Azure Policy for AKS**, and **Flux v2 GitOps** manifests.

## Architecture Overview

![Private AKS Enterprise Architecture](docs/images/architecture.png)

## Deployment Workflow

![Private AKS Deployment Flow](docs/images/deployment-flow.png)

## Repository Contents

| Path | Description |
|---|---|
| `bicep/private-aks-cluster.bicep` | Deploys Private AKS (System + User node pools, Azure CNI Overlay, Entra RBAC, OIDC, Key Vault CSI, Azure Policy, OMS Agent) + Premium ACR with Private Endpoint and `AcrPull` role assignment. |
| `gitops/base/namespace.yaml` | Production namespace with Pod Security Standards (`restricted`) labels. |
| `gitops/base/secret-provider-class.yaml` | Key Vault CSI `SecretProviderClass` using Entra Workload Identity (zero client secrets). |
| `gitops/base/deployment-hardened.yaml` | Non-root, read-only root filesystem, dropped capabilities, resource limits, and topology spread constraints. |
| `scripts/Bootstrap-AksGitOpsAndRBAC.ps1` | Enables Flux v2 cluster extension, binds GitOps reconciliation, and audits cluster RBAC bindings. |
| `kql/aks-container-insights.kql` | KQL queries for OOMKilled pods, node CPU/memory pressure, and Azure Policy Gatekeeper denials. |
| `runbooks/aks-upgrade-and-dr-sop.md` | Zero-downtime node image & Kubernetes minor version upgrade procedure. |


## Field Notes & Production Gotchas

- Taint the AKS `systempool` with `CriticalAddonsOnly=true:NoSchedule` from day one so application memory spikes never starve CoreDNS or kube-system pods.

## Real-World Enterprise Context (Saudi Arabia & Egypt)

Enterprise Private AKS cluster in Azure UAE North for regulated financial/government workloads in KSA & Egypt using Azure CNI Overlay, Entra ID RBAC, OIDC Workload Identity (zero secrets), Private ACR, Key Vault CSI Driver, and Flux v2 GitOps.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **Azure** | Hub-Spoke VNet with Private DNS Zone (`privatelink.<region>.azmk8s.io`), Private ACR, Key Vault |
| **Tooling** | Azure CLI, `kubectl`, `kubelogin`, `flux` CLI, Bicep CLI on private jump box |
| **Identity** | Entra ID Admin Group Object ID + OIDC Issuer enabled on AKS |
| **Ports** | TCP 443 via Private Endpoint / Bastion / VPN (zero public Kubernetes API exposure) |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/azure-private-aks-workload-identity-gitops.git
   cd azure-private-aks-workload-identity-gitops
   ```
2. **Validate & Deploy Azure Infrastructure (Bicep):**
   ```bash
   az deployment group what-if --resource-group rg-prod-mena-01 --template-file bicep/private-aks-cluster.bicep
   az deployment group create  --resource-group rg-prod-mena-01 --template-file bicep/private-aks-cluster.bicep
   ```
3. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\scripts\Bootstrap-AksGitOpsAndRBAC.ps1
   ```
4. **Import Policies, Queries & Dashboards:**
   Import `kql/aks-container-insights.kql` into Microsoft Sentinel / Defender XDR / Entra ID / Intune / Grafana and validate in Report-Only / Audit mode before enforcement.

## Post-Deployment Verification Commands

```bash
kubectl get nodes -o wide && kubectl get pods -A
flux get kustomizations -A  # Verify GitOps reconciliation status = Ready
Verify pod authenticates to Key Vault via OIDC Workload Identity with zero stored secrets
```

## KSA & Egypt Multi-Site Topology & IP Plan

![azure-private-aks-workload-identity-gitops Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
