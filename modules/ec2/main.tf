resource "aws_instance" "app" {
  count                  = var.instance_count
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.private_subnet_ids[count.index % length(var.private_subnet_ids)]
  vpc_security_group_ids = [var.ec2_sg_id]

  user_data = <<-EOF
              #!/bin/bash
              echo "Hello from Terraform" > index.html
              nohup python3 -m http.server 80 &
              EOF

  tags = {
    Name = "app-instance-${count.index + 1}"
  }
}

resource "aws_lb_target_group_attachment" "app" {
  count            = var.instance_count
  target_group_arn = var.target_group_arn
  target_id        = aws_instance.app[count.index].id
  port             = 80
}
