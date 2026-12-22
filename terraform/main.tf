terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  region = "ap-southeast-1"
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]

  }
}

resource "aws_security_group" "web_sg" {
  name        = "python-nginx-sg"
  description = "Security Group for the python nginx web application"

}

resource "aws_vpc_security_group_ingress_rule" "web_sg_ipv4" {
  security_group_id = aws_security_group.web_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}
resource "aws_vpc_security_group_ingress_rule" "web_sg_22_ipv4" {
  security_group_id = aws_security_group.web_sg.id
  cidr_ipv4         = "103.3.83.241/32"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}
resource "aws_vpc_security_group_egress_rule" "web_sg_traffic_ipv4" {
  security_group_id = aws_security_group.web_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_key_pair" "open_22" {
  key_name   = "open_port_22"
  public_key = file("~/.ssh/id_ed25519.pub")
}

resource "aws_instance" "web_instance" {
  ami                         = data.aws_ami.ubuntu.id
  user_data_replace_on_change = true
  instance_type               = "t3.micro"
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  key_name                    = aws_key_pair.open_22.key_name
  tags = {
    Name = "python-nginx-server"
  }

  user_data = <<-EOF
#!/bin/bash
set -e

# Add Docker's official GPG key:
sudo apt update -y
sudo apt install -y ca-certificates curl git
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
sudo tee /etc/apt/sources.list.d/docker.sources <<DOCKER_REPO
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "$${UBUNTU_CODENAME:-$$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
DOCKER_REPO

sudo apt update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
systemctl enable --now docker
usermod -aG docker ubuntu

git clone https://github.com/McLei20/python-nginx-pipeline.git /opt/app
cd /opt/app
docker compose up -d --build
EOF
}



output "public_ip" {
  description = "Public IP of the python nginx ec2 instance"
  value       = aws_instance.web_instance.public_ip
}
