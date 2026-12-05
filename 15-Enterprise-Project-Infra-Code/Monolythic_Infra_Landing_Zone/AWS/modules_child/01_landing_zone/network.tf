# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-vpc"
  })
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-igw"
  })
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_subnet" "tier" {
  for_each = {
    for item in flatten([
      for tier, cidrs in local.subnet_tiers : [
        for index, cidr in cidrs : {
          key    = "${tier}-${index + 1}"
          tier   = tier
          cidr   = cidr
          az     = local.azs[index]
          public = tier == "ingress"
        }
      ]
    ]) : item.key => item
  }

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = each.value.public

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-${each.value.tier}-${each.value.az}"
    Tier = each.value.tier
  })
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_route_table" "ingress" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-ingress-rt"
  })
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_route" "ingress_default" {
  route_table_id         = aws_route_table.ingress.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_route_table_association" "ingress" {
  for_each = { for index, az in local.azs : az => index }

  subnet_id      = aws_subnet.tier["ingress-${each.value + 1}"].id
  route_table_id = aws_route_table.ingress.id
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_eip" "nat" {
  for_each = toset(local.nat_azs)

  domain = "vpc"

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-nat-eip-${each.key}"
  })
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_nat_gateway" "main" {
  for_each = toset(local.nat_azs)

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.tier["ingress-${index(local.azs, each.key) + 1}"].id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-nat-${each.key}"
  })

  depends_on = [aws_internet_gateway.main]
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_route_table" "application" {
  for_each = toset(local.azs)

  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-application-rt-${each.key}"
  })
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_route" "application_default" {
  for_each = toset(local.azs)

  route_table_id         = aws_route_table.application[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main[var.nat_gateway_mode == "single" ? local.nat_azs[0] : each.key].id
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_route_table_association" "application" {
  for_each = { for index, az in local.azs : az => index }

  subnet_id      = aws_subnet.tier["application-${each.value + 1}"].id
  route_table_id = aws_route_table.application[each.key].id
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_route_table" "isolated" {
  for_each = toset(["database", "management"])

  vpc_id = aws_vpc.main.id

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-${each.key}-isolated-rt"
  })
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_route_table_association" "isolated" {
  for_each = {
    for item in flatten([
      for tier in ["database", "management"] : [
        for index, az in local.azs : {
          key   = "${tier}-${index + 1}"
          tier  = tier
          index = index
          az    = az
        }
      ]
    ]) : item.key => item
  }

  subnet_id      = aws_subnet.tier[each.key].id
  route_table_id = aws_route_table.isolated[each.value.tier].id
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.load_balancer.id
  description       = "HTTP, redirected to HTTPS."
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.load_balancer.id
  description       = "Internet HTTPS ingress."
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_vpc_security_group_egress_rule" "alb_to_application" {
  security_group_id            = aws_security_group.load_balancer.id
  description                  = "Forward application HTTP to the private target group."
  referenced_security_group_id = aws_security_group.application.id
  from_port                    = 80
  ip_protocol                  = "tcp"
  to_port                      = 80
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_vpc_security_group_ingress_rule" "application_from_alb" {
  security_group_id            = aws_security_group.application.id
  description                  = "Only the ALB may reach nginx."
  referenced_security_group_id = aws_security_group.load_balancer.id
  from_port                    = 80
  ip_protocol                  = "tcp"
  to_port                      = 80
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "aws_vpc_security_group_egress_rule" "application_https" {
  security_group_id = aws_security_group.application.id
  description       = "HTTPS-only outbound for package repositories, SSM, and monitoring APIs."
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}
