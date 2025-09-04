# Configure the Google Cloud provider
provider "google" {
  project = var.project_id
  region  = var.region
}

# GKE Cluster Resource
resource "google_container_cluster" "feedback_cluster" {
  name     = var.cluster_name
  location = var.region

  # Allow Terraform to delete/recreate cluster if needed
  deletion_protection = false

  # Workload Identity
  workload_identity_config {}

  # Release channel for automatic updates
  release_channel {
    channel = "REGULAR"
  }

  # Enable VPC-native networking (required for private nodes)
  ip_allocation_policy {}

  # Make nodes private (no external IPs → avoids quota issue)
  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
  }

  # Default node pool
  node_pool {
    name               = "default-node-pool"
    initial_node_count = 2
    node_config {
      machine_type = "e2-medium"
      disk_size_gb = 20
      oauth_scopes = [
        "https://www.googleapis.com/auth/cloud-platform"
      ]
    }
    autoscaling {
      min_node_count = 2
      max_node_count = 5
    }
  }
}

# Reference the existing service account instead of creating a new one
data "google_service_account" "cloudbuild_gke_deployer_sa" {
  account_id = "cloudbuild-gke-deployer"
  project    = var.project_id
}

# Grant necessary IAM roles to the existing Cloud Build Service Account
resource "google_project_iam_member" "cloudbuild_gke_developer_binding" {
  project = var.project_id
  role    = "roles/container.developer"
  member  = "serviceAccount:${data.google_service_account.cloudbuild_gke_deployer_sa.email}"
}

resource "google_project_iam_member" "cloudbuild_gcr_admin_binding" {
  project = var.project_id
  role    = "roles/storage.admin"
  member  = "serviceAccount:${data.google_service_account.cloudbuild_gke_deployer_sa.email}"
}

resource "google_project_iam_member" "cloudbuild_gke_sa_user_binding" {
  project = var.project_id
  role    = "roles/iam.serviceAccountUser"
  member  = "serviceAccount:${data.google_service_account.cloudbuild_gke_deployer_sa.email}"
}
