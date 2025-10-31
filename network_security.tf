##############################
# Data Sources
##############################

# Get info about existing instances
data "aws_instance" "public" {
  instance_id = var.public_instance_id
}

data "aws_instance" "private" {
  instance_id = var.private_instance_id
}

##############################
# SSH Security Group
##############################

resource "aws_security_group" "ssh" {
  name        = "cmtr-ghjc0xhd-ssh-sg"
  description = "Allow SSH and ICMP from allowed IP ranges"
  vpc_id      = var.vpc_id

  tags = {
    Project = "cmtr-ghjc0xhd"
    Name    = "cmtr-ghjc0xhd-ssh-sg"
  }
}

# Allow SSH from allowed_ip_range
resource "aws_security_group_rule" "ssh_ingress_ssh" {
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = var.allowed_ip_range
  security_group_id = aws_security_group.ssh.id
  description       = "Allow SSH from allowed_ip_range"
}

# Allow ICMP from allowed_ip_range
resource "aws_security_group_rule" "ssh_ingress_icmp" {
  type              = "ingress"
  from_port         = -1
  to_port           = -1
  protocol          = "icmp"
  cidr_blocks       = var.allowed_ip_range
  security_group_id = aws_security_group.ssh.id
  description       = "Allow ICMP from allowed_ip_range"
}

# Allow all outbound
resource "aws_security_group_rule" "ssh_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.ssh.id
  description       = "Allow all outbound traffic"
}

##############################
# Public HTTP Security Group
##############################

resource "aws_security_group" "public_http" {
  name        = "cmtr-ghjc0xhd-public-http-sg"
  description = "Allow HTTP (80) and ICMP from allowed IP ranges"
  vpc_id      = var.vpc_id

  tags = {
    Project = "cmtr-ghjc0xhd"
    Name    = "cmtr-ghjc0xhd-public-http-sg"
  }
}

# Allow HTTP (80) from allowed_ip_range
resource "aws_security_group_rule" "public_http_ingress_http" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  cidr_blocks       = var.allowed_ip_range
  security_group_id = aws_security_group.public_http.id
  description       = "Allow HTTP (80) from allowed_ip_range"
}

# Allow ICMP from allowed_ip_range
resource "aws_security_group_rule" "public_http_ingress_icmp" {
  type              = "ingress"
  from_port         = -1
  to_port           = -1
  protocol          = "icmp"
  cidr_blocks       = var.allowed_ip_range
  security_group_id = aws_security_group.public_http.id
  description       = "Allow ICMP from allowed_ip_range"
}

# Allow all outbound
resource "aws_security_group_rule" "public_http_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.public_http.id
  description       = "Allow all outbound traffic"
}

##############################
# Private HTTP Security Group
##############################

resource "aws_security_group" "private_http" {
  name        = "cmtr-ghjc0xhd-private-http-sg"
  description = "Allow HTTP (8080) and ICMP only from the public HTTP security group"
  vpc_id      = var.vpc_id

  tags = {
    Project = "cmtr-ghjc0xhd"
    Name    = "cmtr-ghjc0xhd-private-http-sg"
  }
}

# Allow HTTP (8080) from Public HTTP SG
resource "aws_security_group_rule" "private_http_ingress_http_from_public_sg" {
  type                     = "ingress"
  from_port                = 8080
  to_port                  = 8080
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.public_http.id
  security_group_id        = aws_security_group.private_http.id
  description              = "Allow HTTP (8080) from public HTTP SG"
}

# Allow ICMP from Public HTTP SG
resource "aws_security_group_rule" "private_http_ingress_icmp_from_public_sg" {
  type                     = "ingress"
  from_port                = -1
  to_port                  = -1
  protocol                 = "icmp"
  source_security_group_id = aws_security_group.public_http.id
  security_group_id        = aws_security_group.private_http.id
  description              = "Allow ICMP from public HTTP SG"
}

# Allow all outbound
resource "aws_security_group_rule" "private_http_egress_all" {
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.private_http.id
  description       = "Allow all outbound traffic"
}

##############################
# Attach Security Groups to Instances
##############################

# Attach SSH + Public HTTP SGs to Public Instance
resource "aws_network_interface_sg_attachment" "attach_public_ssh" {
  network_interface_id = data.aws_instance.public.network_interface_id
  security_group_id    = aws_security_group.ssh.id
}

resource "aws_network_interface_sg_attachment" "attach_public_http" {
  network_interface_id = data.aws_instance.public.network_interface_id
  security_group_id    = aws_security_group.public_http.id
}

# Attach SSH + Private HTTP SGs to Private Instance
resource "aws_network_interface_sg_attachment" "attach_private_ssh" {
  network_interface_id = data.aws_instance.private.network_interface_id
  security_group_id    = aws_security_group.ssh.id
}

resource "aws_network_interface_sg_attachment" "attach_private_privatehttp" {
  network_interface_id = data.aws_instance.private.network_interface_id
  security_group_id    = aws_security_group.private_http.id
}
