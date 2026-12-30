resource "azurerm_kubernetes_cluster" "main" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.resource_prefix
  sku_tier            = var.sku_tier

  kubernetes_version        = var.kubernetes_version.control_plane
  automatic_channel_upgrade = var.automatic_channel_upgrade

  role_based_access_control_enabled = true
  local_account_disabled            = true
  oidc_issuer_enabled               = var.oidc_issuer_enabled
  workload_identity_enabled         = var.workload_identity_enabled

  private_cluster_enabled = var.private_cluster_enabled
  private_dns_zone_id     = var.private_cluster_enabled ? "System" : null

  azure_policy_enabled         = true
  cost_analysis_enabled        = false
  image_cleaner_enabled        = false
  image_cleaner_interval_hours = 48

  tags = var.tags

  default_node_pool {
    name                 = var.sys_pool.name
    vm_size              = var.sys_pool.vm_size
    type                 = "VirtualMachineScaleSets"
    orchestrator_version = var.kubernetes_version.workers
    vnet_subnet_id       = var.vnet_subnet_id
    zones                = var.sys_pool.availability_zones
    max_pods             = var.sys_pool.nodes_max_pods
    os_disk_size_gb      = var.sys_pool.disk_size_gb
    os_disk_type         = var.sys_pool.disk_type

    enable_host_encryption = false
    enable_node_public_ip  = false

    enable_auto_scaling = var.sys_pool.enable_auto_scaling
    node_count          = var.sys_pool.enable_auto_scaling ? null : var.sys_pool.nodes_count
    min_count           = var.sys_pool.enable_auto_scaling ? var.sys_pool.agents_min_count : null
    max_count           = var.sys_pool.enable_auto_scaling ? var.sys_pool.agents_max_count : null

    only_critical_addons_enabled = var.sys_pool.only_critical_addons_enabled
    temporary_name_for_rotation  = "systemback"

    node_labels = merge(var.sys_pool.nodes_labels, {
      "nodepool" : "defaultnodepool"
    })
    tags = merge(var.tags, var.sys_pool.nodes_tags, {
      "Agent" : "defaultnodepoolagent"
    })

    upgrade_settings {
      max_surge                     = "10%"
      node_soak_duration_in_minutes = 0
    }
  }

  identity {
    type = "SystemAssigned"
  }

  azure_active_directory_role_based_access_control {
    managed                = true
    admin_group_object_ids = var.admin_group_object_ids
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = var.network_profile.network_plugin_mode
    network_policy      = "azure"
    load_balancer_sku   = "standard"
    outbound_type       = var.network_profile.outbound_type
    service_cidr        = var.network_profile.service_cidr
    dns_service_ip      = var.network_profile.dns_service_ip
    pod_cidr            = var.network_profile.pod_cidr
  }

  key_vault_secrets_provider {
    secret_rotation_enabled  = false
    secret_rotation_interval = "2m"
  }

  dynamic "api_server_access_profile" {
    for_each = !var.private_cluster_enabled && var.api_server_authorized_ip_ranges != null ? [1] : []

    content {
      authorized_ip_ranges = var.api_server_authorized_ip_ranges
    }
  }

  dynamic "maintenance_window_node_os" {
    for_each = var.maintenance_window_node_os == null ? [] : [var.maintenance_window_node_os]
    iterator = window

    content {
      duration     = window.value.duration
      frequency    = window.value.frequency
      interval     = window.value.interval
      day_of_month = window.value.day_of_month
      day_of_week  = window.value.day_of_week
      start_date   = window.value.start_date
      start_time   = window.value.start_time
      utc_offset   = window.value.utc_offset
      week_index   = window.value.week_index

      dynamic "not_allowed" {
        for_each = window.value.not_allowed == null ? [] : window.value.not_allowed

        content {
          end   = not_allowed.value.end
          start = not_allowed.value.start
        }
      }
    }
  }

  dynamic "oms_agent" {
    for_each = var.log_analytics_workspace_enabled ? [1] : []

    content {
      log_analytics_workspace_id = local.log_analytics_workspace.id
    }
  }

  dynamic "web_app_routing" {
    for_each = var.web_app_routing == null ? [] : [var.web_app_routing]

    content {
      dns_zone_id = web_app_routing.value.dns_zone_id
    }
  }

  lifecycle {
    ignore_changes = [
      http_application_routing_enabled,
      public_network_access_enabled,
    ]

    precondition {
      condition     = !var.workload_identity_enabled || var.oidc_issuer_enabled
      error_message = "Workload Identity requires the OIDC issuer to be enabled."
    }
    precondition {
      condition = var.automatic_channel_upgrade != "patch" || (
        can(regex("^\\d+\\.\\d+$", var.kubernetes_version.control_plane)) &&
        (var.kubernetes_version.workers == null || can(regex("^\\d+\\.\\d+$", var.kubernetes_version.workers)))
      )
      error_message = "With the `patch` upgrade channel, Kubernetes versions must be set only up to the minor version, e.g. \"1.34\"."
    }
    precondition {
      condition = !contains(["stable", "rapid", "node-image"], coalesce(var.automatic_channel_upgrade, "none")) || (
        var.kubernetes_version.control_plane == null && var.kubernetes_version.workers == null
      )
      error_message = "With the `stable`, `rapid` and `node-image` upgrade channels, Kubernetes versions must be null."
    }
  }
}
