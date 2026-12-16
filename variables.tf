variable "private_dns_resolver_forwarding_rules" {
  description = <<EOT
Map of private_dns_resolver_forwarding_rules, attributes below
Required:
    - dns_forwarding_ruleset_id
    - domain_name
    - name
    - target_dns_servers (block):
        - ip_address (required)
        - port (optional)
Optional:
    - enabled
    - metadata
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    dns_forwarding_ruleset_id = string
    domain_name               = string
    name                      = string
    enabled                   = optional(bool)
    metadata                  = optional(map(string))
    target_dns_servers = list(object({
      ip_address = string
      port       = optional(number)
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_forwarding_rules : (
        length(v.target_dns_servers) >= 1
      )
    ])
    error_message = "Each target_dns_servers list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_forwarding_rules : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_forwarding_rules : (
        can(regex("^(/[^/]+/[^/]+)+$", v.dns_forwarding_ruleset_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_forwarding_rules : (
        length(v.domain_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.private_dns_resolver_forwarding_rules : (
        alltrue([for item in v.target_dns_servers : (length(item.ip_address) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
}

