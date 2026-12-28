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

variable "dnssec_state" {
  description = "DNSSEC config (off, on, or transfer). Public zones only."
  type        = string
  default     = "off"

  validation {
    condition     = contains(["off", "on", "transfer"], var.dnssec_state)
    error_message = "dnssec_state must be off, on or transfer."
  }
}

variable "force_destroy" {
  description = "Set to true to let Terraform delete the zone even when it still holds records made outside Terraform."
  type        = bool
  default     = false
}

variable "mx_records" {
  description = "MX records, keyed by name relative to the zone (@ for the apex, www for www.<dns_name>)"
  type = map(object({
    rrdatas = list(string)
    ttl     = optional(number)
  }))
  default = {}
}

variable "ns_records" {
  description = "NS records, keyed by name relative to the zone (@ for the apex, www for www.<dns_name>)"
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
