# यह भूमिका चुने हुए मॉडल और तय चलाने वाली पहचान को ही पहुँच देती है।
data "aws_iam_policy_document" "trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "AWS"
      identifiers = [var.trusted_runtime_role_arn]
    }
  }
}

resource "aws_iam_role" "runtime" {
  name                 = "${var.name}-agent-runtime"
  assume_role_policy   = data.aws_iam_policy_document.trust.json
  max_session_duration = 3600
  tags                 = var.tags
}

data "aws_iam_policy_document" "model" {
  statement {
    effect    = "Allow"
    actions   = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream"]
    resources = [var.model_arn]
  }
}

resource "aws_iam_role_policy" "model" {
  name   = "invoke-selected-model"
  role   = aws_iam_role.runtime.id
  policy = data.aws_iam_policy_document.model.json
}
