# Security Hub CSPM: 設定チェックを行い、GuardDutyとInspectorの検知も1か所に集める
# 統合版の Security Hub（aws_securityhub_account_v2）は別のサービスで、ここでは使わない
resource "aws_securityhub_account" "main" {
  # 使う基準は security_hub_standards.tf で1つだけ指定する
  enable_default_standards = false

  # 同じチェックが複数の基準に含まれていても、検知を1件にまとめる
  control_finding_generator = "SECURITY_CONTROL"
}
