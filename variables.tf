variable "prefix" {
  description = "Resource name prefix (lowercase recommended)."
  type        = string
}

/*
  Important: For `storage_account_name` generation we use the `prefix` directly.
  To ensure Azure Storage naming rules are met, make sure `prefix` is lowercase
  and contains only letters and numbers (no hyphens). Storage account names
  must be 3-24 characters and contain only lowercase letters and numbers.
*/

variable "resource_group_name" {
  description = "Optional explicit resource group name. Leave empty to generate from prefix."
  type        = string
  default     = ""
}

variable "location" {
  description = "Azure region to deploy into."
  type        = string
  default     = "eastus"
}

variable "tags" {
  description = "Tags applied to resources."
  type        = map(string)
  default     = {}
}
