variable "name" {
  description = "Base name for the cluster."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the cluster in."
  type        = string
}

variable "tags" {
  description = "Tags for every resource."
  type        = map(string)
}

variable "kubernetes_version" {
  description = "Kubernetes minor version, such as 1.36. AKS applies patch releases automatically."
  type        = string

  validation {
    condition     = can(regex("^1\\.[0-9]+$", var.kubernetes_version))
    error_message = "kubernetes_version must be a minor version such as 1.36, because AKS manages patch releases."
  }
}

variable "sku_tier" {
  description = "Free has no uptime guarantee. Use Standard for anything people depend on."
  type        = string

  validation {
    condition     = contains(["Free", "Standard", "Premium"], var.sku_tier)
    error_message = "sku_tier must be Free, Standard or Premium."
  }
}

variable "authorized_ip_ranges" {
  description = "Address ranges allowed to reach the Kubernetes API."
  type        = list(string)

  validation {
    condition     = length(var.authorized_ip_ranges) > 0 && !contains(var.authorized_ip_ranges, "0.0.0.0/0")
    error_message = "authorized_ip_ranges must list specific ranges. An empty list or 0.0.0.0/0 would open the Kubernetes API to the internet."
  }
}

variable "admin_group_object_ids" {
  description = "Entra ID groups that administer the cluster. If empty, grant access with Azure role assignments instead."
  type        = list(string)
}

variable "node_subnet_id" {
  description = "Subnet for the nodes."
  type        = string
}

variable "node_vm_size" {
  description = "VM size for both node pools."
  type        = string
}

variable "zones" {
  description = "Availability zones to spread nodes across."
  type        = list(string)
}

variable "system_nodes" {
  description = "Autoscaling limits for the system pool."
  type        = object({ min = number, max = number })

  validation {
    condition     = var.system_nodes.min >= 1 && var.system_nodes.max >= var.system_nodes.min
    error_message = "system_nodes needs a min of at least 1 and a max no smaller than min."
  }
}

variable "app_nodes" {
  description = "Autoscaling limits for the application pool. A min of 0 costs nothing while no applications run."
  type        = object({ min = number, max = number })

  validation {
    condition     = var.app_nodes.min >= 0 && var.app_nodes.max >= max(1, var.app_nodes.min)
    error_message = "app_nodes needs a max of at least 1 and no smaller than min."
  }
}

variable "pod_cidr" {
  description = "Overlay address range for pods."
  type        = string
}

variable "service_cidr" {
  description = "Address range for Kubernetes services."
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "Workspace for container logs and metrics."
  type        = string
}
