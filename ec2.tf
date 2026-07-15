##############################
# keypair for login
##############################

resource aws_key_pair my_key {
    key_name = "terra-key-ec2"
    public_key = file("terra-key-ec2.pub")
}



################################
# VPC and security group 
################################

resource aws_default_vpc default {
}

resource aws_security_group my_security_group {
  name        = "automate-sg"
  description = "Security group for ec2-server"
  vpc_id      = aws_default_vpc.default.id

# inbound rules
  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow Flask App"
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

# outbound rules
  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "automate-sg"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}


#########################
# ec2 instance details
#########################

resource "aws_instance" "my_instance" {
  ami                         = "ami-02167eae61967e403"  # ubuntu-server
  instance_type               = "t3.medium"
  key_name                    = aws_key_pair.my_key.key_name
  security_groups      = [aws_security_group.my_security_group.name]
  associate_public_ip_address = true
  root_block_device {
    volume_size           = 30
    volume_type           = "gp3"
  }

  tags = {
    Name = "ec2-using-terraform"
  }
}

