variable "data_protection_backup_policy_disks" {
  description = <<EOT
Map of data_protection_backup_policy_disks, attributes below
Required:
    - backup_repeating_time_intervals
    - default_retention_duration
    - name
    - vault_id
Optional:
    - time_zone
    - retention_rule (block):
        - criteria (required, block):
            - absolute_criteria (optional)
        - duration (required)
        - name (required)
        - priority (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
EOT

  type = map(object({
    backup_repeating_time_intervals = list(string)
    default_retention_duration      = string
    name                            = string
    vault_id                        = string
    time_zone                       = optional(string)
    retention_rule = optional(list(object({
      criteria = object({
        absolute_criteria = optional(string)
      })
      duration = string
      name     = string
      priority = number
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_disks : (
        can(regex("^[-a-zA-Z0-9]{3,150}$", v.name))
      )
    ])
    error_message = "DataProtection BackupPolicy name must be 3 - 150 characters long, contain only letters, numbers and hyphens."
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_disks : (
        can(regex("^(/[^/]+/[^/]+)+$", v.vault_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_disks : (
        v.retention_rule == null || alltrue([for item in v.retention_rule : (item.criteria.absolute_criteria == null || (contains(["AllBackup", "FirstOfDay", "FirstOfMonth", "FirstOfWeek", "FirstOfYear"], item.criteria.absolute_criteria)))])
      )
    ])
    error_message = "must be one of: \"AllBackup\", \"FirstOfDay\", \"FirstOfMonth\", \"FirstOfWeek\", \"FirstOfYear\""
  }
  validation {
    condition = alltrue([
      for k, v in var.data_protection_backup_policy_disks : (
        v.time_zone == null || (length(v.time_zone) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

