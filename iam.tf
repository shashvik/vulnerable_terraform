
resource "google_project_iam_member" "overly_permissive_sa_editor" {
  project = "your-gcp-project-id" # Replace with your actual project ID
  role    = "roles/editor"        # Highly privileged role
  member  = "serviceAccount:my-app-service-account@your-gcp-project-id.iam.gserviceaccount.com"

}


resource "google_service_account_key" "my_vulnerable_sa_key" {
  service_account_id = "projects/your-gcp-project-id/serviceAccounts/my-app-service-account@your-gcp-project-id.iam.gserviceaccount.com" # Replace with your actual service account ID
  public_key_type    = "TYPE_X509_PEM_FILE" 
}


resource "google_service_account" "my_app_service_account" {
  account_id   = "my-app-service-account"
  display_name = "Service account for my vulnerable app"
  project      = "your-gcp-project-id" # Replace with your actual project ID
}


resource "google_project_iam_member" "vulnerable_security_admin_user" {
  project = "your-gcp-project-id" # Replace with your actual project ID
  role    = "roles/iam.securityAdmin" # Very powerful security role
  member  = "user:vulnerable-admin-user@example.com" # Direct user assignment

}

resource "google_project_iam_member" "vulnerable_storage_object_admin_sa" {
  project = "your-gcp-project-id" # Replace with your actual project ID
  role    = "roles/storage.objectAdmin" # Allows full control over GCS objects
  member  = "serviceAccount:storage-writer-sa@your-gcp-project-id.iam.gserviceaccount.com"

}

resource "google_service_account" "storage_writer_sa" {
  account_id   = "storage-writer-sa"
  display_name = "Service account for writing to storage"
  project      = "your-gcp-project-id" # Replace with your actual project ID
}
