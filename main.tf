resource "azurerm_linux_virtual_machine" "vm" {
  for_each = var.virtual_machines

  name = "${lower(var.environment)}-vm-${each.value.name}"

  resource_group_name = data.azurerm_resource_group.rg[each.key].name

  location = each.value.location

  size = each.value.size

  admin_username = each.value.admin_username

  network_interface_ids = [
    data.azurerm_network_interface.nic[each.key].id
  ]

  disable_password_authentication = true

  admin_ssh_key {
    username   = each.value.admin_username
    public_key = each.value.public_key
  }

  os_disk {
    caching              = each.value.os_disk.caching
    storage_account_type = each.value.os_disk.storage_account_type
    disk_size_gb         = each.value.os_disk.disk_size_gb
  }

  source_image_reference {
    publisher = each.value.image.publisher
    offer     = each.value.image.offer
    sku       = each.value.image.sku
    version   = each.value.image.version
  }

  tags = merge(
    each.value.tags,
    {
      Environment = upper(var.environment)
    }
  )

  timeouts {
    create = each.value.timeouts.create
    read   = each.value.timeouts.read
    update = each.value.timeouts.update
    delete = each.value.timeouts.delete
  }
}