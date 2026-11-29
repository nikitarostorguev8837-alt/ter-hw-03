variable "cloud_id" {
  type        = string
  description = "Yandex Cloud ID"
}

variable "folder_id" {
  type        = string
  description = "Yandex Cloud folder ID"
}

variable "service_account_key_file" {
  type        = string
  default     = "~/.authorized_key.json"
  description = "Path to the service account authorized key"
}

variable "default_zone" {
  type        = string
  default     = "ru-central1-d"
  description = "Availability zone for all resources"
}

variable "web_zone" {
  type        = string
  default     = "ru-central1-a"
  description = "Availability zone for web virtual machines"
}

variable "default_cidr" {
  type        = list(string)
  default     = ["10.0.1.0/24"]
  description = "Subnet CIDR blocks"
}

variable "web_cidr" {
  type        = list(string)
  default     = ["10.0.2.0/24"]
  description = "Web subnet CIDR blocks"
}

variable "vpc_name" {
  type        = string
  default     = "develop"
  description = "VPC network and subnet name"
}

variable "vm_image_family" {
  type        = string
  default     = "ubuntu-2004-lts"
  description = "Image family for all virtual machines"
}

variable "vm_platform_id" {
  type        = string
  default     = "standard-v3"
  description = "Compute platform for all virtual machines"
}

variable "vm_nat" {
  type        = bool
  default     = true
  description = "Assign public IP addresses to virtual machines"
}

variable "vm_preemptible" {
  type        = bool
  default     = true
  description = "Use preemptible virtual machines"
}

variable "vm_core_fraction" {
  type        = number
  default     = 20
  description = "Guaranteed CPU share for all virtual machines"
}

variable "ssh_user" {
  type        = string
  default     = "ubuntu"
  description = "SSH user configured through instance metadata"
}

variable "ssh_public_key_path" {
  type        = string
  default     = "~/.ssh/netology_ed25519.pub"
  description = "Path to the SSH public key"
}

variable "web_vm_count" {
  type        = number
  default     = 2
  description = "Number of identical web virtual machines"
}

variable "web_vm_resources" {
  type = object({
    cores     = number
    memory    = number
    disk_size = number
    disk_type = string
  })
  default = {
    cores     = 2
    memory    = 1
    disk_size = 5
    disk_type = "network-hdd"
  }
  description = "Resources for each web virtual machine"
}

variable "each_vm" {
  type = list(object({
    vm_name     = string
    cpu         = number
    ram         = number
    disk_volume = number
  }))
  default = [
    {
      vm_name     = "main"
      cpu         = 2
      ram         = 2
      disk_volume = 5
    },
    {
      vm_name     = "replica"
      cpu         = 2
      ram         = 4
      disk_volume = 7
    }
  ]
  description = "Database virtual machines with individual resources"
}

variable "storage_vm_resources" {
  type = object({
    cores     = number
    memory    = number
    disk_size = number
    disk_type = string
  })
  default = {
    cores     = 2
    memory    = 2
    disk_size = 5
    disk_type = "network-hdd"
  }
  description = "Resources for the storage virtual machine"
}

variable "additional_disk_count" {
  type        = number
  default     = 3
  description = "Number of disks attached to the storage virtual machine"
}

variable "additional_disk_size" {
  type        = number
  default     = 1
  description = "Size of each additional disk in GiB"
}

variable "additional_disk_type" {
  type        = string
  default     = "network-hdd"
  description = "Type of additional disks"
}

variable "inventory_file" {
  type        = string
  default     = "hosts.ini"
  description = "Generated Ansible inventory file name"
}
