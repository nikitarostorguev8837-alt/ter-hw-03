resource "local_file" "ansible_inventory" {
  filename = "${path.module}/${var.inventory_file}"
  content = templatefile("${path.module}/hosts.tftpl", {
    groups = {
      webservers = yandex_compute_instance.web
      databases  = values(yandex_compute_instance.db)
      storage    = [yandex_compute_instance.storage]
    }
  })
}
