terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"  # Replace with your S3 bucket
    key            = "task1/terraform.tfstate"
    region         = "ap-southeast-2"
    dynamodb_table = "your-terraform-state-lock"    # Replace with your DynamoDB table
    encrypt        = true
  }
}
