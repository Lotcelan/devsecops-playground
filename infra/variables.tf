
variable "location" {
  type    = string
  default = "francecentral"
}

variable "rg_name" {
  type    = string
  default = "rg-devsecops-aks"
}

variable "aks_name" {
  type    = string
  default = "aks-devsecops"
}

variable "acr_name" {
  type    = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.29.0"
}