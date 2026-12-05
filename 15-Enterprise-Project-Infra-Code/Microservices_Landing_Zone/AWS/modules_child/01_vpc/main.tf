# विवरण: यह संसाधन दो उपलब्धता क्षेत्रों में Kubernetes network बनाता है।
# विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर सुरक्षित व्यवस्था देता है।
data "aws_availability_zones" "available" {
  state = "available"
}

# विवरण: यह reusable नाम और टैग को सरलता से बनाता है।
locals {
  azs = length(var.availability_zones) > 0 ? var.availability_zones : slice(data.aws_availability_zones.available.names, 0, 2)
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = merge(var.common_tags, { Name = "${var.name_prefix}-vpc" })
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = merge(var.common_tags, { Name = "${var.name_prefix}-igw" })
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_subnet" "public" {
  for_each = {
    "0" = 0
    "1" = 1
  }
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.public_subnet_cidrs[tonumber(each.value)]
  availability_zone       = local.azs[tonumber(each.value)]
  map_public_ip_on_launch = false
  tags = merge(var.common_tags, {
    Name                     = "${var.name_prefix}-public-${tonumber(each.value) + 1}"
    "kubernetes.io/role/elb" = "1"
  })
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_subnet" "private" {
  for_each = {
    "0" = 0
    "1" = 1
  }
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.private_subnet_cidrs[tonumber(each.value)]
  availability_zone = local.azs[tonumber(each.value)]
  tags = merge(var.common_tags, {
    Name                              = "${var.name_prefix}-private-${tonumber(each.value) + 1}"
    "kubernetes.io/role/internal-elb" = "1"
  })
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_eip" "nat" {
  domain = "vpc"
  tags   = merge(var.common_tags, { Name = "${var.name_prefix}-nat-eip" })
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_nat_gateway" "this" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public["0"].id
  depends_on    = [aws_internet_gateway.this]
  tags          = merge(var.common_tags, { Name = "${var.name_prefix}-nat" })
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }
  tags = merge(var.common_tags, { Name = "${var.name_prefix}-public-rt" })
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.this.id
  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.this.id
  }
  tags = merge(var.common_tags, { Name = "${var.name_prefix}-private-rt" })
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "aws_route_table_association" "private" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}
