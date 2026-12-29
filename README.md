# Azure Linux Virtual Machine Terraform Module

<p align="center">
  <img src="https://img.shields.io/badge/Terraform-IaC-7B42BC?logo=terraform" alt="Terraform">
  <img src="https://img.shields.io/badge/Cloud-Microsoft%20Azure-0078D4?logo=microsoftazure" alt="Azure">
  <img src="https://img.shields.io/badge/OS-Linux-orange?logo=linux" alt="Linux">
</p>

## Overview

This Terraform module provisions one or multiple Azure Linux Virtual Machines using reusable configurations and `for_each`.

The module supports password-based authentication, existing Network Interface integration, configurable OS disks, custom Linux images, resource tags, and configurable timeouts.

## Features

- Create single or multiple Linux Virtual Machines.
- Support multiple environments: Dev, UAT, and Prod.
- Password-based authentication (without SSH public keys).
- Attach existing Network Interfaces.
- Configure VM size and location.
- Configure OS disk caching, storage type, and disk size.
- Configure custom Linux image using publisher, offer, SKU, and version.
- Apply custom resource tags.
- Configure resource operation timeouts.
- Reusable Terraform module using `for_each`.

## Requirements

| Name | Version |
|---|---|
| Terraform | >= 1.0 |
| AzureRM Provider | Compatible version |

## Resources

| Resource | Type |
|---|---|
| azurerm_linux_virtual_machine | Resource |
| azurerm_resource_group | Data Source |
| azurerm_network_interface | Data Source |

## Authentication

This module uses Linux VM password authentication.

```hcl
admin_username                  = each.value.admin_username
admin_password                  = each.value.password
disable_password_authentication = false
```

SSH public key authentication is not required.

**Security:** Never commit passwords to GitHub. Use sensitive Terraform variables, environment variables, or Azure Key Vault for secret management. Protect your Terraform state because it may contain sensitive values.

## Module Structure

```text
Linux-VM/
│
├── main.tf
├── variables.tf
├── data.tf
├── outputs.tf
├── providers.tf
└── README.md
```

## Input Variables

| Variable | Description | Type | Required |
|---|---|---|---|
| environment | Deployment environment | string | Yes |
| virtual_machines | Linux VM configuration | map(object) | Yes |
| name | VM name | string | Yes |
| resource_group_name | Existing Resource Group name | string | Yes |
| network_interface_name | Existing NIC name | string | Yes |
| location | Azure region | string | Yes |
| size | Azure VM size | string | Yes |
| admin_username | Linux administrator username | string | Yes |
| password | Linux administrator password | string | Yes |
| image | Linux image configuration | object | Yes |
| os_disk | OS disk configuration | object | No |
| tags | Resource tags | map(string) | No |
| timeouts | Resource operation timeouts | object | No |

## Environment Validation

Supported environments:

```hcl
validation {
  condition     = contains(["dev", "uat", "prod"], lower(var.environment))
  error_message = "Environment must be dev, uat, or prod."
}
```

## Usage

### 1. Configure the module

```hcl
module "Linux_VM" {
  source = "git::https://github.com/YOUR_USERNAME/YOUR_LINUX_VM_REPOSITORY.git"

  environment     = var.environment
  virtual_machines = var.virtual_machines
}
```

Replace the repository URL with your actual GitHub repository URL.

### 2. Configure terraform.tfvars

```hcl
environment = "dev"

virtual_machines = {
  mono-frontend = {
    name                   = "mono-frontend"
    resource_group_name    = "dev-rg-india"
    network_interface_name = "dev-nic-mono-frontend"
    location               = "East US"

    size           = "Standard_B2s"
    admin_username = "azureuser"
    password       = var.vm_admin_password

    image = {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-jammy"
      sku       = "22_04-lts-gen2"
      version   = "latest"
    }

    os_disk = {
      caching              = "ReadWrite"
      storage_account_type = "Standard_LRS"
      disk_size_gb         = 30
    }

    tags = {
      Project     = "nxtops-on-mono-Terraform"
      Environment = "Dev"
    }
  }
}
```

### 3. Configure the password securely

Define the password as a sensitive root variable:

```hcl
variable "vm_admin_password" {
  type      = string
  sensitive = true
}
```

Pass it through the `TF_VAR_vm_admin_password` environment variable or a secure secret store.

### 4. Initialize Terraform

```powershell
terraform init
```

### 5. Validate configuration

```powershell
terraform fmt -recursive
terraform validate
```

### 6. Review deployment plan

```powershell
terraform plan
```

### 7. Deploy Linux VM

```powershell
terraform apply
```

### 8. Destroy infrastructure

```powershell
terraform destroy
```

## Important Notes

- The Resource Group must already exist.
- The Network Interface must already exist.
- The configured NIC must be in the same Resource Group and region as the VM.
- The selected VM image and size must be available in the chosen Azure region.
- Use a strong administrator password.
- Do not store passwords in GitHub or commit `terraform.tfvars` containing secrets.
- Secure your Terraform state file and remote backend.

## Author

**Sukhjiwan Singh**

Azure | Terraform | DevOps | Infrastructure as Code
