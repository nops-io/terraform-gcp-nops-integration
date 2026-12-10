terraform {
  required_version = ">= 1.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.0"
    }
  }
}

provider "google" {
  # Option 1: Use Application Default Credentials (recommended)
  # Run: gcloud auth application-default login

  # Option 2: Use service account key file
  # credentials = file("path/to/service-account-key.json")

  # Option 3: Use environment variable
  # export GOOGLE_APPLICATION_CREDENTIALS="path/to/service-account-key.json"
}

# Simple module invocation - enables all required APIs and grants all IAM roles
# Required APIs are automatically enabled in the billing export project:
# - Cloud Billing API
# - Recommender API
#
# All IAM roles are automatically granted (defaults to true):
# - Organization-level IAM roles (requires nops_service_account_email)
#   (roles/browser, roles/recommender.viewer, roles/compute.viewer, and the
#   recommended roles/monitoring.viewer for Vertex AI Provisioned Throughput utilization)
# - Billing account-level IAM roles (one per entry in billing_accounts)
# - Project-level IAM roles (per distinct billing_export_project_id)
# - BigQuery dataset-level IAM roles (per dataset in billing_accounts)
module "nops_gcp_integration" {
  source = "../.." # Adjust path based on your setup

  # Required: Organization ID (shared across all billing accounts)
  organization_id = "123456789012" # Replace with your GCP Organization ID

  # Required: One or more billing account configs (add more entries for multiple billing accounts)
  billing_accounts = [
    {
      billing_account_id                          = "XXXXXX-XXXXXX-XXXXXX"                         # Replace with your Billing Account ID
      billing_export_project_id                   = "your-billing-export-project"                  # Replace with your Billing Export Project ID
      bigquery_detailed_usage_cost_dataset_id     = "your-project:detailed_usage_cost_dataset"     # or "dataset_id" if in billing export project
      bigquery_pricing_dataset_id                 = "your-project:pricing_dataset"                 # Replace with your Pricing Export dataset ID
      bigquery_committed_use_discounts_dataset_id = "your-project:committed_use_discounts_dataset" # Replace with your Committed Use Discounts dataset ID
      # To grant access to a single table or view instead of the whole dataset, append the table ID:
      # bigquery_detailed_usage_cost_dataset_id   = "your-project:detailed_usage_cost_dataset.your_table_or_view"
    },
    # Add another billing account if needed:
    # {
    #   billing_account_id                          = "YYYYYY-YYYYYY-YYYYYY"
    #   billing_export_project_id                   = "your-other-billing-project"
    #   bigquery_detailed_usage_cost_dataset_id     = "your-other-project:detailed_usage_cost"
    #   bigquery_pricing_dataset_id                 = "your-other-project:pricing"
    #   bigquery_committed_use_discounts_dataset_id = "your-other-project:cuds"
    # },
  ]

  # Required: nOps service account information for IAM roles
  nops_service_account_email = "your-nops-sa@project.iam.gserviceaccount.com"

  # Optional: All IAM roles are granted by default (set to false to disable)
  # grant_nops_iam_roles = true         # Organization-level roles (default: true)
  # grant_nops_billing_iam_roles = true # Billing account roles (default: true)
  # grant_nops_project_iam_roles = true # Project-level roles (default: true)
  # grant_nops_bigquery_dataset_iam_roles = true # BigQuery dataset roles (default: true)

  # Optional: Enable domain restricted sharing org policy for nOps organization (default: false)
  # enable_domain_restricted_sharing = true # Required for customers with domain restricted sharing enabled
  # nops_customer_id = "xxxxxxxxx" # Required when enable_domain_restricted_sharing is true. Find in nOps → Organization Settings → GCP Integration

  # Optional: Disable APIs when module is destroyed (default: false)
  # disable_apis_on_destroy = false
}

# Outputs
output "api_enablement_summary" {
  description = "Summary of enabled APIs in the billing export project"
  value       = module.nops_gcp_integration.enabled_apis_summary
}

output "billing_account_ids" {
  description = "List of billing account IDs used for billing account-level IAM roles"
  value       = module.nops_gcp_integration.billing_account_ids
}

output "billing_export_project_ids" {
  description = "Set of project IDs where APIs are enabled"
  value       = module.nops_gcp_integration.billing_export_project_ids
}

output "nops_iam_roles_granted" {
  description = "List of organization-level IAM roles granted"
  value       = module.nops_gcp_integration.nops_iam_roles_granted
}

output "nops_billing_iam_roles_granted" {
  description = "List of billing account-level IAM roles granted"
  value       = module.nops_gcp_integration.nops_billing_iam_roles_granted
}

output "nops_project_iam_roles_granted" {
  description = "List of project-level IAM roles granted on billing exports project"
  value       = module.nops_gcp_integration.nops_project_iam_roles_granted
}

output "nops_bigquery_dataset_iam_roles_granted" {
  description = "List of BigQuery dataset-level IAM roles granted on billing export datasets"
  value       = module.nops_gcp_integration.nops_bigquery_dataset_iam_roles_granted
}

output "nops_bigquery_table_iam_roles_granted" {
  description = "List of BigQuery table/view-level IAM roles granted on billing export tables or views"
  value       = module.nops_gcp_integration.nops_bigquery_table_iam_roles_granted
}

