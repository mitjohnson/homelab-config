resource "cloudflare_dns_record" "vpn" {
  zone_id = var.zone_id
  name    = "vpn.${var.domain}"
  type    = "CNAME"
  content = var.domain
  ttl     = 1
  proxied = true
  comment = "Terraform Managed"
}

resource "cloudflare_dns_record" "git" {
  zone_id = var.zone_id
  name    = "git.${var.domain}"
  type    = "CNAME"
  content = var.domain
  ttl     = 1
  proxied = true
  comment = "Terraform Managed"
}

resource "cloudflare_dns_record" "ntfy" {
  zone_id = var.zone_id
  name    = "ntfy.${var.domain}"
  type    = "CNAME"
  content = var.domain
  ttl     = 1
  proxied = true
  comment = "Terraform Managed"
}

resource "cloudflare_dns_record" "sso" {
  zone_id = var.zone_id
  name    = "sso.${var.domain}"
  type    = "A"
  content = google_compute_address.edge.address
  ttl     = 1
  proxied = true
  comment = "Terraform Managed"
}
