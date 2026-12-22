resource "google_dns_managed_zone" "zone" {
  project     = var.project_id
  name        = var.zone_name == null ? replace(trim(var.dns_name, "."), ".", "-") : var.zone_name
  dns_name    = var.dns_name
  description = var.zone_description
  visibility  = var.zone_visibility

  dynamic "dnssec_config" {
    for_each = var.zone_visibility == "public" ? [1] : []
    content {
      state = var.dnssec_state
    }
  }

  dynamic "private_visibility_config" {
    for_each = var.zone_visibility == "private" ? [1] : []
    content {
      dynamic "networks" {
        for_each = var.private_networks
        content {
          network_url = networks.value
        }
      }
    }
  }

  force_destroy = var.force_destroy
  labels        = var.zone_labels

  lifecycle {
    precondition {
      condition     = var.zone_visibility == "public" || length(var.private_networks) > 0
      error_message = "A private zone needs at least one network in private_networks."
    }
  }
}

data "google_dns_keys" "zone" {
  count        = var.zone_visibility == "public" && var.dnssec_state == "on" ? 1 : 0
  managed_zone = google_dns_managed_zone.zone.id
}

resource "google_dns_record_set" "a_records" {
  for_each     = var.a_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "A"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "aaaa_records" {
  for_each     = var.aaaa_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "AAAA"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "cname_records" {
  for_each     = var.cname_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "CNAME"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "mx_records" {
  for_each     = var.mx_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "MX"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "ns_records" {
  for_each     = var.ns_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "NS"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "txt_records" {
  for_each     = var.txt_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "TXT"
  ttl          = coalesce(each.value.ttl, var.default_ttl, 300)
  rrdatas      = each.value.rrdatas
}
