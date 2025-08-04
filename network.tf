resource "google_compute_firewall" "allow_all_ingress" {
  name    = "allow-all-ingress-vulnerable"
  network = "default" # Or your custom VPC network name

  allow {
    protocol = "tcp"
    ports    = ["0-65535"] # Allows all TCP ports
  }
  allow {
    protocol = "udp"
    ports    = ["0-65535"] # Allows all UDP ports
  }
  allow {
    protocol = "icmp" # Allows ICMP
  }

  source_ranges = ["0.0.0.0/0"] # Allows traffic from any IP address
  target_tags   = ["web-server"] # Applies to instances with this tag
}

resource "google_compute_instance" "vulnerable_public_vm" {
  name         = "vulnerable-public-vm"
  machine_type = "e2-medium"
  zone         = "us-central1-a" # Choose an appropriate zone
  project      = "your-gcp-project-id" # Replace with your actual project ID

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = "default" # Or your custom VPC network name
    access_config {
      # This block creates an external IP, making the VM internet-accessible.
      # Leaving this block out would make it an internal-only VM.
    }
  }

  tags = ["web-server"] # Matches the firewall rule above
}

resource "google_cloud_run_service" "vulnerable_public_cloud_run" {
  name     = "vulnerable-public-cloud-run"
  location = "us-central1" # Choose an appropriate region
  project  = "your-gcp-project-id" # Replace with your actual project ID

  template {
    spec {
      containers {
        image = "us-docker.pkg.dev/cloudrun/container/hello" # Example public image
      }
    }
  }

  traffic {
    percent = 100
    latest_revision = true
  }
}

resource "google_cloud_run_service_iam_member" "cloud_run_all_users" {
  service  = google_cloud_run_service.vulnerable_public_cloud_run.name
  location = google_cloud_run_service.vulnerable_public_cloud_run.location
  project  = google_cloud_run_service.vulnerable_public_cloud_run.project
  role     = "roles/run.invoker"
  member   = "allUsers" # Grants public access
}


resource "google_compute_firewall" "allow_ssh_from_anywhere" {
  name    = "allow-ssh-from-anywhere-vulnerable"
  network = "default" # Or your custom VPC network name

  allow {
    protocol = "tcp"
    ports    = ["22", "3389"] # SSH and RDP
  }

  source_ranges = ["0.0.0.0/0"] # Allows access from anywhere
  target_tags   = ["ssh-enabled-vms"]

}


resource "google_compute_network" "my_vulnerable_network" {
  name                    = "my-vulnerable-network"
  auto_create_subnetworks = true # Simpler but less control
  project                 = "your-gcp-project-id"
}
