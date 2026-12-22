locals {
  name = "${var.name_prefix}-${var.environment}"

  tags = merge(
    {
      environment = var.environment
      managed_by  = "terraform"
      owner       = "platform-team"
      costcenter  = "shared-platform"
    },
    var.tags
  )
}

resource "azurerm_resource_group" "platform" {
  name     = "rg-${local.name}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_log_analytics_workspace" "platform" {
  name                = "log-${local.name}"
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  daily_quota_gb      = var.log_daily_quota_gb
  tags                = local.tags
}

module "network" {
  source = "./modules/network"

  name                = local.name
  location            = azurerm_resource_group.platform.location
  resource_group_name = azurerm_resource_group.platform.name
  address_space       = var.address_space
  node_subnet_cidr    = var.node_subnet_cidr
  tags                = local.tags
}

module "aks" {
  source = "./modules/aks"

  name                       = local.name
  location                   = azurerm_resource_group.platform.location
  resource_group_name        = azurerm_resource_group.platform.name
  kubernetes_version         = var.kubernetes_version
  sku_tier                   = var.sku_tier
  authorized_ip_ranges       = var.authorized_ip_ranges
  admin_group_object_ids     = var.admin_group_object_ids
  node_subnet_id             = module.network.node_subnet_id
  node_vm_size               = var.node_vm_size
  zones                      = var.zones
  system_nodes               = var.system_nodes
  app_nodes                  = var.app_nodes
  pod_cidr                   = var.pod_cidr
  service_cidr               = var.service_cidr
  log_analytics_workspace_id = azurerm_log_analytics_workspace.platform.id
  tags                       = local.tags
}

module "key_vault" {
  source = "./modules/key-vault"

  # Vault names are shared across Azure, so add a suffix unique to this subscription.
  name                     = "kv-${local.name}-${substr(sha1("${var.subscription_id}/${local.name}"), 0, 6)}"
  location                 = azurerm_resource_group.platform.location
  resource_group_name      = azurerm_resource_group.platform.name
  purge_protection_enabled = var.key_vault_purge_protection
  allowed_ip_ranges        = var.authorized_ip_ranges
  allowed_subnet_ids       = [module.network.node_subnet_id]
  tags                     = local.tags
}

module "governance" {
  source = "./modules/governance"

  subscription_guid = var.subscription_id
  required_tags     = var.required_tags
  enforcement_mode  = var.enforcement_mode
  policy_exemptions = var.policy_exemptions
}
