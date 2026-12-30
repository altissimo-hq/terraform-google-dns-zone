# Altissimo - Google Cloud DNS Zone (Terraform Module)

[![Validate](https://github.com/altissimo-hq/terraform-google-dns-zone/actions/workflows/validate.yaml/badge.svg)](https://github.com/altissimo-hq/terraform-google-dns-zone/actions/workflows/validate.yaml)
[![Terraform Registry](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Fdns-zone%2Fgoogle&query=%24.version&label=Terraform%20Registry&prefix=v&logo=terraform&logoColor=white&color=7B42BC)](https://registry.terraform.io/modules/altissimo-hq/dns-zone/google/latest)
[![Downloads](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fregistry.terraform.io%2Fv1%2Fmodules%2Faltissimo-hq%2Fdns-zone%2Fgoogle&query=%24.downloads&label=downloads&color=blue)](https://registry.terraform.io/modules/altissimo-hq/dns-zone/google/latest)
[![Terraform >=1.3](https://img.shields.io/badge/Terraform-%3E%3D1.3-844FBA?logo=terraform&logoColor=white)](https://github.com/altissimo-hq/terraform-google-dns-zone/blob/main/versions.tf)
[![Google Provider >=6.0](https://img.shields.io/badge/google-%3E%3D6.0-4285F4?logo=googlecloud&logoColor=white)](https://registry.terraform.io/providers/hashicorp/google/latest)
[![Agent Skill](https://img.shields.io/badge/Agent_Skill-altissimo--hq%2Fagent--skills-0A7EA4)](https://github.com/altissimo-hq/agent-skills)
[![License](https://img.shields.io/github/license/altissimo-hq/terraform-google-dns-zone)](https://github.com/altissimo-hq/terraform-google-dns-zone/blob/main/LICENSE)

A Terraform module that creates a Cloud DNS managed zone, public or private, and its A, AAAA, CNAME, MX, NS and TXT records.

Published on the Terraform Registry as [`altissimo-hq/dns-zone/google`](https://registry.terraform.io/modules/altissimo-hq/dns-zone/google).

## Usage

A public zone:

```hcl
module "example_com" {
  source  = "altissimo-hq/dns-zone/google"
  version = "~> 1.1"

  project_id   = "my-project"
  dns_name     = "example.com."
  dnssec_state = "on"

  a_records = {
    "@" = { rrdatas = ["203.0.113.10"] }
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
  version = "~> 1.1"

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
  * MX values start with a priority: `"10 mx.example.com."`.
  * CNAME and MX targets end with a dot, or Cloud DNS treats them as relative.
  * TXT values are quoted strings. A value longer than 255 characters, such as a DKIM key, must be split into quoted chunks in one string: `"\"v=DKIM1; k=rsa; p=MIIB...\" \"...rest of key\""`.
  * `ns_records` is for delegating a subdomain. Don't add `@`: Cloud DNS creates the apex NS and SOA records itself.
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
| [google_dns_record_set.cname_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.mx_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.ns_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_record_set.txt_records](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/dns_record_set) | resource |
| [google_dns_keys.zone](https://registry.terraform.io/providers/hashicorp/google/latest/docs/data-sources/dns_keys) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_a_records"></a> [a\_records](#input\_a\_records) | A records, keyed by name relative to the zone (@ for the apex, www for www.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_aaaa_records"></a> [aaaa\_records](#input\_aaaa\_records) | AAAA records, keyed by name relative to the zone (@ for the apex, www for www.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_cname_records"></a> [cname\_records](#input\_cname\_records) | CNAME records, keyed by name relative to the zone (e.g. www for www.<dns\_name>; apex CNAME records are not supported by DNS) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_default_ttl"></a> [default\_ttl](#input\_default\_ttl) | Default TTL | `number` | `300` | no |
| <a name="input_dns_name"></a> [dns\_name](#input\_dns\_name) | DNS Name (ex. 'example.com.') | `string` | n/a | yes |
| <a name="input_dnssec_state"></a> [dnssec\_state](#input\_dnssec\_state) | DNSSEC config (off, on, or transfer). Public zones only. | `string` | `"off"` | no |
| <a name="input_force_destroy"></a> [force\_destroy](#input\_force\_destroy) | Set to true to let Terraform delete the zone even when it still holds records made outside Terraform. | `bool` | `false` | no |
| <a name="input_mx_records"></a> [mx\_records](#input\_mx\_records) | MX records, keyed by name relative to the zone (@ for the apex, www for www.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_ns_records"></a> [ns\_records](#input\_ns\_records) | NS records, keyed by name relative to the zone (@ for the apex, www for www.<dns\_name>) | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_private_networks"></a> [private\_networks](#input\_private\_networks) | VPC networks that can see a private zone (self links or ids, ex. 'projects/my-project/global/networks/default'). Required when zone\_visibility is private. | `list(string)` | `[]` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Google Cloud Project for Cloud DNS Managed Zone | `string` | n/a | yes |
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
