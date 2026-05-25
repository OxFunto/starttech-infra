variable "aws_region" { default = "us-east-1" }
variable "project_name" { default = "starttech" }
variable "environment" { default = "prod" }
variable "vpc_cidr" { default = "10.0.0.0/16" }
variable "public_subnet_cidrs" { default = ["10.0.1.0/24", "10.0.2.0/24"] }
variable "private_subnet_cidrs" { default = ["10.0.3.0/24", "10.0.4.0/24"] }
variable "availability_zones" { default = ["us-east-1a", "us-east-1b"] }
variable "your_ip" {}
variable "ami_id" { default = "ami-0e10497160c48e829" }
variable "instance_type" { default = "t3.micro" }
variable "key_name" {}
variable "docker_image" {}
variable "mongodb_uri" {}
