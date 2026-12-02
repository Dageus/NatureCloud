locals {
  app_destination = "/tmp/webserver.jar"

  service_path        = "${path.root}/scripts/webserver.service"
  service_destination = "/tmp/webserver.service"

  syft_bin_dest = "/tmp/syft"
  syft_enabled  = var.syft_bin != null ? [1] : []

  sbom_remote = "/tmp/sbom.spdx.json"
}

build {
  name    = "worker"
  sources = ["source.amazon-ebs.worker"]

  provisioner "file" {
    source      = var.app_path
    destination = local.app_destination
  }

  provisioner "file" {
    source      = local.service_path
    destination = local.service_destination
  }

  provisioner "shell-local" {
    inline = [
      "mkdir -p ${path.root}/build"
    ]
  }

  provisioner "shell" {
    inline = [
      "sudo groupadd apps",
      "sudo useradd -c \"NatureCloud app controller\" --system --no-create-home -g apps --shell /usr/sbin/nologin nature_cloud",

      "sudo dnf install -y java-${var.java_version}-amazon-corretto-headless",
      "/usr/bin/java -version",

      "sudo mkdir -p /opt/nature_cloud",
      "sudo install -o root -g root -m 0644 ${local.app_destination} /opt/nature_cloud/webserver.jar",
      "sudo install -o root -g root -m 0644 ${local.service_destination} /etc/systemd/system/webserver.service",
      "sudo systemctl daemon-reload",
      "systemd-analyze verify /etc/systemd/system/webserver.service",

      "sudo systemctl enable webserver",
    ]
  }

  dynamic "provisioner" {
    for_each = local.syft_enabled
    labels   = ["file"]
    content {
      source      = var.syft_bin
      destination = local.syft_bin_dest
    }
  }

  dynamic "provisioner" {
    for_each = local.syft_enabled
    labels   = ["shell"]
    content {
      inline = [
        "chmod 0755 ${local.syft_bin_dest}",
        "sudo ${local.syft_bin_dest} scan dir:/ -o spdx-json=${local.sbom_remote} --exclude './proc/**' --exclude './sys/**' --exclude './dev/**' --exclude './run/**' --exclude './tmp/**'",
      ]
    }
  }

  dynamic "provisioner" {
    for_each = local.syft_enabled
    labels   = ["file"]
    content {
      direction   = "download"
      source      = local.sbom_remote
      destination = "${path.root}/build/sbom.spdx.json"
    }
  }

  dynamic "provisioner" {
    for_each = local.syft_enabled
    labels   = ["shell"]
    content {
      inline = ["sudo rm -f ${local.syft_bin_dest} ${local.sbom_remote}"]
    }
  }

  provisioner "shell" {
    inline = [
      "sudo dnf clean all",
      "sudo cloud-init clean --logs --seed",
      "sudo rm -f /etc/ssh/ssh_host_*",
      "sudo journalctl --rotate",
      "sudo journalctl --vacuum-time=1s",
      "sudo find /var/log -type f -exec truncate -s 0 {} +",
      "sudo rm -rf /var/tmp/*",
      "sudo rm -f /home/ec2-user/.ssh/authorized_keys /root/.ssh/authorized_keys",
      "sudo truncate -s 0 /etc/machine-id",
    ]
  }

  post-processor "manifest" {
    output     = "${path.root}/build/manifest.json"
    strip_path = true
    custom_data = {
      git_sha      = var.git_sha
      app_version  = var.app_version
      java_version = var.java_version
      source_ami   = "${build.SourceAMI}"
    }
  }

  post-processor "provenance" {
    output_dir = "${path.root}/build/"
    template   = "packer/worker/main.pkr.hcl"
    user_variables = {
      git_sha     = var.git_sha,
      app_version = var.app_version,
    }
  }
}
