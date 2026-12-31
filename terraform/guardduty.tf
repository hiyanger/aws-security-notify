# GuardDuty: APIの操作履歴や通信の記録から、不審な動きを見つける
# 同じリージョンでSecurity Hub CSPMが有効なら、検知は自動で送られる
resource "aws_guardduty_detector" "main" {
  enable = true
}
