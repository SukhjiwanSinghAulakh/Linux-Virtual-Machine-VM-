variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "uat", "prod"], lower(var.environment))
    error_message = "Environment must be dev, uat, or prod."
  }
}

variable "virtual_machines" {
  type = map(object({
    name                  = string
    resource_group_name   = string
    network_interface_name = string
    location      = string
    size          = string
    admin_username = string
    password      = optional(string)
    public_key    = optional(string)


    image = object({
      publisher = string
      offer     = string
      sku       = string
      version   = string
    })

    os_disk = optional(object({
      caching              = optional(string, "ReadWrite")
      storage_account_type = optional(string, "Standard_LRS")
      disk_size_gb         = optional(number, 30)
    }), {})

    tags = optional(map(string), {})

    timeouts = optional(object({
      create = optional(string, "90m")
      read   = optional(string, "5m")
      update = optional(string, "90m")
      delete = optional(string, "90m")
    }), {})
  }))
}
