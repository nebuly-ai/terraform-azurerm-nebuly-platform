# Changelog

## v0.26.7

- Add `aks_private_dns_zone_id` (default `System`) and `aks_private_cluster_public_fqdn_enabled` (default `false`) variables for private clusters. The DNS zone was always `System` and the public FQDN was always disabled; the defaults keep that behavior.
- Document how to switch a cluster with API Server VNet Integration to private mode without recreating it.

## v0.26.6

- Add `azure_openai_network_acls` variable (default `null`) to configure the network ACLs of the Azure OpenAI account independently of `enable_service_endpoints`. When unset, the behavior is unchanged.

## v0.26.5

- Add `aks_workload_identity_enabled` variable (default `false`) to enable Workload Identity on the AKS cluster. Previously `aks_oidc_issuer_enabled` only enabled the OIDC issuer, despite its description.
- Expose `oidc_issuer_url` in the `azurerm_kubernetes_cluster` output.

## v0.25.0

- Add optional hybrid PostgreSQL authentication (`postgres_entra_access`) for Entra-based human access with SQL grant statements exposed for manual execution.

## v0.21.0

- Add variables: `aks_net_profile_pod_cidr`, `net_profile_outbound_type`

## v0.20.0

- Configurable Private DNS Zones linking
- Add aks_automatic_channel_upgrade variable

## v0.19.0

- Support additional databases

## v0.18.0

- Support Google SSO
- ClickHouse storage container

## v0.17.1

- Fix private DNS zone for web-app routing
- Fix ingress class name in helm_values when web app routing is enabled

## v0.17.0

- Support private AKS cluster

## v0.16.1

- Fix resource count

## v0.16.0

- Enable optional web app routing add-on

## v0.15.0

- Optional Key Vault secrets
- Optional Storage Containers

## v0.14.0

- Private Endpoint fixes (use private endpoints subnet instead of AKS)

## v0.13.0

- Support Azure OpenAI Private Endpoints

## v0.12.0

- Support private DNS zones links

## v0.11.0

- Make AzureAD application creation optional

## v0.10.0

- Support overlay network plugin for AKS
- Update default Kubernetes version to 1.31.5

## v0.9.0

- Remove T4 AKS node pool
- Make Azure AD groups creation optional

## v0.8.0

- Add backups storage
- Update default Kubernetes version to 1.31.3

## v0.7.0

- Allow resource suffix for custom resource names

## v0.6.0

- Support network in different resource groups

## v0.5.0

- Rename `aks_cluster_admin_object_ids` to `aks_cluster_admin_group_object_ids`
- Add variable `aks_cluster_admin_users`
