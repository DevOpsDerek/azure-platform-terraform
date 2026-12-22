# Runs without Azure: the provider is mocked, so these check the design, not the cloud.
mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id = "11111111-1111-1111-1111-111111111111"
    }
  }

  mock_resource "azurerm_subnet" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ref-dev/providers/Microsoft.Network/virtualNetworks/vnet-ref-dev/subnets/snet-aks-nodes"
    }
  }

  mock_resource "azurerm_log_analytics_workspace" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ref-dev/providers/Microsoft.OperationalInsights/workspaces/log-ref-dev"
    }
  }

  mock_resource "azurerm_user_assigned_identity" {
    defaults = {
      id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ref-dev/providers/Microsoft.ManagedIdentity/userAssignedIdentities/id-aks-ref-dev"
      principal_id = "22222222-2222-2222-2222-222222222222"
    }
  }

  mock_resource "azurerm_kubernetes_cluster" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ref-dev/providers/Microsoft.ContainerService/managedClusters/aks-ref-dev"
    }
  }
}

variables {
  subscription_id      = "00000000-0000-0000-0000-000000000000"
  authorized_ip_ranges = ["198.51.100.10/32"]
}

run "whole_platform_plans_with_the_defaults" {
  command = plan

  assert {
    condition     = azurerm_resource_group.platform.tags["owner"] != "" && azurerm_resource_group.platform.tags["costcenter"] != ""
    error_message = "The platform must carry the tags that its own policy requires."
  }
}

run "cluster_is_secure_by_default" {
  command = plan

  module {
    source = "./modules/aks"
  }

  variables {
    name                       = "ref-dev"
    location                   = "uksouth"
    resource_group_name        = "rg-ref-dev"
    tags                       = {}
    kubernetes_version         = "1.36"
    sku_tier                   = "Free"
    admin_group_object_ids     = []
    node_subnet_id             = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ref-dev/providers/Microsoft.Network/virtualNetworks/vnet-ref-dev/subnets/snet-aks-nodes"
    node_vm_size               = "Standard_D2s_v5"
    zones                      = ["1", "2", "3"]
    system_nodes               = { min = 1, max = 3 }
    app_nodes                  = { min = 0, max = 3 }
    pod_cidr                   = "10.244.0.0/16"
    service_cidr               = "10.240.0.0/16"
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ref-dev/providers/Microsoft.OperationalInsights/workspaces/log-ref-dev"
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.local_account_disabled
    error_message = "Shared local admin accounts must stay off."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.network_profile[0].network_policy == "cilium"
    error_message = "NetworkPolicy must be enforced, not only accepted."
  }

  assert {
    condition     = azurerm_kubernetes_cluster.this.workload_identity_enabled && azurerm_kubernetes_cluster.this.oidc_issuer_enabled
    error_message = "Workloads must be able to use their own Azure identity."
  }

  assert {
    condition     = azurerm_kubernetes_cluster_node_pool.apps.min_count == 0
    error_message = "The application pool must cost nothing while it is idle."
  }

  assert {
    condition     = azurerm_role_assignment.cluster_network.scope == var.node_subnet_id
    error_message = "The cluster identity must have rights over its subnet only."
  }
}

run "rejects_an_api_open_to_the_internet" {
  command = plan

  module {
    source = "./modules/aks"
  }

  variables {
    name                       = "ref-dev"
    location                   = "uksouth"
    resource_group_name        = "rg-ref-dev"
    tags                       = {}
    kubernetes_version         = "1.36.1"
    sku_tier                   = "Cheap"
    authorized_ip_ranges       = ["0.0.0.0/0"]
    admin_group_object_ids     = []
    node_subnet_id             = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ref-dev/providers/Microsoft.Network/virtualNetworks/vnet-ref-dev/subnets/snet-aks-nodes"
    node_vm_size               = "Standard_D2s_v5"
    zones                      = ["1"]
    system_nodes               = { min = 0, max = 1 }
    app_nodes                  = { min = 3, max = 1 }
    pod_cidr                   = "10.244.0.0/16"
    service_cidr               = "10.240.0.0/16"
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ref-dev/providers/Microsoft.OperationalInsights/workspaces/log-ref-dev"
  }

  expect_failures = [
    var.authorized_ip_ranges,
    var.kubernetes_version,
    var.sku_tier,
    var.system_nodes,
    var.app_nodes,
  ]
}
