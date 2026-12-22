# terraform-google-dns-zone

This module creates a Google Cloud DNS Managed Zone and resources records, including A records, CNAMES, MX records and TXT records.

Zones are public by default. For a private zone, set `zone_visibility = "private"` and list the VPC networks that can resolve it:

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

DNSSEC (`dnssec_state`) applies to public zones only; it is ignored for private ones.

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
| <a name="input_a_records"></a> [a\_records](#input\_a\_records) | Google Cloud DNS A Records | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_aaaa_records"></a> [aaaa\_records](#input\_aaaa\_records) | Google Cloud DNS AAAA Records | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_cname_records"></a> [cname\_records](#input\_cname\_records) | Google Cloud DNS CNAME Records | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_default_ttl"></a> [default\_ttl](#input\_default\_ttl) | Default TTL | `number` | `300` | no |
| <a name="input_dns_name"></a> [dns\_name](#input\_dns\_name) | DNS Name (ex. 'example.com.') | `string` | n/a | yes |
| <a name="input_dnssec_state"></a> [dnssec\_state](#input\_dnssec\_state) | DNSSEC config (off, on, or transfer) | `string` | `"off"` | no |
| <a name="input_force_destroy"></a> [force\_destroy](#input\_force\_destroy) | Set this true to delete all records in the zone. | `string` | `false` | no |
| <a name="input_mx_records"></a> [mx\_records](#input\_mx\_records) | Google Cloud DNS MX Records | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_ns_records"></a> [ns\_records](#input\_ns\_records) | Google Cloud DNS NS Records | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_private_networks"></a> [private\_networks](#input\_private\_networks) | VPC networks that can see a private zone (self links or ids, ex. 'projects/my-project/global/networks/default'). Required when zone\_visibility is private. | `list(string)` | `[]` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Google Cloud Project for Cloud DNS Managed Zone | `string` | n/a | yes |
| <a name="input_txt_records"></a> [txt\_records](#input\_txt\_records) | Google Cloud DNS TXT Records | <pre>map(object({<br/>    rrdatas = list(string)<br/>    ttl     = optional(number)<br/>  }))</pre> | `{}` | no |
| <a name="input_zone_description"></a> [zone\_description](#input\_zone\_description) | Cloud DNS Zone Description | `string` | `null` | no |
| <a name="input_zone_labels"></a> [zone\_labels](#input\_zone\_labels) | Cloud DNS Zone Labels Map | `map(string)` | `null` | no |
| <a name="input_zone_name"></a> [zone\_name](#input\_zone\_name) | Cloud DNS Zone Name | `string` | `null` | no |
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
