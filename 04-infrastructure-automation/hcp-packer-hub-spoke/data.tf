# spoke1 data source

data "aws_availability_zones" "spoke1_available" {
  provider = aws.spoke1
  state = "available"
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

data "aws_caller_identity" "spoke1_account_id" {
  provider = aws.spoke1
}

# spoke2 data source

data "aws_availability_zones" "spoke2_available" {
  provider = aws.spoke2
  state = "available"
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}


data "aws_caller_identity" "spoke2_account_id" {
  provider = aws.spoke2
}

#log data source

data "aws_availability_zones" "log_available" {
  provider = aws.log_center
  state = "available"
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }
}

data "aws_caller_identity" "log_account_id" {
  provider = aws.log_center
}

data "aws_region" "log_current" {
  provider = aws.log_center
}