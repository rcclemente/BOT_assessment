terraform {
  backend "s3" {
    bucket         = "your-terraform-state-bucket"  # Replace with your S3 bucket
    key            = "task2/terraform.tfstate"
    region         = "ap-southeast-2"               # Replace with your region
    dynamodb_table = "your-terraform-state-lock"   # Replace with your DynamoDB table
    encrypt        = true
  }
}

