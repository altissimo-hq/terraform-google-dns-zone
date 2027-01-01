# Altissimo - Google Cloud DNS Zone (Terraform Module)

[![Validate](https://github.com/altissimo-hq/terraform-google-dns-zone/actions/workflows/validate.yaml/badge.svg)](https://github.com/altissimo-hq/terraform-google-dns-zone/actions/workflows/validate.yaml)
[![Terraform Registry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Fdns-zone%2Fgoogle&query=%24.version&label=Terraform%20Registry&prefix=v&logo=terraform&logoColor=white&color=7B42BC)](https://registry.terraform.io/modules/altissimo-hq/dns-zone/google/latest)
[![Downloads](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Fdns-zone%2Fgoogle&query=%24.downloads&label=downloads&color=blue)](https://registry.terraform.io/modules/altissimo-hq/dns-zone/google/latest)
[![Terraform >=1.3](https://img.shields.io/badge/Terraform-%3E%3D1.3-844FBA?logo=terraform&logoColor=white)](https://github.com/altissimo-hq/terraform-google-dns-zone/blob/main/versions.tf)
[![Google Provider >=6.0](https://img.shields.io/badge/google-%3E%3D6.0-4285F4?logo=googlecloud&logoColor=white)](https://registry.terraform.io/providers/hashicorp/google/latest)
[![Agent Skill](https://img.shields.io/badge/Agent_Skill-altissimo--hq%2Fagent--skills-0A7EA4)](https://github.com/altissimo-hq/agent-skills)
[![License](https://img.shields.io/github/license/altissimo-hq/terraform-google-dns-zone)](https://github.com/altissimo-hq/terraform-google-dns-zone/blob/main/LICENSE)

A Terraform module that creates a Cloud DNS managed zone, public or private, and manages all user-creatable Cloud DNS record types (`A`, `AAAA`, `ALIAS`, `CAA`, `CNAME`, `DNSKEY`, `DS`, `HTTPS`, `IPSECKEY`, `MX`, `NAPTR`, `NS`, `PTR`, `SPF`, `SRV`, `SSHFP`, `SVCB`, `TLSA`, and `TXT`).

Published on the Terraform Registry as [`altissimo-hq/dns-zone/google`](https://registry.terraform.io/modules/altissimo-hq/dns-zone/google).

## Usage

A public zone:

```hcl
module "example_com" {
  source  = "altissimo-hq/dns-zone/google"
  version = "~> 1.2"

  project_id   = "my-project"
  dns_name     = "example.com."
  dnssec_state = "on"

  a_records = {
    "@" = { rrdatas = ["203.0.113.10"] }
  }

  caa_records = {
    "@" = { rrdatas = ["0 issue \"letsencrypt.org\"", "0 issue \"pki.goog\""] }
  }

  cname_records = {
    www = { rrdatas = ["example.com."] }
  }

  mx_records = {
    "@" = { rrdatas = ["1 smtp.google.com."], ttl = 3600 }
  }

  txt_records = {
    "@" = { rrdatas = ["\"v=spf1 include:_spf.google.com ~all\""] }
  }
}
```

A private zone: set `zone_visibility = "private"` and list the VPC networks that can resolve it:

```hcl
module "internal_zone" {
  source  = "altissimo-hq/dns-zone/google"
  version = "~> 1.2"

  project_id       = "my-project"
  dns_name         = "internal.example.com."
  zone_visibility  = "private"
  private_networks = ["projects/my-project/global/networks/default"]

  a_records = {
    db = { rrdatas = ["10.0.0.5"] }
  }
}
```

## Things to know

* **Record names are relative to the zone.** The key `@` is the zone apex (`example.com.`); any other key `k` becomes `k.example.com.`. Each record takes `rrdatas` and an optional `ttl` (default `default_ttl`, 300 seconds).
* **Record values follow Cloud DNS syntax:**
  * `ALIAS`, `CNAME`, `MX`, `NS`, `PTR`, and `SRV` targets end with a dot, or Cloud DNS treats them as relative.
  * `MX` values start with a priority: `"10 mx.example.com."`.
  * `SRV` values take priority, weight, port, and target: `"10 60 5060 sip.example.com."` (typically keyed by `_service._proto`, e.g. `"_sip._tcp"`).
  * `CAA` values take flags, tag, and quoted value: `"0 issue \"letsencrypt.org\""`.
  * `PTR` records map reverse-lookup zones (e.g. `113.0.203.in-addr.arpa.`) to hostnames: `"10" = { rrdatas = ["host.example.com."] }`.
  * `ALIAS` is a Cloud DNS record type supported in **public** zones only (useful for CNAME-like resolution at the zone apex `@`).
  * `TXT` values are quoted strings. A value longer than 255 characters, such as a DKIM key, must be split into quoted chunks in one string: `"\"v=DKIM1; k=rsa; p=MIIB...\" \"...rest of key\""`. Prefer `txt_records` over the deprecated `spf_records` type for SPF.
  * `ns_records` is for delegating a subdomain. Don't add `@`: Cloud DNS creates the apex `NS` and `SOA` records itself (which is also why `SOA` has no input here).
* **Only the records you list are managed.** Records added to the zone another way are left alone, and `force_destroy = true` is needed to delete a zone that still holds them.
* **Zone name:** `zone_name` defaults to `dns_name` without the trailing dot, with dots turned into dashes (`example.com.` becomes `example-com`). Changing it replaces the zone.
* **DNSSEC** applies to public zones only. With `dnssec_state = "on"`, the `ds_records` output has the DS record to give your registrar; otherwise it is null.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
| <a name="requirement_google"></a> [google](#requirement\_google) | >= 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_google"></a> [google](#provider\_google) | >= 6.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_dns_managed_zone.zone](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_managed_zone) | resource |
| [google_dns_record_set.a_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.aaaa_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.alias_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.caa_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.cname_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.dnskey_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.ds_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.https_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.ipseckey_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.mx_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.naptr_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.ns_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.ptr_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.spf_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.srv_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.sshfp_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.svcb_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.tlsa_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.txt_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_keys.zone](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/dns_keys) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_a_records"></a> [a\_records](#input\_a\_records) | A records, keyed by name relative to the zone (@ for the apex, www for www.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_aaaa_records"></a> [aaaa\_records](#input\_aaaa\_records) | AAAA records, keyed by name relative to the zone (@ for the apex, www for www.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_alias_records"></a> [alias\_records](#input\_alias\_records) | Cloud DNS ALIAS records, keyed by name relative to the zone (@ for the apex). Public zones only. | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_caa_records"></a> [caa\_records](#input\_caa\_records) | CAA records, keyed by name relative to the zone (@ for the apex, www for www.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_cname_records"></a> [cname\_records](#input\_cname\_records) | CNAME records, keyed by name relative to the zone (e.g. www for www.<dns\_name>; apex CNAME records are not supported by DNS) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_default_ttl"></a> [default\_ttl](#input\_default\_ttl) | Default TTL | `number` | `300` | no |
| <a name="input_dns_name"></a> [dns\_name](#input\_dns\_name) | DNS Name (ex. 'example.com.') | `string` | n/a | yes |
| <a name="input_dnskey_records"></a> [dnskey\_records](#input\_dnskey\_records) | DNSKEY records, keyed by name relative to the zone (@ for the apex; used when transferring a DNSSEC-signed zone) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_dnssec_state"></a> [dnssec\_state](#input\_dnssec\_state) | DNSSEC config (off, on, or transfer). Public zones only. | `string` | `"off"` | no |
| <a name="input_ds_records"></a> [ds\_records](#input\_ds\_records) | DS records for DNSSEC-signed delegated subdomains, keyed by name relative to the zone | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_force_destroy"></a> [force\_destroy](#input\_force\_destroy) | Set to true to let Terraform delete the zone even when it still holds records made outside Terraform. | `bool` | `false` | no |
| <a name="input_https_records"></a> [https\_records](#input\_https\_records) | HTTPS service binding records, keyed by name relative to the zone (@ for the apex, www for www.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_ipseckey_records"></a> [ipseckey\_records](#input\_ipseckey\_records) | IPSECKEY records, keyed by name relative to the zone (@ for the apex, vpn for vpn.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_mx_records"></a> [mx\_records](#input\_mx\_records) | MX records, keyed by name relative to the zone (@ for the apex, www for www.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_naptr_records"></a> [naptr\_records](#input\_naptr\_records) | NAPTR records, keyed by name relative to the zone (@ for the apex, sip for sip.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_ns_records"></a> [ns\_records](#input\_ns\_records) | NS records for delegating subdomains, keyed by name relative to the zone (do not add @; Cloud DNS manages apex NS records) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_private_networks"></a> [private\_networks](#input\_private\_networks) | VPC networks that can see a private zone (self links or ids, ex. 'projects/my-project/global/networks/default'). Required when zone\_visibility is private. | `list(string)` | `[]` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Google Cloud Project for Cloud DNS Managed Zone | `string` | n/a | yes |
| <a name="input_ptr_records"></a> [ptr\_records](#input\_ptr\_records) | PTR records for reverse DNS zones, keyed by name relative to the zone (e.g. 10 for 10.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_spf_records"></a> [spf\_records](#input\_spf\_records) | Legacy SPF records, keyed by name relative to the zone (@ for the apex). Prefer txt\_records for SPF per RFC 7208. | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_srv_records"></a> [srv\_records](#input\_srv\_records) | SRV records, keyed by service name relative to the zone (e.g. \_sip.\_tcp for \_sip.\_tcp.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_sshfp_records"></a> [sshfp\_records](#input\_sshfp\_records) | SSHFP records, keyed by name relative to the zone (e.g. host for host.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_svcb_records"></a> [svcb\_records](#input\_svcb\_records) | SVCB service binding records, keyed by name relative to the zone (@ for the apex, \_dns for \_dns.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_tlsa_records"></a> [tlsa\_records](#input\_tlsa\_records) | TLSA (DANE) records, keyed by name relative to the zone (e.g. \_443.\_tcp.www) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_txt_records"></a> [txt\_records](#input\_txt\_records) | TXT records, keyed by name relative to the zone (@ for the apex, www for www.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_zone_description"></a> [zone\_description](#input\_zone\_description) | Cloud DNS Zone Description | `string` | `null` | no |
| <a name="input_zone_labels"></a> [zone\_labels](#input\_zone\_labels) | Cloud DNS Zone Labels Map | `map(string)` | `null` | no |
| <a name="input_zone_name"></a> [zone\_name](#input\_zone\_name) | Cloud DNS zone name (defaults to dns\_name without the trailing dot, with dots replaced by dashes: example.com. becomes example-com) | `string` | `null` | no |
| <a name="input_zone_visibility"></a> [zone\_visibility](#input\_zone\_visibility) | Cloud DNS Zone Visibility (public or private). A private zone needs at least one network in private\_networks, and DNSSEC applies to public zones only. | `string` | `"public"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_ds_records"></a> [ds\_records](#output\_ds\_records) | DS Record for the Cloud DNS Managed Zone (if DNSSEC enabled) |
| <a name="output_id"></a> [id](#output\_id) | Cloud DNS Managed Zone ID (projects/{project}/managedZones/{name}) |
| <a name="output_managed_zone_id"></a> [managed\_zone\_id](#output\_managed\_zone\_id) | Cloud DNS Managed Zone ID |
| <a name="output_name_servers"></a> [name\_servers](#output\_name\_servers) | Cloud DNS Managed Zone Name Servers |
| <a name="output_zone"></a> [zone](#output\_zone) | Cloud DNS Managed Zone |
<!-- END_TF_DOCS -->

## Using this module with an AI agent

Altissimo publishes an [agent skill](https://github.com/altissimo-hq/agent-skills) for its
Terraform modules. It teaches AI coding agents how this module behaves, what to check
before an apply, how to upgrade it, and how to report a problem.

- **Claude Code:** `/plugin marketplace add altissimo-hq/agent-skills`, then
  `/plugin install terraform-modules@altissimo-skills`
- **Codex:** `codex plugin marketplace add https://github.com/altissimo-hq/agent-skills.git`,
  then `codex plugin add terraform-modules@altissimo-skills`
- **Other agents:** see the [agent-skills README](https://github.com/altissimo-hq/agent-skills#readme).
