# NextOps Azure Secure & Scalable Infrastructure

Production-grade, zero-trust, autoscaling Azure application infrastructure structured across `dev`, `qa`, and `prod` environments using modular Terraform (`azurerm ~> 4.0`).

## Architecture Overview

```mermaid
flowchart LR
    User([Internet Users]) -->|HTTPS 443| AppGW[Application Gateway WAF v2<br/>OWASP 3.2 + Bot Manager]
    Admin([Operators]) -->|Azure Portal / CLI| Bastion[Azure Bastion]
    AppGW -->|Private HTTP/S| VMSS[Linux VM Scale Set<br/>Ubuntu 24.04 LTS + Autoscale]
    Bastion -->|SSH 22 Only| VMSS
    Bastion -->|SSH 22 Only| MgmtVM[Private Management VM]
    VMSS -->|Private Endpoint| KV[(Azure Key Vault<br/>RBAC + Purge Protection)]
    VMSS -->|Outbound Internet| NAT[NAT Gateway<br/>Static Egress IP]
    AppGW -.->|Diagnostics| LAW[(Log Analytics + Security Insights)]
    VMSS -.->|Azure Monitor Agent| LAW
    KV -.->|Audit Events| LAW
```

## Directory Structure

- `environment/{dev,qa,prod}`: Environment-specific root configurations (`versions.tf`, `providers.tf`, `backend.tf`, `main.tf`, `variables.tf`, `outputs.tf`, `terraform.tfvars`)
- `modules/application_stack`: Shared landing-zone composition wiring all security, networking, compute, and observability modules
- `modules/azurerm_resource_group`: Resource Group wrapper with validation
- `modules/azurerm_virtual_network`: VNet with optional DDoS Protection Plan and diagnostics
- `modules/azurerm_subnet`: Segmented subnets with `default_outbound_access_enabled = false` and Private Endpoint network policies
- `modules/azurerm_network_security_group`: Zero-trust NSGs with explicit `DenyAllInbound` rules and diagnostics
- `modules/azurerm_nat_gateway`: Static-IP NAT Gateway for controlled outbound updates
- `modules/azurerm_log_analytics`: Log Analytics Workspace + Microsoft Security Insights solution
- `modules/azurerm_key_vault`: RBAC-enforced Key Vault with purge protection, 90-day soft delete, Private Endpoint, and Private DNS
- `modules/azurerm_bastion`: Azure Bastion for passwordless, zero-public-IP SSH access
- `modules/azurerm_application_gateway`: Zone-aware Autoscaling `WAF_v2` (OWASP 3.2, TLS 1.2+ `AppGwSslPolicy20220101S`)
- `modules/azurerm_vmss`: Trusted Launch (`Secure Boot` + `vTPM`) Linux VMSS with CPU autoscaling and System-Assigned Managed Identity
- `modules/azurerm_virtual_machine`: Hardened private Linux VM for operations/management

## Security Controls Implemented

1. **Network Zero Trust**: No public IPs on VMSS or management VMs; strict subnet segmentation (`snet-appgw`, `snet-app`, `snet-pe`, `snet-mgmt`, `AzureBastionSubnet`); explicit `DenyAllInbound` NSGs; NAT Gateway for deterministic egress.
2. **Perimeter Defense**: Application Gateway `WAF_v2` with OWASP CRS 3.2 + Microsoft Bot Manager (`Prevention` mode in QA/Prod), TLS 1.2+ policy, and HTTP-to-HTTPS redirect when a Key Vault TLS cert is attached.
3. **Identity & Secrets**: Password SSH authentication disabled (`ssh_public_key` required); RBAC-only Key Vault (`public_network_access_enabled = false`, Private Endpoint + Private DNS, purge protection, 90-day soft delete); Managed Identities with least-privilege `Key Vault Secrets User`.
4. **Compute Hardening**: Trusted Launch (Secure Boot + vTPM), `ufw` + `fail2ban` + `unattended-upgrades` via cloud-init, `EncryptionAtHost` enabled in `prod`.
5. **Observability & IaC Security Tooling**:
   - Diagnostic logs exported to Log Analytics across VNet, NSGs, App Gateway WAF, Key Vault, Bastion, and VMSS (`AzureMonitorLinuxAgent`).
   - `.tflint.hcl`, `.checkov.yaml`, `trivy.yaml`, `.pre-commit-config.yaml`, and GitHub Actions CI ([terraform-security.yml](file:///.github/workflows/terraform-security.yml)) plus local runner ([security-scan.ps1](file:///scripts/security-scan.ps1)).

## Deployment Guide

### Prerequisites

1. Register `EncryptionAtHost` on your Azure subscription before deploying `prod`:
   ```powershell
   az feature register --namespace Microsoft.Compute --name EncryptionAtHost
   ```
2. Provide your OpenSSH public key via environment variable (never commit keys):
   ```powershell
   $env:TF_VAR_ssh_public_key = Get-Content "$HOME\.ssh\id_ed25519.pub" -Raw
   ```

### Initialize and Apply (Example: `dev`)

```powershell
cd environment/dev
terraform init `
  -backend-config="resource_group_name=<tfstate-rg>" `
  -backend-config="storage_account_name=<tfstate-sa>"
terraform plan
terraform apply
```

### Run Local Security & Validation Checks

```powershell
.\scripts\security-scan.ps1
```
