resource "aws_dynamodb_table" "tf_locks" {
  name         = "final-tf-locks"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  server_side_encryption {
    enabled = true
  }

  tags = {
    Name    = "final-tf-locks"
    Project = "final"
  }
}
