resource "google_project_service" "compute" {
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_compute_network" "homelab" {
  name                    = "homelab"
  auto_create_subnetworks = false

  depends_on = [google_project_service.compute]
}

resource "google_compute_subnetwork" "homelab" {
  name          = "homelab"
  network       = google_compute_network.homelab.id
  ip_cidr_range = "10.10.0.0/24"
}

data "cloudflare_ip_ranges" "cloudflare" {}

resource "google_compute_firewall" "public" {
  name    = "homelab-public"
  network = google_compute_network.homelab.id

  allow {
    protocol = "tcp"
    ports    = ["443"]
  }

  source_ranges = data.cloudflare_ip_ranges.cloudflare.ipv4_cidrs
  target_tags   = ["homelab-public"]
}

resource "google_compute_firewall" "ssh" {
  count = length(var.ssh_source_ranges) > 0 ? 1 : 0

  name    = "homelab-ssh"
  network = google_compute_network.homelab.id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = var.ssh_source_ranges
  target_tags   = ["homelab-public"]
}

resource "google_compute_address" "edge" {
  name = "edge"

  lifecycle {
    prevent_destroy = true
  }
}

# Free tier: one e2-micro with a standard persistent disk of up to 30 GB, in us-west1, us-central1 or us-east1 
resource "google_compute_instance" "edge" {
  name         = "edge"
  machine_type = "e2-micro"
  tags         = ["homelab-public"]

  boot_disk {
    initialize_params {
      image = "almalinux-cloud/almalinux-9"
      size  = 30
      type  = "pd-standard"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.homelab.id

    access_config {
      nat_ip = google_compute_address.edge.address
    }
  }

  metadata = {
    enable-oslogin = "FALSE"
    # Only the key below; ignore SSH keys added to the project's metadata.
    block-project-ssh-keys = "TRUE"
    ssh-keys               = "${var.ssh_user}:${var.ssh_public_key}"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [boot_disk[0].initialize_params[0].image]
  }
}
