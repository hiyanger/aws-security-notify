variable "slack_team_id" {
  description = "SlackワークスペースのID（Tから始まる文字列）"
  type        = string

  validation {
    condition     = can(regex("^T[A-Z0-9]+$", var.slack_team_id))
    error_message = "ワークスペース名ではなく、Tで始まるIDを指定してください。"
  }
}

variable "slack_channel_id" {
  description = "通知先のSlackチャンネルのID（Cから始まる文字列）"
  type        = string

  validation {
    condition     = can(regex("^[CG][A-Z0-9]+$", var.slack_channel_id))
    error_message = "チャンネル名ではなく、CかGで始まるチャンネルIDを指定してください。"
  }
}

# Amazon Q Developer（旧AWS Chatbot）が使うロール
# 通知を届けるだけなので権限は付けない。SlackからAWSを操作することはできない
data "aws_iam_policy_document" "slack_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["chatbot.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "slack" {
  name               = "${var.name_prefix}-slack"
  assume_role_policy = data.aws_iam_policy_document.slack_assume.json
}

# SNSトピックとSlackチャンネルをつなぐ
resource "aws_chatbot_slack_channel_configuration" "findings" {
  configuration_name = "${var.name_prefix}-findings"
  slack_team_id      = var.slack_team_id
  slack_channel_id   = var.slack_channel_id
  iam_role_arn       = aws_iam_role.slack.arn
  sns_topic_arns     = [aws_sns_topic.findings.arn]

  # Slackからできる操作の上限。指定しないとAdministratorAccessになる
  guardrail_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
}
