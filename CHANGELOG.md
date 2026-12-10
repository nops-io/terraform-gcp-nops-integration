# Changelog

All notable changes to this project will be documented in this file.

## [3.5.0] - 2026-12-10

### Added

- **Organization-level IAM role `roles/monitoring.viewer`** (`organization_iam.tf`, recommended) - Lets nOps read Vertex AI Provisioned Throughput utilization (`monitoring.timeSeries.list`), which billing data alone cannot show. Granted with the other organization-level roles when `grant_nops_iam_roles` is true. nOps only warns if this role is missing; it never fails the integration check.
- **`nops_iam_roles_granted` output** - Now includes `roles/monitoring.viewer`

## [3.4.0] - 2026-07-13

### Added

- **Table/view-level BigQuery IAM grants** - Dataset ID fields in `billing_accounts` now accept an optional table suffix (`dataset_id.table_id` or `project_id:dataset_id.table_id`). When a table suffix is present, `roles/bigquery.dataViewer` is granted only on that specific table or view (via `google_bigquery_table_iam_member`) instead of the whole dataset. Dataset-level grants (`dataset_id` or `project_id:dataset_id`) continue to work unchanged and are inherited by all tables and views in the dataset.
- **`nops_bigquery_table_iam_roles_granted` output** - Lists table/view-level IAM roles granted
- **Validation for dataset ID fields** - Dataset ID fields must match one of the four supported formats

## [3.3.0] - 2026-05-23

### Removed

- **Cloud Asset API** (`cloudasset.googleapis.com`) - No longer enabled in billing export projects
- **BigQuery Reservation API** (`bigqueryreservation.googleapis.com`) - No longer enabled in billing export projects
- **`enable_bigquery_reservation_api` variable** - Remove this from your configuration if previously set
- **Organization-level IAM role** (`organization_iam.tf`) - `roles/cloudsql.viewer` is no longer granted to the nOps service account

### Changed

- **`enabled_apis_summary` output** - Removed `cloud_asset_api_enabled` and `bigquery_reservation_api_enabled`; added `cloud_commerce_partner_procurement_api_enabled`
- **`nops_iam_roles_granted` output** - Aligned with organization-level roles actually granted: `roles/browser`, `roles/recommender.viewer`, `roles/compute.viewer`
- **README and examples** - Updated to reflect removed APIs, variables, and IAM roles

## [3.2.0] - 2026-03-03

### Removed

- **Organization-level IAM roles** (`organization_iam.tf`) - The following organization-level roles are no longer granted to the nOps service account:
  - `roles/cloudasset.viewer` - Cloud Asset enumeration
  - `roles/logging.viewer` - Logs for resource analysis
  - `roles/container.viewer` - GKE cluster data
  - `roles/run.viewer` - Cloud Run services and configurations
  - Organization-level roles still granted: `roles/browser`, `roles/recommender.viewer`, `roles/compute.viewer`, `roles/cloudsql.viewer`

## [3.1.0] - 2026-03-02

### Added

- **Cloud Commerce Partner Procurement API** (`cloudcommerceprocurement.googleapis.com`) - Now enabled in each distinct billing export project alongside existing required APIs (Cloud Asset, Cloud Billing, Recommender). Supports partner procurement and commerce use cases across all billing accounts.

## [3.0.0] - 2026-02-26

### ⚠️ BREAKING CHANGES

- **Replaced single-account variables with `billing_accounts` list** - The module now supports multiple billing accounts in a single invocation.
  - **Removed:** `billing_account_id`, `billing_export_project_id`, `bigquery_detailed_usage_cost_dataset_id`, `bigquery_pricing_dataset_id`, `bigquery_committed_use_discounts_dataset_id`
  - **Added:** `billing_accounts` - a list of objects, each with: `billing_account_id`, `billing_export_project_id`, `bigquery_detailed_usage_cost_dataset_id`, `bigquery_pricing_dataset_id`, `bigquery_committed_use_discounts_dataset_id` (dataset fields optional, default `""`)
  - Migrate by wrapping your existing values in a single-element list. Each `billing_account_id` must be unique within the list.

### Added

- Support for multiple billing accounts in one module call
  - Billing account IAM is applied per billing account
  - APIs and project IAM are enabled per distinct billing export project (shared projects are only configured once)
  - BigQuery dataset IAM is applied per distinct dataset (same dataset referenced by multiple billing accounts or export types is granted once)
