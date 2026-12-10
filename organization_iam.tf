# Grant organization-level IAM roles to nOps service account
# These roles provide fleet-wide visibility for asset enumeration, recommendations, and resource analysis

resource "google_organization_iam_member" "nops_browser" {
  count  = var.grant_nops_iam_roles && var.nops_service_account_email != "" ? 1 : 0
  org_id = var.organization_id
  role   = "roles/browser"
  member = "serviceAccount:${var.nops_service_account_email}"
}

resource "google_organization_iam_member" "nops_recommender_viewer" {
  count  = var.grant_nops_iam_roles && var.nops_service_account_email != "" ? 1 : 0
  org_id = var.organization_id
  role   = "roles/recommender.viewer"
  member = "serviceAccount:${var.nops_service_account_email}"
}

resource "google_organization_iam_member" "nops_compute_viewer" {
  count  = var.grant_nops_iam_roles && var.nops_service_account_email != "" ? 1 : 0
  org_id = var.organization_id
  role   = "roles/compute.viewer"
  member = "serviceAccount:${var.nops_service_account_email}"
}

# Recommended: lets nOps read Vertex AI Provisioned Throughput utilization
# (monitoring.timeSeries.list). nOps only warns if this role is missing.
resource "google_organization_iam_member" "nops_monitoring_viewer" {
  count  = var.grant_nops_iam_roles && var.nops_service_account_email != "" ? 1 : 0
  org_id = var.organization_id
  role   = "roles/monitoring.viewer"
  member = "serviceAccount:${var.nops_service_account_email}"
}
