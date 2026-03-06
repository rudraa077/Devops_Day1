terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.32.0"
    }
  }
}

provider "aws" {
  # Configuration options
  region = "ap-south-1"
}

#--------------vpc----------------------------------------------
resource "aws_vpc" "mayuvpc" {
  cidr_block           = "171.0.0.0/16"
  enable_dns_hostnames = true
  tags = {
    Name = "Devops_VPC"
  }

}
#----------------------------------------------------------------------

#------------------subnet1-----------------------------------------------
resource "aws_subnet" "mayusubnet1" {
  vpc_id                  = aws_vpc.mayuvpc.id
  cidr_block              = "171.0.0.0/17"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "Devops_SUB1"
  }
}
#----------------------------------------------------------------------------

#------------------subnet2-----------------------------------------------
resource "aws_subnet" "mayusubnet2" {
  vpc_id                  = aws_vpc.mayuvpc.id
  cidr_block              = "171.0.128.0/18"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "Devops_SUB2"
  }
}
#----------------------------------------------------------------------------

#------------------subnet3-----------------------------------------------
resource "aws_subnet" "mayusubnet3" {
  vpc_id                  = aws_vpc.mayuvpc.id
  cidr_block              = "171.0.192.0/27"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "Devops_SUB3"
  }
}
#----------------------------------------------------------------------------

#------------------------IGW--------------------------------------------------
resource "aws_internet_gateway" "mayuIGW" {
  vpc_id = aws_vpc.mayuvpc.id
  tags = {
    Name = "Devops_IGW"
  }
}
#------------------------------------------------------------------------------

#-----------------------------------RT----------------------------------------------
resource "aws_route_table" "mayuRT" {
  vpc_id = aws_vpc.mayuvpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.mayuIGW.id
  }

  tags = {
    Name = "Devops_RT"
  }

}
#----------------------------------------------------------------------------------------

#--------------------------------RT-association1--------------------------------
resource "aws_route_table_association" "mayuasso1" {
  subnet_id      = aws_subnet.mayusubnet1.id
  route_table_id = aws_route_table.mayuRT.id
}
#---------------------------------------------------------------------------------------
#--------------------------------RT-association2--------------------------------
resource "aws_route_table_association" "mayuasso2" {
  subnet_id      = aws_subnet.mayusubnet2.id
  route_table_id = aws_route_table.mayuRT.id
}
#---------------------------------------------------------------------------------------
#--------------------------------RT-association3--------------------------------
resource "aws_route_table_association" "mayuasso3" {
  subnet_id      = aws_subnet.mayusubnet3.id
  route_table_id = aws_route_table.mayuRT.id
}
#---------------------------------------------------------------------------------------

#------------------------SecGRP-----------------------------------------------
resource "aws_security_group" "mayuSG" {
  name   = "Dvops_SG"
  vpc_id = aws_vpc.mayuvpc.id

  #inbound
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  #outbound
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

}
#-------------------------------------------------------------------------------

#==========================keypair============================================
resource "aws_key_pair" "mayu" {
    key_name = "mayu"
    public_key = file("mayu.pub")
  
}

#---------------------ec2------------------------------------------------------
resource "aws_instance" "mayuec2" {
  ami                    = "ami-09b041abcb4daa286"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.mayusubnet1.id
  vpc_security_group_ids = [aws_security_group.mayuSG.id]
  key_name               = aws_key_pair.mayu.id
  user_data              = file("web.sh")
  tags = {
    Name = "Devops_Instance"
  }
}
#--------------------------------------------------------------------------------------

output "public_ip" {
  value = aws_instance.mayuec2.public_ip
}