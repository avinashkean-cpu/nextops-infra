# Remote state backend using Azure Blob Storage with Azure AD (Entra ID) auth.
# Uncomment below when ready to use Azure remote state and pass:
#   terraform init -backend-config="resource_group_name=..." -backend-config="storage_account_name=..."
# terraform {
#   backend "azurerm" {
#     key              = "prod.terraform.tfstate"
#     container_name   = "tfstate"
#     use_azuread_auth = true
#   }
# }
