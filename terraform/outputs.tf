output "alb_dns_name" { value = module.compute.alb_dns_name }
output "cloudfront_domain" { value = module.storage.cloudfront_domain }
output "cloudfront_id" { value = module.storage.cloudfront_id }
output "s3_bucket_name" { value = module.storage.bucket_name }
output "redis_endpoint" { value = module.compute.redis_endpoint }
