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

resource "google_dns_record_set" "alias_records" {
  for_each     = var.alias_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "ALIAS"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas

  lifecycle {
    precondition {
      condition     = var.zone_visibility == "public"
      error_message = "ALIAS records are supported in public Cloud DNS zones only."
    }
  }
}

resource "google_dns_record_set" "caa_records" {
  for_each     = var.caa_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "CAA"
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

resource "google_dns_record_set" "dnskey_records" {
  for_each     = var.dnskey_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "DNSKEY"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "ds_records" {
  for_each     = var.ds_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "DS"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "https_records" {
  for_each     = var.https_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "HTTPS"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "ipseckey_records" {
  for_each     = var.ipseckey_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "IPSECKEY"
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

resource "google_dns_record_set" "naptr_records" {
  for_each     = var.naptr_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "NAPTR"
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

resource "google_dns_record_set" "ptr_records" {
  for_each     = var.ptr_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "PTR"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "spf_records" {
  for_each     = var.spf_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "SPF"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "srv_records" {
  for_each     = var.srv_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "SRV"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "sshfp_records" {
  for_each     = var.sshfp_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "SSHFP"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "svcb_records" {
  for_each     = var.svcb_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "SVCB"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "tlsa_records" {
  for_each     = var.tlsa_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "TLSA"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}

resource "google_dns_record_set" "txt_records" {
  for_each     = var.txt_records
  name         = each.key == "@" ? var.dns_name : "${each.key}.${var.dns_name}"
  managed_zone = google_dns_managed_zone.zone.name
  project      = google_dns_managed_zone.zone.project
  type         = "TXT"
  ttl          = coalesce(each.value.ttl, var.default_ttl)
  rrdatas      = each.value.rrdatas
}
