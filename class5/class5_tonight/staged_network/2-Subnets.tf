# Copy this to class5/ only when the runbook reaches the SUBNETS step.
# This is the same simple six-subnet design as the existing class5 repo.
# In AWS, three AZs within eu-west-1 must be enabled for the account.

resource "aws_subnet" "public-eu-west-1a" {
  vpc_id                  = aws_vpc.app1.id
  cidr_block              = "10.32.1.0/24"
  availability_zone       = "eu-west-1a"
  map_public_ip_on_launch = true
  tags = { Name = "public-eu-west-1a", Service = "application1", Owner = "Luke", Planet = "Mustafar" }
}
resource "aws_subnet" "public-eu-west-1b" {
  vpc_id                  = aws_vpc.app1.id
  cidr_block              = "10.32.2.0/24"
  availability_zone       = "eu-west-1b"
  map_public_ip_on_launch = true
  tags = { Name = "public-eu-west-1b", Service = "application1", Owner = "Luke", Planet = "Mustafar" }
}
resource "aws_subnet" "public-eu-west-1c" {
  vpc_id                  = aws_vpc.app1.id
  cidr_block              = "10.32.3.0/24"
  availability_zone       = "eu-west-1c"
  map_public_ip_on_launch = true
  tags = { Name = "public-eu-west-1c", Service = "application1", Owner = "Luke", Planet = "Mustafar" }
}
resource "aws_subnet" "private-eu-west-1a" {
  vpc_id            = aws_vpc.app1.id
  cidr_block        = "10.32.11.0/24"
  availability_zone = "eu-west-1a"
  tags = { Name = "private-eu-west-1a", Service = "application1", Owner = "Luke", Planet = "Mustafar" }
}
resource "aws_subnet" "private-eu-west-1b" {
  vpc_id            = aws_vpc.app1.id
  cidr_block        = "10.32.12.0/24"
  availability_zone = "eu-west-1b"
  tags = { Name = "private-eu-west-1b", Service = "application1", Owner = "Luke", Planet = "Mustafar" }
}
resource "aws_subnet" "private-eu-west-1c" {
  vpc_id            = aws_vpc.app1.id
  cidr_block        = "10.32.13.0/24"
  availability_zone = "eu-west-1c"
  tags = { Name = "private-eu-west-1c", Service = "application1", Owner = "Luke", Planet = "Mustafar" }
}
