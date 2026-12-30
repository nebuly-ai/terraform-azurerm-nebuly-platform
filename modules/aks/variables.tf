variable "name" {
  description = "The name of the AKS cluster."
  type        = string
}
variable "location" {
  description = "The Azure region of the cluster."
  type        = string
}
variable "resource_group_name" {
  description = "The name of the resource group in which the cluster is created."
  type        = string
}
variable "resource_prefix" {
  description = "Used as DNS prefix of the cluster and to name the Log Analytics workspace. Changing this recreates the cluster."
  type        = string
}
variable "tags" {
  description = "Tags applied to all the resources."
  type        = map(string)
  default     = {}
}

# ------ Cluster ------ #
variable "kubernetes_version" {
  description = "The Kubernetes version of the control plane and of the system node pool (`workers`)."
  type = object({
    control_plane = string
    workers       = string
  })
}
variable "automatic_channel_upgrade" {
  description = "The automatic upgrade channel: patch, stable, rapid or node-image. Null disables automatic upgrades."
  type        = string
  default     = null
}
variable "sku_tier" {
  description = "The AKS tier: Free, Standard or Premium."
  type        = string
}
variable "admin_group_object_ids" {
  description = "Object IDs of the Entra ID groups with the Cluster Admin role."
  type        = set(string)
}
variable "oidc_issuer_enabled" {
  description = "Enable the OIDC issuer URL. Required by `workload_identity_enabled`."
  type        = bool
}
variable "workload_identity_enabled" {
  description = "Enable Workload Identity."
  type        = bool
}
variable "maintenance_window_node_os" {
  description = "The maintenance window for node OS upgrades."
  type = object({
    day_of_month = optional(number)
    day_of_week  = optional(string)
    duration     = number
    frequency    = string
    interval     = number
    start_date   = optional(string)
    start_time   = optional(string)
    utc_offset   = optional(string)
    week_index   = optional(string)
    not_allowed = optional(set(object({
      end   = string
      start = string
    })))
  })
  default = null
}
variable "web_app_routing" {
  description = "Enable the web app routing add-on, using the provided DNS zone."
  type = object({
    dns_zone_id = string
  })
  default = null
}

# ------ Networking ------ #
variable "vnet_subnet_id" {
  description = "The ID of the subnet of the system node pool."
  type        = string
}
variable "private_cluster_enabled" {
  description = "If true, the API server is reachable only from the cluster virtual network."
  type        = bool
}
variable "api_server_authorized_ip_ranges" {
  description = "The IP ranges allowed to reach the API server. Ignored for private clusters."
  type        = set(string)
  default     = null
}
variable "network_profile" {
  description = "The network configuration of the cluster."
  type = object({
    service_cidr        = string
    dns_service_ip      = string
    pod_cidr            = optional(string)
    outbound_type       = string
    network_plugin_mode = optional(string)
  })
}

# ------ System node pool ------ #
variable "sys_pool" {
  description = "The configuration of the system node pool."
  type = object({
    name                         = string
    vm_size                      = string
    nodes_max_pods               = number
    availability_zones           = list(string)
    disk_size_gb                 = number
    disk_type                    = string
    nodes_labels                 = optional(map(string), {})
    nodes_tags                   = optional(map(string), {})
    only_critical_addons_enabled = optional(bool, false)
    enable_auto_scaling          = optional(bool, false)
    nodes_count                  = optional(number)
    agents_min_count             = optional(number)
    agents_max_count             = optional(number)
  })
}

# ------ Log Analytics ------ #
variable "log_analytics_workspace_enabled" {
  description = "Send the cluster logs to a Log Analytics workspace."
  type        = bool
}
variable "log_analytics_workspace" {
  description = "Existing Log Analytics workspace to use. If null, a new one is created."
  type = object({
    id                  = string
    name                = string
    location            = optional(string)
    resource_group_name = optional(string)
  })
  default = null
}
variable "log_analytics_solution_enabled" {
  description = "Create the ContainerInsights solution on the workspace. Disable it if the workspace already has one."
  type        = bool
  default     = true
}
