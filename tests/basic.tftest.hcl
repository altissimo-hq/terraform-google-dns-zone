mock_provider "google" {
  mock_data "google_dns_keys" {
    defaults = {
      key_signing_keys = [
        {
          ds_record = "12345 8 2 0123456789ABCDEF"
        }
      ]
    }
  }
}

run "minimal_public_zone" {
  command = plan

  variables {
    project_id = "example-dns"
    dns_name   = "example.com."
  }

  assert {
    condition     = google_dns_managed_zone.zone.name == "example-com"
    error_message = "Expected default zone_name to replace dots with dashes."
  }

  assert {
    condition     = google_dns_managed_zone.zone.visibility == "public"
    error_message = "Expected default zone_visibility to be public."
  }

  assert {
    condition     = length(data.google_dns_keys.zone) == 0
    error_message = "Expected no google_dns_keys data source when dnssec_state is off."
  }
}

run "all_record_types_public_zone" {
  command = plan

  variables {
    project_id   = "example-dns"
    dns_name     = "example.com."
    dnssec_state = "on"
    default_ttl  = 300

    a_records        = { "@" = { rrdatas = ["203.0.113.10"] } }
    aaaa_records     = { "@" = { rrdatas = ["2001:db8::10"] } }
    alias_records    = { "@" = { rrdatas = ["target.example.net."] } }
    caa_records      = { "@" = { rrdatas = ["0 issue \"letsencrypt.org\""] } }
    cname_records    = { www = { rrdatas = ["example.com."], ttl = 600 } }
    dnskey_records   = { "@" = { rrdatas = ["257 3 8 AwEAAa..."] } }
    ds_records       = { sub = { rrdatas = ["12345 8 2 0123456789ABCDEF"] } }
    https_records    = { "@" = { rrdatas = ["1 . alpn=\"h2,h3\""] } }
    ipseckey_records = { vpn = { rrdatas = ["10 1 2 203.0.113.1 AQNRU3mG7TVTO2BkR47usntb102uFJtugbo6BSGvgqt4AQ=="] } }
    mx_records       = { "@" = { rrdatas = ["1 smtp.google.com."] } }
    naptr_records    = { "@" = { rrdatas = ["100 10 \"U\" \"E2U+sip\" \"!^.*$!sip:info@example.com!\" ."] } }
    ns_records       = { sub = { rrdatas = ["ns1.sub.example.com."] } }
    ptr_records      = { "10" = { rrdatas = ["host.example.com."] } }
    spf_records      = { "@" = { rrdatas = ["\"v=spf1 -all\""] } }
    srv_records      = { "_sip._tcp" = { rrdatas = ["10 60 5060 sip.example.com."] } }
    sshfp_records    = { host = { rrdatas = ["4 2 0123456789abcdef"] } }
    svcb_records     = { "_dns" = { rrdatas = ["1 dns.example.com. alpn=\"dot\""] } }
    tlsa_records     = { "_443._tcp.www" = { rrdatas = ["3 1 1 0123456789abcdef"] } }
    txt_records      = { "@" = { rrdatas = ["\"v=spf1 include:_spf.google.com ~all\""] } }
  }

  assert {
    condition     = google_dns_record_set.a_records["@"].name == "example.com."
    error_message = "Expected @ to expand to zone apex."
  }

  assert {
    condition     = google_dns_record_set.alias_records["@"].type == "ALIAS"
    error_message = "Expected ALIAS record type."
  }

  assert {
    condition     = google_dns_record_set.caa_records["@"].type == "CAA"
    error_message = "Expected CAA record type."
  }

  assert {
    condition     = google_dns_record_set.cname_records["www"].name == "www.example.com." && google_dns_record_set.cname_records["www"].ttl == 600
    error_message = "Expected relative name expansion and custom TTL override."
  }

  assert {
    condition     = google_dns_record_set.dnskey_records["@"].type == "DNSKEY"
    error_message = "Expected DNSKEY record type."
  }

  assert {
    condition     = google_dns_record_set.ds_records["sub"].name == "sub.example.com." && google_dns_record_set.ds_records["sub"].type == "DS"
    error_message = "Expected DS record for delegated subdomain."
  }

  assert {
    condition     = google_dns_record_set.https_records["@"].type == "HTTPS"
    error_message = "Expected HTTPS record type."
  }

  assert {
    condition     = google_dns_record_set.ipseckey_records["vpn"].type == "IPSECKEY"
    error_message = "Expected IPSECKEY record type."
  }

  assert {
    condition     = google_dns_record_set.naptr_records["@"].type == "NAPTR"
    error_message = "Expected NAPTR record type."
  }

  assert {
    condition     = google_dns_record_set.ptr_records["10"].name == "10.example.com." && google_dns_record_set.ptr_records["10"].type == "PTR"
    error_message = "Expected PTR record type."
  }

  assert {
    condition     = google_dns_record_set.spf_records["@"].type == "SPF"
    error_message = "Expected SPF record type."
  }

  assert {
    condition     = google_dns_record_set.srv_records["_sip._tcp"].name == "_sip._tcp.example.com." && google_dns_record_set.srv_records["_sip._tcp"].type == "SRV"
    error_message = "Expected SRV record type."
  }

  assert {
    condition     = google_dns_record_set.sshfp_records["host"].type == "SSHFP"
    error_message = "Expected SSHFP record type."
  }

  assert {
    condition     = google_dns_record_set.svcb_records["_dns"].type == "SVCB"
    error_message = "Expected SVCB record type."
  }

  assert {
    condition     = google_dns_record_set.tlsa_records["_443._tcp.www"].type == "TLSA"
    error_message = "Expected TLSA record type."
  }

  assert {
    condition     = google_dns_record_set.txt_records["@"].ttl == 300
    error_message = "Expected omitted ttl to fall back to default_ttl."
  }

  assert {
    condition     = length(data.google_dns_keys.zone) == 1
    error_message = "Expected google_dns_keys data source when public zone has dnssec_state = on."
  }
}

run "private_reverse_zone_with_ptr" {
  command = plan

  variables {
    project_id       = "example-dns"
    dns_name         = "0.10.in-addr.arpa."
    zone_visibility  = "private"
    private_networks = ["projects/example-dns/global/networks/default"]
    ptr_records = {
      "5.0" = { rrdatas = ["db.internal.example.com."] }
    }
  }

  assert {
    condition     = google_dns_managed_zone.zone.visibility == "private"
    error_message = "Expected private zone visibility."
  }

  assert {
    condition     = google_dns_record_set.ptr_records["5.0"].name == "5.0.0.10.in-addr.arpa."
    error_message = "Expected PTR record name under reverse zone."
  }
}

run "rejects_alias_in_private_zone" {
  command = plan

  variables {
    project_id       = "example-dns"
    dns_name         = "internal.example.com."
    zone_visibility  = "private"
    private_networks = ["projects/example-dns/global/networks/default"]
    alias_records = {
      "@" = { rrdatas = ["target.internal.example.com."] }
    }
  }

  expect_failures = [
    google_dns_record_set.alias_records,
  ]
}

run "rejects_dns_name_without_trailing_dot" {
  command = plan

  variables {
    project_id = "example-dns"
    dns_name   = "example.com"
  }

  expect_failures = [
    var.dns_name,
  ]
}

run "rejects_private_zone_without_networks" {
  command = plan

  variables {
    project_id      = "example-dns"
    dns_name        = "internal.example.com."
    zone_visibility = "private"
  }

  expect_failures = [
    google_dns_managed_zone.zone,
  ]
}
