variable "subscription_id" {
  description = "Azure subscription to deploy to, as a GUID."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$", var.subscription_id))
    error_message = "subscription_id must be a GUID, such as 00000000-0000-0000-0000-000000000000."
  }
}

variable "name_prefix" {
  description = "Short prefix for resource names."
  type        = string
  default     = "ref"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,6}$", var.name_prefix))
    error_message = "name_prefix must be 2 to 7 lowercase letters or numbers, starting with a letter, so that every resource name fits Azure's limits."
  }
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "uksouth"
}

variable "kubernetes_version" {
  description = "Kubernetes minor version. AKS supports each one for about a year: 1.36 until June 2027."
  type        = string
  default     = "1.36"
}

variable "sku_tier" {
  description = "AKS tier. Free has no uptime guarantee, so use Standard for production."
  type        = string
  default     = "Free"
}

variable "authorized_ip_ranges" {
  description = "Address ranges allowed to reach the Kubernetes API and Key Vault, such as your office or home address."
  type        = list(string)
}

variable "admin_group_object_ids" {
  description = "Entra ID groups that administer the cluster. If empty, grant access with Azure role assignments."
  type        = list(string)
  default     = []
}

variable "node_vm_size" {
  description = "VM size for AKS nodes."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "zones" {
  description = "Availability zones for AKS nodes."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "system_nodes" {
  description = "Autoscaling limits for the pool that runs cluster components."
  type        = object({ min = number, max = number })
  default     = { min = 1, max = 3 }
}

variable "app_nodes" {
  description = "Autoscaling limits for the pool that runs applications."
  type        = object({ min = number, max = number })
  default     = { min = 0, max = 3 }
}

variable "address_space" {
  description = "Address ranges for the virtual network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "node_subnet_cidr" {
  description = "Address range for AKS nodes."
  type        = string
  default     = "10.10.0.0/24"
}

variable "pod_cidr" {
  description = "Overlay address range for pods. It must not overlap the virtual network."
  type        = string
  default     = "10.244.0.0/16"
}

variable "service_cidr" {
  description = "Address range for Kubernetes services. It must not overlap the virtual network or the pods."
  type        = string
  default     = "10.240.0.0/16"
}

variable "log_daily_quota_gb" {
  description = "Most log data to accept each day, which caps the logging bill."
  type        = number
  default     = 1
}

variable "key_vault_purge_protection" {
  description = "Keep on for anything real. Turn off only for a short-lived test you want to delete completely."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Extra tags. Set owner and costcenter here to replace the defaults."
  type        = map(string)
  default     = {}
}

variable "required_tags" {
  description = "Tags that Azure Policy checks for across the subscription."
  type        = set(string)
  default     = ["owner", "costcenter"]
}

variable "enforcement_mode" {
  description = "DoNotEnforce reports problems. Default blocks them, for every resource in the subscription, so review the report first."
  type        = string
  default     = "DoNotEnforce"
}

variable "policy_exemptions" {
  description = "Optional time-bounded policy exemption requests."
  type = map(object({
    assignment_id = string
    display_name  = string
    requested_by  = string
    justification = string
    review_by     = string
    expires_on    = string
  }))
  default = {}
}
