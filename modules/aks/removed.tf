# Leftovers of the upstream AKS module used up to v0.26.6. Forgetting them does not change anything on Azure.
removed {
  from = azapi_update_resource.aks_cluster_post_create

  lifecycle {
    destroy = false
  }
}
removed {
  from = null_resource.kubernetes_cluster_name_keeper

  lifecycle {
    destroy = false
  }
}
removed {
  from = null_resource.kubernetes_version_keeper

  lifecycle {
    destroy = false
  }
}
