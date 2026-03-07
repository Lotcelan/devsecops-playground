terraform {
  required_version = ">= 1.5.0"

  backend "azurerm" {
    resource_group_name  = "rg-devsecops-aks"
    storage_account_name = "tfstate99dabb3e"
    container_name       = "tfstate"
    key                  = "devsecops-aks.tfstate"
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

provider "azurerm" {
  features {}
}