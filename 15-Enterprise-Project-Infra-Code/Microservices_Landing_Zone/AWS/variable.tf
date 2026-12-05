# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "aws_region" {
  type    = string
  default = "us-east-1"
}

# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "project_name" {
  type    = string
  default = "microservices"
}

# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "environment" {
  type    = string
  default = "dev"
  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "environment में केवल dev, qa या prod होना चाहिए।"
  }
}

# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "vpc_cidr" {
  type    = string
  default = "10.50.0.0/16"
}

# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "availability_zones" {
  type    = list(string)
  default = []
}

# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "public_subnet_cidrs" {
  type    = list(string)
  default = ["10.50.0.0/24", "10.50.1.0/24"]
}

# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "private_subnet_cidrs" {
  type    = list(string)
  default = ["10.50.10.0/24", "10.50.11.0/24"]
}

# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "cluster_version" {
  type    = string
  default = "1.31"
}

# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "node_instance_type" {
  type    = string
  default = "t3.medium"
}

# विवरण: यह इनपुट मुख्य मॉड्यूल से उप-मॉड्यूल में आवश्यक मान भेजता है।
variable "node_desired_size" {
  type    = number
  default = 2
}
