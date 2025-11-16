# Configures the AWS provider to build in the Mumbai region
provider "aws" {
  region = "ap-south-1"
}

# Finds the latest Ubuntu 22.04 LTS Amazon Machine Image (AMI)
data "aws_ami" "ubuntu" {
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  owners = ["099720109477"] # Canonical's official AWS account ID
}

# Uploads your local public SSH key to AWS for secure access
resource "aws_key_pair" "devops_key" {
  key_name   = "chat-app-key"
  public_key = file("C:/Users/Dell/.ssh/devops-key.pub")# Assumes default key name
}

# Defines firewall rules for your servers
resource "aws_security_group" "chat_app_sg" {
  name        = "chat-app-sg"
  description = "Allows SSH, HTTP, Jenkins, and Chat App ports"

  # Allows SSH access from anywhere
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  # Allows standard web traffic for the chat app and Nagios
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  # Allows access to the Jenkins web UI
  ingress {
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  # Allows access for the real-time chat server (e.g., WebSocket port)
  ingress {
    from_port   = 3000 # Example port for a Node.js chat app
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  # Allows all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Defines the main DevOps Controller server
resource "aws_instance" "devops_controller" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro" # Free tier
  key_name      = aws_key_pair.devops_key.key_name
  security_groups = [aws_security_group.chat_app_sg.name]
  tags = { Name = "ChatApp-DevOps-Controller" }
}

# Defines the server that will run the chat application
resource "aws_instance" "app_node" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"
  key_name      = aws_key_pair.devops_key.key_name
  security_groups = [aws_security_group.chat_app_sg.name]
  tags = { Name = "ChatApp-App-Node" }
}

# Defines the server for Nagios monitoring
resource "aws_instance" "nagios_node" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"
  key_name      = aws_key_pair.devops_key.key_name
  security_groups = [aws_security_group.chat_app_sg.name]
  tags = { Name = "ChatApp-Nagios-Node" }
}