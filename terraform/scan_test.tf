# 脆弱性スキャンの確認用リポジトリ。不要なら、このファイルごと消してよい
resource "aws_ecr_repository" "scan_test" {
  name = "${var.name_prefix}-scan-test"

  # イメージが残っていても terraform destroy で消せるようにする
  force_delete = true
}

output "scan_test_repository_url" {
  description = "確認用イメージのpush先"
  value       = aws_ecr_repository.scan_test.repository_url
}
