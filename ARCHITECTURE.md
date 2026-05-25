StartTech System Architecture

--> The Overview

The StartTech application is a full-stack todo application deployed on AWS using a modern cloud-native architecture. All infrastructure is managed with Terraform and deployed automatically via GitHub Actions CI/CD pipelines.

--> Architecture Diagram

Internet
│
├──────────────────────────────┐
│                              │
▼                              ▼
CloudFront CDN              Application Load Balancer
│                              │
▼                              ▼
S3 Bucket                  Auto Scaling Group
(React Frontend)           (EC2 Instances)
│
┌──────────────┼──────────────┐
│              │              │
▼              ▼              ▼
Go Backend     ElastiCache     MongoDB Atlas
Application      Redis         (Database)
(Docker)      (Cache)
│
▼
CloudWatch
(Logging)

--> Components

# Frontend
- React application built with Vite and TypeScript
- Hosted on Amazon S3 as a static website
- Delivered globally via CloudFront CDN
- Automatic cache invalidation on every deployment

# Backend
- Golang REST API using the Gin framework
- Runs as a Docker container on EC2 instances
- Deployed behind an Application Load Balancer
- Auto Scaling Group manages between 1 and 4 instances
- Health checks on /health endpoint

# Database
- MongoDB Atlas free tier cluster
- Managed cloud database service
- Connected via secure SRV connection string

# Cache
- Amazon ElastiCache Redis cluster
- Used for session management and application caching
- Deployed in private subnets

# Networking
- Custom VPC with CIDR 10.0.0.0/16
- 2 public subnets across 2 availability zones
- 2 private subnets across 2 availability zones
- NAT Gateway for outbound traffic from private subnets
- Internet Gateway for public subnet access

# Security
- ALB Security Group: allows inbound 80 and 443 from anywhere
- Backend Security Group: allows inbound 8080 only from ALB
- Redis Security Group: allows inbound 6379 only from backend
- IAM role with least-privilege CloudWatch and SSM access

# Monitoring
- CloudWatch Log Groups for backend and frontend logs
- CloudWatch Alarms for CPU scale up above 70% and scale down below 20%
- CloudWatch Dashboard for real-time metrics

--> CI/CD Pipeline

# Infrastructure Pipeline (starttech-infra)
- Triggers on push to main branch when terraform files change
- Runs terraform init, validate, plan, and apply
- Uses GitHub Secrets for AWS credentials

# Frontend Pipeline (starttech-application)
- Triggers on push to main branch when Client folder changes
- Installs dependencies, runs tests, builds React app
- Syncs build files to S3 and invalidates CloudFront cache

# Backend Pipeline (starttech-application)
- Triggers on push to main branch when Server folder changes
- Runs Go tests and security scanning
- Builds and pushes multi-platform Docker image to Docker Hub
- Triggers rolling update on Auto Scaling Group
- Runs smoke test against ALB health endpoint

