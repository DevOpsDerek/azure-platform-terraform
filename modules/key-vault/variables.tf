variable "name" {
  description = "Vault name. It must be unique across Azure."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,22}[a-z0-9]$", var.name))
    error_message = "name must be 3 to 24 lowercase letters, numbers or hyphens, starting with a letter."
  }
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the vault in."
  type        = string
}

variable "purge_protection_enabled" {
  description = "Stops anyone permanently deleting secrets early. It cannot be turned off again."
  type        = bool
}

variable "allowed_ip_ranges" {
  description = "Address ranges allowed to reach the vault."
  type        = list(string)
}

variable "allowed_subnet_ids" {
  description = "Subnets allowed to reach the vault."
  type        = list(string)
}

variable "tags" {
  description = "Tags for the vault."
  type        = map(string)
}
