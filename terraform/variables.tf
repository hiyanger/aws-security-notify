variable "region" {
  description = "リソースを作るリージョン"
  type        = string
  default     = "ap-northeast-1"
}

variable "name_prefix" {
  description = "全リソース名の先頭に付ける名前"
  type        = string
  default     = "security-notify"
}

variable "create_config_service_linked_role" {
  description = "Config用のサービスリンクロールを作るか。アカウントに既にある場合は false にする"
  type        = bool
  default     = true
}
