# विवरण: यह सेटअप इंफ्रास्ट्रक्चर साधन के संस्करण, क्लाउड क्लाउड सेवा और राज्य भंडारण की संगतता तय करता है।
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0, < 8.0"
    }
  }
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_compute_security_policy" "waf" {
  name        = "${var.name_prefix}-waf"
  project     = var.project_id
  type        = "CLOUD_ARMOR"
  description = "Cloud Armor policy with preconfigured OWASP protections for the public application."

  rule {
    action      = "deny(403)"
    priority    = 1000
    description = "Block OWASP SQL injection signatures."

    match {
      expr {
        expression = "evaluatePreconfiguredWaf('sqli-v33-stable')"
      }
    }
  }

  rule {
    action      = "deny(403)"
    priority    = 1100
    description = "Block OWASP cross-site scripting signatures."

    match {
      expr {
        expression = "evaluatePreconfiguredWaf('xss-v33-stable')"
      }
    }
  }

  rule {
    action      = "deny(403)"
    priority    = 1200
    description = "Block OWASP local file inclusion signatures."

    match {
      expr {
        expression = "evaluatePreconfiguredWaf('lfi-v33-stable')"
      }
    }
  }

  rule {
    action      = "allow"
    priority    = 2147483647
    description = "Default allow after managed WAF rules."

    match {
      versioned_expr = "SRC_IPS_V1"

      config {
        src_ip_ranges = ["*"]
      }
    }
  }
}
