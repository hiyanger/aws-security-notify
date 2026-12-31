# 通知を受け取って、つながっている相手に配る
resource "aws_sns_topic" "findings" {
  name = "${var.name_prefix}-findings"
}
