terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

module "networking" {
  source               = "./modules/networking"
  project_name         = var.project_name
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
}

module "storage" {
  source       = "./modules/storage"
  project_name = var.project_name
  environment  = var.environment
}

module "compute" {
  source             = "./modules/compute"
  project_name       = var.project_name
  vpc_id             = module.networking.vpc_id
  public_subnet_ids  = module.networking.public_subnet_ids
  private_subnet_ids = module.networking.private_subnet_ids
  your_ip            = var.your_ip
  ami_id             = var.ami_id
  instance_type      = var.instance_type
  key_name           = var.key_name
  docker_image       = var.docker_image
  mongodb_uri        = var.mongodb_uri
  redis_url          = "redis://${module.compute.redis_endpoint}:6379"
}

module "monitoring" {
  source         = "./modules/monitoring"
  project_name   = var.project_name
  asg_name       = module.compute.asg_name
  scale_up_arn   = module.compute.scale_up_arn
  scale_down_arn = module.compute.scale_down_arn
  aws_region     = var.aws_region
}
