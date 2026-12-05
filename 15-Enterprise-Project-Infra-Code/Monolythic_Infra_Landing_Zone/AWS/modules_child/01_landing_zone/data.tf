# विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर आगे के संसाधनों को उपलब्ध करता है।
data "aws_caller_identity" "current" {}

# विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर आगे के संसाधनों को उपलब्ध करता है।
data "aws_region" "current" {}

# विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर आगे के संसाधनों को उपलब्ध करता है।
data "aws_partition" "current" {}

# विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर आगे के संसाधनों को उपलब्ध करता है।
data "aws_availability_zones" "available" {
  state = "available"
}

# विवरण: यह मौजूदा क्लाउड जानकारी पढ़कर आगे के संसाधनों को उपलब्ध करता है।
data "aws_ssm_parameter" "amazon_linux_2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}
