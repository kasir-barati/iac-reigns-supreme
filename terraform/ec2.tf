locals {
  backend_repo_url  = aws_ecr_repository.backend.repository_url
  frontend_repo_url = aws_ecr_repository.frontend.repository_url

  # Same base user-data for both, parameterised by service name + image repo.
  base_user_data = <<-EOT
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
  EOT

  backend_user_data = <<-EOT
    ${local.base_user_data}

    cat > /etc/systemd/system/backend.service <<'UNIT'
    [Unit]
    Description=backend
    After=docker.service
    Requires=docker.service

    [Service]
    Restart=always
    RestartSec=5
    ExecStartPre=-/usr/bin/docker rm -f backend
    ExecStartPre=/usr/bin/docker pull ${local.backend_repo_url}:latest
    ExecStart=/usr/bin/docker run --rm --name backend -p 80:${var.app_port} ${local.backend_repo_url}:latest
    ExecStop=/usr/bin/docker stop backend

    [Install]
    WantedBy=multi-user.target
    UNIT

    systemctl daemon-reload
    systemctl enable backend.service
  EOT

  frontend_user_data = <<-EOT
    ${local.base_user_data}

    cat > /etc/systemd/system/frontend.service <<'UNIT'
    [Unit]
    Description=frontend
    After=docker.service
    Requires=docker.service

    [Service]
    Restart=always
    RestartSec=5
    ExecStartPre=-/usr/bin/docker rm -f frontend
    ExecStartPre=/usr/bin/docker pull ${local.frontend_repo_url}:latest
    ExecStart=/usr/bin/docker run --rm --name frontend -p 80:${var.app_port} ${local.frontend_repo_url}:latest
    ExecStop=/usr/bin/docker stop frontend

    [Install]
    WantedBy=multi-user.target
    UNIT

    systemctl daemon-reload
    systemctl enable frontend.service
  EOT
}

# ---------------------------------------------------------------------------
# Backend EC2 + Elastic IP.
# The frontend image is built with VITE_API_URL hard-coded, so the backend
# address must be stable across redeploys — hence the EIP.
# ---------------------------------------------------------------------------
resource "aws_instance" "backend" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.web.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name
  user_data              = local.backend_user_data

  metadata_options {
    http_tokens                 = "required"
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 2
  }

  tags = {
    Name = "dockerized-nestjs-reactjs-backend-app"
    Role = "backend"
  }
}

resource "aws_eip" "backend" {
  domain   = "vpc"
  instance = aws_instance.backend.id

  tags = {
    Name = "dockerized-nestjs-reactjs-backend-eip"
  }
}

# ---------------------------------------------------------------------------
# Frontend EC2 — auto-assigned public IP is fine; it isn't referenced
# elsewhere.
# ---------------------------------------------------------------------------
resource "aws_instance" "frontend" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.web.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2.name
  user_data              = local.frontend_user_data

  metadata_options {
    http_tokens                 = "required"
    http_endpoint               = "enabled"
    http_put_response_hop_limit = 2
  }

  tags = {
    Name = "dockerized-nestjs-reactjs-frontend-app"
    Role = "frontend"
  }
}
