locals {
  event_pattern = jsonencode({
    source        = ["aws.securityhub"]
    "detail-type" = ["Security Hub Findings - Imported"]
    detail = {
      findings = {
        # 未対応（NEW）で、有効な検知だけ
        RecordState = ["ACTIVE"]
        Workflow    = { Status = ["NEW"] }

        # 次のどれかに当てはまるもの
        "$or" = [
          {
            # GuardDuty: 重要度4.0以上（Medium、High、Critical）
            ProductArn = [{ suffix = ":product/aws/guardduty" }]
            Severity   = { Label = ["MEDIUM", "HIGH", "CRITICAL"] }
          },
          {
            # Inspector: CRITICALだけ
            ProductArn = [{ suffix = ":product/aws/inspector" }]
            Severity   = { Label = ["CRITICAL"] }
          },
          {
            # Security Hub CSPMの設定チェック: 違反（FAILED）のHIGHとCRITICAL
            ProductArn = [{ suffix = ":product/aws/securityhub" }]
            Compliance = { Status = ["FAILED"] }
            Severity   = { Label = ["HIGH", "CRITICAL"] }
          },
        ]
      }
    }
  })
}

resource "aws_cloudwatch_event_rule" "findings" {
  name          = "${var.name_prefix}-findings"
  description   = "Security Hub CSPMに届いた検知のうち、通知するものを選ぶ"
  event_pattern = local.event_pattern
}

resource "aws_cloudwatch_event_target" "sns" {
  rule = aws_cloudwatch_event_rule.findings.name
  arn  = aws_sns_topic.findings.arn
}

# このルールからだけ、トピックに送れるようにする
data "aws_iam_policy_document" "findings_topic" {
  statement {
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.findings.arn]

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_cloudwatch_event_rule.findings.arn]
    }
  }
}

resource "aws_sns_topic_policy" "findings" {
  arn    = aws_sns_topic.findings.arn
  policy = data.aws_iam_policy_document.findings_topic.json
}

output "event_pattern" {
  description = "通知条件。aws events test-event-pattern での確認に使う"
  value       = local.event_pattern
}
