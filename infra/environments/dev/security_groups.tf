resource "aws_security_group" "alb" {
  name        = "dev-alb-sg"
  description = "Allow HTTPS from users and forward traffic to streamlit"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name        = "dev-alb-sg"
    Environment = var.environment_name
  }
}

resource "aws_security_group" "ui" {
  name        = "dev-ui-sg"
  description = "Allow Streamlit traffic from the ALB"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name        = "dev-ui-sg"
    Environment = var.environment_name
  }
}

resource "aws_security_group" "api" {
  name        = "dev-api-sg"
  description = "Allow FastAPI traffic from Streamlit"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name        = "dev-api-sg"
    Environment = var.environment_name
  }
}

# INCOMING CALL FROM USER
resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "HTTPS from users"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_ui" {
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.ui.id
  from_port                    = 8501
  to_port                      = 8501
  ip_protocol                  = "tcp"
  description                  = "Forward ALB traffic and health checks to Streamlit"
}

resource "aws_vpc_security_group_ingress_rule" "ui_from_alb" {
  security_group_id            = aws_security_group.ui.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 8501
  to_port                      = 8501
  ip_protocol                  = "tcp"
  description                  = "Streamlit traffic from ALB only"
}

resource "aws_vpc_security_group_egress_rule" "ui_to_api" {
  security_group_id            = aws_security_group.ui.id
  referenced_security_group_id = aws_security_group.api.id
  from_port                    = 8000
  to_port                      = 8000
  ip_protocol                  = "tcp"
  description                  = "Streamlit to FastAPI"
}

resource "aws_vpc_security_group_egress_rule" "ui_https" {
  security_group_id = aws_security_group.ui.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "Outbound HTTPS for ECS image pulls and logs"
}

resource "aws_vpc_security_group_ingress_rule" "api_from_ui" {
  security_group_id            = aws_security_group.api.id
  referenced_security_group_id = aws_security_group.ui.id
  from_port                    = 8000
  to_port                      = 8000
  ip_protocol                  = "tcp"
  description                  = "FastAPI traffic from Streamlit only"
}

resource "aws_vpc_security_group_egress_rule" "api_to_qdrant" {
  security_group_id = aws_security_group.api.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 6333
  to_port           = 6333
  ip_protocol       = "tcp"
  description       = "Outbound Qdrant Cloud HTTP API"
}

resource "aws_vpc_security_group_egress_rule" "api_https" {
  security_group_id = aws_security_group.api.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "Outbound HTTPS for ECS, logs, and external APIs"
}