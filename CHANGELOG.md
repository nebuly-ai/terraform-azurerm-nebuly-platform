# Changelog

## v0.27.0

- Replace the `Azure/aks/azurerm` module, which Microsoft removed from the Terraform registry, with a submodule of this module (`modules/aks`). `terraform init` works again from a clean checkout. All earlier versions of this module are affected.
- The module no longer uses the `azapi` and `null` providers.

### Upgrade notes

- Set the new version and run `terraform init -upgrade`. No import or state command is needed, and input variables and outputs are unchanged.
- The plan must not destroy or replace the AKS cluster or its node pools. It reports that `azapi_update_resource.aks_cluster_post_create` and two `null_resource` objects "will no longer be managed by Terraform": this is expected and changes nothing on Azure.
- Changes to the control plane version made outside of Terraform are no longer ignored. If the plan shows a change of `kubernetes_version`, set `aks_kubernetes_version` to the version running on the cluster before applying.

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
