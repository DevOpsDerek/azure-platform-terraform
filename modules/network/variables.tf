variable "name" {
  description = "Base name for the network."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group to create the network in."
  type        = string
}

variable "address_space" {
  description = "Address ranges for the virtual network."
  type        = list(string)
}

variable "node_subnet_cidr" {
  description = "Address range for AKS nodes. Pods use a separate overlay range, so this only needs to fit the nodes."
  type        = string
}

variable "tags" {
  description = "Tags for every resource."
  type        = map(string)
}
