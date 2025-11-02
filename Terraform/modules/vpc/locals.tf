locals {
  # Auto-generate subnet CIDRs based on az_count
  # Public subnets: 10.0.1.0/24, 10.0.2.0/24, etc.
  # Private subnets: 10.0.11.0/24, 10.0.12.0/24, etc.
  public_subnet_cidrs = [
    for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, i + 1)
  ]

  private_subnet_cidrs = [
    for i in range(var.az_count) : cidrsubnet(var.vpc_cidr, 8, i + 10)
  ]

  # Use provided AZs or automatically select first az_count from available zones
  availability_zones = length(var.availability_zones) > 0 ? slice(var.availability_zones, 0, var.az_count) : slice(data.aws_availability_zones.available.names, 0, var.az_count)

  # Port descriptions mapping
  port_descriptions = {
    20    = "FTP Data"
    21    = "FTP Control"
    22    = "SSH"
    23    = "Telnet"
    25    = "SMTP"
    53    = "DNS"
    80    = "HTTP"
    110   = "POP3"
    143   = "IMAP"
    443   = "HTTPS"
    465   = "SMTPS"
    587   = "SMTP Submission"
    993   = "IMAPS"
    995   = "POP3S"
    3306  = "MySQL"
    3389  = "RDP"
    5432  = "PostgreSQL"
    6379  = "Redis"
    8080  = "HTTP Alt"
    8443  = "HTTPS Alt"
    27017 = "MongoDB"
  }

  # Transform simple port list into full configuration
  ingress_ports_config = [
    for port in var.allowed_ingress_ports : {
      port        = port
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = lookup(local.port_descriptions, port, "Port ${port}")
    }
  ]
}