- Variable validations for `billing_accounts`: non-empty list and unique `billing_account_id` per entry
- Outputs `billing_account_ids` (list) and `billing_export_project_ids` (set); role outputs updated to reflect multiple accounts/projects/datasets

### Changed

- `organization_id`, `enable_domain_restricted_sharing`, and `nops_customer_id` remain top-level and apply to all billing accounts
- Examples and README updated to use the new `billing_accounts` structure

## [2.1.0] - 2026-01-13

### Added
- Added `enable_domain_restricted_sharing` variable to configure domain restricted sharing org policy for nOps organization
  - When enabled, creates an organization policy (`iam.allowedPolicyMemberDomains`) that allows the nOps customer ID
  - Required for customers who have domain restricted sharing enabled in their GCP organization
  - Default: `false` (optional feature)
- Added `nops_customer_id` variable to specify the nOps Google Workspace Customer ID
  - Required when `enable_domain_restricted_sharing` is true
  - Can be found in nOps → Organization Settings → GCP Integration
  - Default: `""` (empty string)
- Added `org_policy.tf` file with domain restricted sharing org policy resource
  - Includes validation to ensure `nops_customer_id` is provided when domain restricted sharing is enabled

## [2.0.2] - 2026-01-12

### Fixed
- Fixed critical bug where `billing_account_id` (billing account ID format: `XXXXXX-XXXXXX-XXXXXX`) was incorrectly used as a project ID in API enablement and project-level IAM resources
- Fixed BigQuery dataset IAM resources missing required `project` field
- Added proper project ID extraction logic for BigQuery dataset IDs in format `project_id:dataset_id`

### Added
- Added `billing_export_project_id` variable - Required variable for the GCP Project ID where billing exports are configured
  - Used for API enablement (Cloud Asset API, Cloud Billing API, Recommender API, BigQuery Reservation API)
  - Used for project-level IAM roles
  - Separate from `billing_account_id` which is only used for billing account-level IAM roles
- Added locals in `main.tf` to properly parse BigQuery dataset IDs and extract project IDs
  - Supports both `project_id:dataset_id` format and `dataset_id` format (defaults to `billing_export_project_id`)

### Changed
- Updated `billing_account_id` variable description to clarify it's only used for billing account-level IAM roles
- Updated all API enablement resources to use `billing_export_project_id` instead of `billing_account_id`
- Updated project-level IAM resources to use `billing_export_project_id` instead of `billing_account_id`
- Updated BigQuery dataset IAM resources to include required `project` field with proper project ID extraction
- Updated examples to include the new `billing_export_project_id` variable

## [2.0.1] - 2026-01-09

### Changed
- updated .gitignore to exclude .DS_Store

### Removed
- removed commited .DS_Store

## [2.0.0] - 2026-01-08

### ⚠️ BREAKING CHANGES

**IMPORTANT**: This version contains breaking changes. Please review the following changes before upgrading:

- **Removed all `enable_*_api` variables** - Required APIs are now always enabled. Remove any `enable_cloud_asset_api`, `enable_cloud_billing_api`, `enable_recommender_api` variables from your configuration.
- **BigQuery Reservation API is now optional** - The BigQuery Reservation API is now disabled by default. Add `enable_bigquery_reservation_api = true` if you use flat-rate or reservation-based BigQuery pricing.
- **Removed GKE API enablement** - Kubernetes Engine API enablement has been removed. Remove `target_gke_project_ids`, `enable_gke_apis_for_all_projects`, and `auto_detect_gke_projects` variables.
- **APIs now only enabled in billing export project** - All APIs (Cloud Asset, Cloud Billing, Recommender, and optional BigQuery Reservation) are now enabled only in the billing export project, not across all projects or in a central ingestion project.
- **Removed `central_ingestion_project_id` variable** - This variable is no longer needed. APIs are enabled using the `billing_account_id` instead.
- **Removed `billing_export_project_id` variable** - This variable has been removed. Use `billing_account_id` for both billing account-level IAM roles and API enablement.
- **Made `billing_account_id` required** - This variable is now required (previously optional) as it's used for billing account-level IAM roles, API enablement, and project-level IAM roles.
- **Removed `google_projects` data source** - The module no longer queries all projects in the organization since APIs are only enabled in the billing export project.
- **Removed `total_projects` output** - This output is no longer available since the module no longer enumerates all projects.

### Added
- Added organization-level IAM role granting for nOps service account
  - Grants 8 organization-level roles: cloudasset.viewer, browser, recommender.viewer, logging.viewer, compute.viewer, container.viewer, cloudsql.viewer, run.viewer
  - Configurable via `grant_nops_iam_roles` variable (default: true)
