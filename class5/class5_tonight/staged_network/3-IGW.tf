# Copy this to class5/ ONLY after the six subnets were validated.
# The gateway itself does NOT create Internet routing for subnets.
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.app1.id
  tags = {
    Name    = "app1_IG"
    Service = "application1"
    Owner   = "Luke"
    Planet  = "Mustafar"
  }
}
