# チェックの基準: AWS Foundational Security Best Practices（AWSが勧める基本の設定）
resource "aws_securityhub_standards_subscription" "fsbp" {
  standards_arn = "arn:aws:securityhub:${var.region}::standards/aws-foundational-security-best-practices/v/1.0.0"

  # 記録が始まる前にチェックすると、正しい結果にならない
  depends_on = [
    aws_securityhub_account.main,
    aws_config_configuration_recorder_status.main,
  ]
}
