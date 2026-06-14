output "vpc_id" {
  description = "作成したVPCのIDです。"
  value       = aws_vpc.this.id
}

output "public_subnet_id" {
  description = "作成したパブリックサブネットのIDです。"
  value       = aws_subnet.public.id
}

output "public_subnet_availability_zone" {
  description = "パブリックサブネットを作成したアベイラビリティゾーンです。"
  value       = aws_subnet.public.availability_zone
}

output "web_instance_id" {
  description = "作成したEC2インスタンスのIDです。"
  value       = aws_instance.web.id
}

output "web_public_ip" {
  description = "EC2インスタンスのパブリックIPアドレスです。"
  value       = aws_instance.web.public_ip
}

output "website_url" {
  description = "ブラウザで確認するためのURLです。"
  value       = "http://${aws_instance.web.public_ip}"
}

output "ssm_start_session_command" {
  description = "SSM Session ManagerでEC2へ接続するためのAWS CLIコマンドです。"
  value       = "aws ssm start-session --target ${aws_instance.web.id} --region ${var.aws_region}"
}
