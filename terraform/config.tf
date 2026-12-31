# AWS Config: リソースの設定を記録する。Security Hub CSPMの設定チェックが、この記録を使う

# サービスリンクロール: AWSが権限を決めている、Config専用のロール
# 別のロールを使うと、Security Hub CSPMのConfig.1（CRITICAL）が違反になる
resource "aws_iam_service_linked_role" "config" {
  count = var.create_config_service_linked_role ? 1 : 0

  aws_service_name = "config.amazonaws.com"
}

resource "aws_config_configuration_recorder" "main" {
  name     = var.name_prefix
  role_arn = "arn:aws:iam::${local.account_id}:role/aws-service-role/config.amazonaws.com/AWSServiceRoleForConfig"

  recording_group {
    all_supported = false

    # 設定チェックには不要で、記録すると費用だけが増える種類を外す
    exclusion_by_resource_types {
      resource_types = ["AWS::Config::ResourceCompliance"]
    }

    recording_strategy {
      use_only = "EXCLUSION_BY_RESOURCE_TYPES"
    }
  }

  recording_mode {
    recording_frequency = "CONTINUOUS"
  }

  depends_on = [aws_iam_service_linked_role.config]
}

# 配信チャネル: 記録の保存先。これがないと記録を開始できない
resource "aws_config_delivery_channel" "main" {
  name           = var.name_prefix
  s3_bucket_name = aws_s3_bucket.config.bucket

  depends_on = [
    aws_config_configuration_recorder.main,
    aws_s3_bucket_policy.config,
  ]
}

# レコーダーは作っただけでは動かない。ここで記録を開始する
resource "aws_config_configuration_recorder_status" "main" {
  name       = aws_config_configuration_recorder.main.name
  is_enabled = true

  depends_on = [aws_config_delivery_channel.main]
}
