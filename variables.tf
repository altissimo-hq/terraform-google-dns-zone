variable "a_records" {
  description = "A records, keyed by name relative to the zone (@ for the apex, www for www.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "aaaa_records" {
  description = "AAAA records, keyed by name relative to the zone (@ for the apex, www for www.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "alias_records" {
  description = "Cloud DNS ALIAS records, keyed by name relative to the zone (@ for the apex). Public zones only."
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "caa_records" {
  description = "CAA records, keyed by name relative to the zone (@ for the apex, www for www.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "cname_records" {
  description = "CNAME records, keyed by name relative to the zone (e.g. www for www.<dns_name>; apex CNAME records are not supported by DNS)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "default_ttl" {
  description = "Default TTL"
  type        = number
  default     = 300
}

variable "dns_name" {
  description = "DNS Name (ex. 'example.com.')"
  type        = string

  validation {
    condition     = endswith(var.dns_name, ".")
    error_message = "dns_name must end with a trailing dot (e.g. \"example.com.\")."
  }
}

variable "dnskey_records" {
  description = "DNSKEY records, keyed by name relative to the zone (@ for the apex; used when transferring a DNSSEC-signed zone)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "dnssec_state" {
  description = "DNSSEC config (off, on, or transfer). Public zones only."
  type        = string
  default     = "off"

  validation {
    condition     = contains(["off", "on", "transfer"], var.dnssec_state)
    error_message = "dnssec_state must be off, on or transfer."
  }
}

variable "ds_records" {
  description = "DS records for DNSSEC-signed delegated subdomains, keyed by name relative to the zone"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "force_destroy" {
  description = "Set to true to let Terraform delete the zone even when it still holds records made outside Terraform."
  type        = bool
  default     = false
}

variable "https_records" {
  description = "HTTPS service binding records, keyed by name relative to the zone (@ for the apex, www for www.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "ipseckey_records" {
  description = "IPSECKEY records, keyed by name relative to the zone (@ for the apex, vpn for vpn.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "mx_records" {
  description = "MX records, keyed by name relative to the zone (@ for the apex, www for www.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "naptr_records" {
  description = "NAPTR records, keyed by name relative to the zone (@ for the apex, sip for sip.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "ns_records" {
  description = "NS records for delegating subdomains, keyed by name relative to the zone (do not add @; Cloud DNS manages apex NS records)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "private_networks" {
  description = "VPC networks that can see a private zone (self links or ids, ex. 'projects/my-project/global/networks/default'). Required when zone_visibility is private."
  type        = list(string)
  default     = []
}

variable "project_id" {
  description = "Google Cloud Project for Cloud DNS Managed Zone"
  type        = string
}

variable "ptr_records" {
  description = "PTR records for reverse DNS zones, keyed by name relative to the zone (e.g. 10 for 10.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "spf_records" {
  description = "Legacy SPF records, keyed by name relative to the zone (@ for the apex). Prefer txt_records for SPF per RFC 7208."
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "srv_records" {
  description = "SRV records, keyed by service name relative to the zone (e.g. _sip._tcp for _sip._tcp.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "sshfp_records" {
  description = "SSHFP records, keyed by name relative to the zone (e.g. host for host.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "svcb_records" {
  description = "SVCB service binding records, keyed by name relative to the zone (@ for the apex, _dns for _dns.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "tlsa_records" {
  description = "TLSA (DANE) records, keyed by name relative to the zone (e.g. _443._tcp.www)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "txt_records" {
  description = "TXT records, keyed by name relative to the zone (@ for the apex, www for www.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "zone_description" {
  description = "Cloud DNS Zone Description"
  type        = string
  default     = null
}

variable "zone_labels" {
  description = "Cloud DNS Zone Labels Map"
  type        = map(string)
  default     = null
}

variable "zone_name" {
  description = "Cloud DNS zone name (defaults to dns_name without the trailing dot, with dots replaced by dashes: example.com. becomes example-com)"
  type        = string
  default     = null
}

variable "zone_visibility" {
  description = "Cloud DNS Zone Visibility (public or private). A private zone needs at least one network in private_networks, and DNSSEC applies to public zones only."
  type        = string
  default     = "public"

  validation {
    condition     = contains(["public", "private"], var.zone_visibility)
    error_message = "zone_visibility must be public or private."
  }
}
