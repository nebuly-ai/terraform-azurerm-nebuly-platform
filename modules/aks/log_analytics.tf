locals {
  create_workspace = var.log_analytics_workspace_enabled && var.log_analytics_workspace == null
  create_solution  = var.log_analytics_workspace_enabled && var.log_analytics_solution_enabled

  # The resource group is taken from the ID: /subscriptions/<id>/resourceGroups/<name>/...
  log_analytics_workspace = !var.log_analytics_workspace_enabled ? null : (
    local.create_workspace ? {
      id                  = azurerm_log_analytics_workspace.main[0].id
      name                = azurerm_log_analytics_workspace.main[0].name
      location            = azurerm_log_analytics_workspace.main[0].location
      resource_group_name = azurerm_log_analytics_workspace.main[0].resource_group_name
      } : {
      id                  = var.log_analytics_workspace.id
      name                = var.log_analytics_workspace.name
      location            = var.log_analytics_workspace.location
      resource_group_name = split("/", var.log_analytics_workspace.id)[4]
    }
  )
}

resource "azurerm_log_analytics_workspace" "main" {
  count = local.create_workspace ? 1 : 0

  name                = "${var.resource_prefix}-workspace"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = var.tags
}

data "azurerm_log_analytics_workspace" "main" {
  count = local.create_solution && try(var.log_analytics_workspace.id, null) != null && try(var.log_analytics_workspace.location, null) == null ? 1 : 0

  name                = var.log_analytics_workspace.name
  resource_group_name = local.log_analytics_workspace.resource_group_name
}

resource "azurerm_log_analytics_solution" "main" {
  count = local.create_solution ? 1 : 0

  solution_name         = "ContainerInsights"
  location              = coalesce(local.log_analytics_workspace.location, try(data.azurerm_log_analytics_workspace.main[0].location, null))
  resource_group_name   = local.log_analytics_workspace.resource_group_name
  workspace_name        = local.log_analytics_workspace.name
  workspace_resource_id = local.log_analytics_workspace.id

  plan {
    product   = "OMSGallery/ContainerInsights"
    publisher = "Microsoft"
  }

  tags = var.tags
}
