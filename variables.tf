variable "aws_region" {
  description = "FreeプランのAWSリソースを作成するリージョンです。"
  type        = string
  default     = "ap-northeast-1"
}

variable "project_name" {
  description = "リソース名やタグに使用するプロジェクト名です。"
  type        = string
  default     = "terraform-web-pack-free"
}

variable "vpc_cidr" {
  description = "VPCで使用するCIDRブロックです。"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "パブリックサブネットで使用するCIDRブロックです。"
  type        = string
  default     = "10.0.1.0/24"
}

variable "instance_type" {
  description = "FreeプランのWebサーバーで使用するEC2インスタンスタイプです。"
  type        = string
  default     = "t3.micro"
}
