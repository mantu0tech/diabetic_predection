resource "aws_lb" "ml_alb" {
  name               = "diabetes-ml-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [aws_security_group.main.id]
  subnets          = module.vpc.public_subnets
}

resource "aws_lb_target_group" "ml_api" {
  name        = "diabetes-ml-api"
  port        = 8501
  protocol    = "HTTP"
  vpc_id      = module.vpc.vpc_id
  target_type = "ip"

  health_check {
    path                = "/health"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.ml_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ml_api.arn
  }
}