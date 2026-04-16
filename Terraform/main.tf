terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "" # You AWS region
}

# Security group allowing PostgreSQL access
resource "aws_security_group" "fred_db_sg" {
  name        = "fred-db-sg"
  description = "Allow PostgreSQL access"

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "fred-job-market-db"
    Project = "fred-job-market"
  }
}

# RDS PostgreSQL instance
resource "aws_db_instance" "fred_db" {
  identifier     = "fred-job-market"
  engine         = "postgres"
  engine_version = "16.4"
  instance_class = "db.t3.micro" 

  allocated_storage = 20
  storage_type      = "gp2"

  db_name  = "fred"
  username = "bruin"
  password = "bruinpassword123"

  vpc_security_group_ids = [aws_security_group.fred_db_sg.id]
  publicly_accessible    = true
  skip_final_snapshot    = true

  tags = {
    Name    = "fred-job-market"
    Project = "fred-job-market"
  }
}

# S3 bucket for project data/backups
resource "aws_s3_bucket" "fred_data" {
  bucket = "" # Your s3_bucket name

  tags = {
    Name    = "fred-job-market-data"
    Project = "fred-job-market"
  }
}

# Output the RDS endpoint so we know where to connect
output "rds_endpoint" {
  value       = aws_db_instance.fred_db.endpoint
  description = "RDS PostgreSQL endpoint"
}

output "s3_bucket" {
  value       = aws_s3_bucket.fred_data.bucket
  description = "S3 bucket name"
}