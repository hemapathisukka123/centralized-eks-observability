resource "aws_security_group" "otel" {
  name_prefix = "${var.name}-otel-"
  vpc_id      = var.vpc_id

  ingress {
    description = "OTLP gRPC trusted CIDRs"
    from_port   = 4317
    to_port     = 4317
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidrs
  }

  ingress {
    description = "OTLP HTTP trusted CIDRs"
    from_port   = 4318
    to_port     = 4318
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidrs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