- Added billing account-level IAM role granting for nOps service account
  - Grants billing.viewer role at billing account level
  - Configurable via `grant_nops_billing_iam_roles` variable (default: true)
  - Requires `billing_account_id` variable
- Added project-level IAM role granting for nOps service account
  - Grants serviceusage.serviceUsageConsumer role on billing exports project
  - Configurable via `grant_nops_project_iam_roles` variable (default: true)
  - Uses `billing_account_id` variable
- Added BigQuery dataset-level IAM role granting for nOps service account
  - Grants bigquery.dataViewer role on three billing export datasets: Detailed Usage Cost, Pricing, and Committed Use Discounts
  - Configurable via `grant_nops_bigquery_dataset_iam_roles` variable (default: true)
  - Requires `bigquery_detailed_usage_cost_dataset_id`, `bigquery_pricing_dataset_id`, and `bigquery_committed_use_discounts_dataset_id` variables

### Changed
- Required APIs are now always enabled (see Breaking Changes above)
  - Cloud Asset API, Cloud Billing API, and Recommender API are always enabled
- BigQuery Reservation API is now optional and disabled by default
  - Only enable if using flat-rate or reservation-based BigQuery pricing (for capacity commitments)
  - Most customers use on-demand pricing and can skip this
  - Controlled via `enable_bigquery_reservation_api` variable (default: false)
- APIs are now enabled only in the billing export project (not across all projects)
  - Cloud Asset API: Enabled in billing export project (previously: Central Ingestion Project)
  - Cloud Billing API: Enabled in billing export project (previously: Central Ingestion Project)
  - Recommender API: Enabled in billing export project (previously: All projects)
  - BigQuery Reservation API: Enabled in billing export project (previously: All projects)
- Simplified module structure - removed `google_projects` data source and related locals
- Separated code into organized files:
  - `apis.tf` - All GCP API enablement resources
  - `organization_iam.tf` - Organization-level IAM role resources
  - `billing_account_iam.tf` - Billing account-level IAM role resources
  - `project_iam.tf` - Project-level IAM role resources
  - `main.tf` - Shared Terraform configuration
- Simplified module invocation - single module call enables everything by default
- Updated examples to show simplest possible usage (4 required variables)
- Updated all documentation to reflect billing export project as the single location for API enablement
- Updated examples to use `billing_account_id` instead of `central_ingestion_project_id` and `billing_export_project_id`
- Updated README to emphasize simplicity and ease of use

### Removed
- Removed `enable_cloud_asset_api`, `enable_cloud_billing_api`, `enable_recommender_api`, `enable_cloud_run_admin_api`, `enable_cloud_sql_admin_api` variables
- Note: `enable_bigquery_reservation_api` variable was added (default: false) to make BigQuery Reservation API optional
- Removed `target_gke_project_ids`, `enable_gke_apis_for_all_projects`, `auto_detect_gke_projects` variables
- Removed GKE API enablement resources and outputs
- Removed Cloud SQL Admin API (`sqladmin.googleapis.com`) enablement - no longer needed for nOps integration
- Removed Cloud Run Admin API (`run.googleapis.com`) enablement - no longer needed for nOps integration
- Removed `central_ingestion_project_id` variable - APIs are now enabled using `billing_account_id`
- Removed `billing_export_project_id` variable - Now using `billing_account_id` for all billing-related operations
- Removed `google_projects` data source - no longer needed since APIs are only enabled in the billing export project
- Removed `total_projects` output - no longer available since the module no longer enumerates all projects

## [1.1.0] - 2025-12-19

### Added
- Added support for Cloud Run Admin API (`run.googleapis.com`)
  - Enabled in all projects by default
  - Configurable via `enable_cloud_run_admin_api` variable
- Added support for Cloud SQL Admin API (`sqladmin.googleapis.com`)
  - Enabled in all projects by default
  - Configurable via `enable_cloud_sql_admin_api` variable
- Updated outputs to include Cloud Run Admin API and Cloud SQL Admin API in the `enabled_apis_summary`

### Changed
- Updated example documentation to reflect new APIs

## [1.0.0] - Initial Release

### Added
- Cloud Asset API support (Central Ingestion Project)
- Cloud Billing API support (Central Ingestion Project)
- Recommender API support (all projects)
- Kubernetes Engine API support (configurable scope)
- BigQuery Reservation API support (all projects)
- Configurable API enablement via variables
- Support for enabling/disabling APIs on destroy
- Comprehensive documentation and examples

