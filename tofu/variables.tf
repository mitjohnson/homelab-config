variable "cloudflare_api_token" {
  type      = string
  sensitive = true
}

variable "domain" {
  type      = string
  sensitive = true
}

variable "zone_id" {
  type      = string
  sensitive = true
}

variable "gcp_project" {
  type = string
}

variable "gcp_region" {
  type    = string
  default = "us-central1"

  validation {
    condition     = contains(["us-west1", "us-central1", "us-east1"], var.gcp_region)
    error_message = "The e2-micro free tier only covers us-west1, us-central1 and us-east1."
  }
}

variable "gcp_zone" {
  type    = string
  default = "us-central1-a"

  validation {
    condition     = startswith(var.gcp_zone, "${var.gcp_region}-")
    error_message = "gcp_zone must be a zone in gcp_region."
  }
}

variable "ssh_user" {
  type        = string
  description = "User created on cloud VMs for the first Ansible connection."
}

variable "ssh_public_key" {
  type = string
}

variable "ssh_source_ranges" {
  description = "CIDRs allowed to SSH to the edge VM from the internet"
  type        = list(string)
}
