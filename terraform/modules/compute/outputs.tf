output "alb_dns_name" { value = aws_lb.main.dns_name }
output "asg_name" { value = aws_autoscaling_group.backend.name }
output "redis_endpoint" { value = aws_elasticache_cluster.redis.cache_nodes[0].address }
output "backend_sg_id" { value = aws_security_group.backend.id }

output "scale_up_arn" { value = aws_autoscaling_policy.scale_up.arn }
output "scale_down_arn" { value = aws_autoscaling_policy.scale_down.arn }
