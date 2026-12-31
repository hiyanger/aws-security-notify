# Inspector: ECRのイメージに含まれる脆弱性を調べる
resource "aws_inspector2_enabler" "ecr" {
  account_ids    = [local.account_id]
  resource_types = ["ECR"]
}

# 注意: リージョン内のすべてのECRリポジトリに効く設定
# push時だけ調べる。継続スキャンは、再スキャンのたびに費用がかかるため使わない
resource "aws_ecr_registry_scanning_configuration" "main" {
  scan_type = "ENHANCED"

  rule {
    scan_frequency = "SCAN_ON_PUSH"

    repository_filter {
      filter      = "*"
      filter_type = "WILDCARD"
    }
  }

  depends_on = [aws_inspector2_enabler.ecr]
}
