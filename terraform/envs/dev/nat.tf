resource "aws_eip" "nat" {
  domain = "vpc"
}

resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.nat.id
  subnet_id     = "subnet-0dcb7efa4d6ce8c40"
}

resource "aws_route_table" "private_nodes" {
  vpc_id = "vpc-009243d4c884d67e1"

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }
}

resource "aws_route_table_association" "node_a" {
  subnet_id      = "subnet-0352b27aadb3b4b16"
  route_table_id = aws_route_table.private_nodes.id
}

resource "aws_route_table_association" "node_b" {
  subnet_id      = "subnet-00d56ce0e8e2563a4"
  route_table_id = aws_route_table.private_nodes.id
}
