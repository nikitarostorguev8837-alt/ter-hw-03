locals {
  vm_metadata = {
    serial-port-enable = "1"
    ssh-keys           = "${var.ssh_user}:${file(pathexpand(var.ssh_public_key_path))}"
  }
}
