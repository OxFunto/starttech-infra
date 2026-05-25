variable "project_name" {}
variable "vpc_id" {}
variable "public_subnet_ids" { type = list(string) }
variable "private_subnet_ids" { type = list(string) }
variable "your_ip" {}
variable "ami_id" {}
variable "instance_type" {}
variable "key_name" {}
variable "docker_image" {}
variable "mongodb_uri" {}
variable "redis_url" {}
variable "cloudfront_domain" { default = "" }
