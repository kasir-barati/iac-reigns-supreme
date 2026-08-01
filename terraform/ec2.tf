locals {
  ecr_registry   = "${data.aws_caller_identity.current.account_id}.dkr.ecr.${data.aws_region.current.name}.amazonaws.com"
  image_repo_url = aws_ecr_repository.app.repository_url

  user_data = <<-EOT
    #!/bin/bash
    set -euxo pipefail

    dnf update -y
    dnf install -y docker amazon-ecr-credential-helper

    systemctl enable --now docker

    mkdir -p /root/.docker
    cat > /root/.docker/config.json <<'JSON'
    {
      "credHelpers": {
        "${local.ecr_registry}": "ecr-login"
      }
    }
    JSON

    cat > /etc/systemd/system/${var.name_prefix}.service <<'UNIT'
    [Unit]
    Description=${var.name_prefix}
    After=docker.service
    Requires=docker.service

    [Service]
    Restart=always
    RestartSec=5
    ExecStartPre=-/usr/bin/docker rm -f ${var.name_prefix}
    ExecStartPre=/usr/bin/docker pull ${local.image_repo_url}:latest
    ExecStart=/usr/bin/docker run --rm --name ${var.name_prefix} \
      -p 80:${var.app_port} \
      ${local.image_repo_url}:latest
    ExecStop=/usr/bin/docker stop ${var.name_prefix}

    [Install]
    WantedBy=multi-user.target
    UNIT

    systemctl daemon-reload
    systemctl enable ${var.name_prefix}.service
  EOT
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.web.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name
  user_data              = local.user_data

  metadata_options {
    http_tokens                 = "required"
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 2
  }

  tags = {
    Name = "${var.name_prefix}-app"
  }
}
