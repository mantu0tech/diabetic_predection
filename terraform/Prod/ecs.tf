resource "aws_ecs_cluster" "main" {
  name = "diabetes-production"
  setting {
    name  = "containerInsights"
    value = "enabled"
  }
  tags = { Project = "diabetes-mlops", Env = "prod" }
}

resource "aws_cloudwatch_log_group" "ml" {
  name              = "/ecs/diabetes-ml-api"
  retention_in_days = 30
}

resource "aws_ecs_task_definition" "ml" {
  family                   = "diabetes-ml-api"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "2048"     # 0.5 vCPU
  memory                   = "4096"    # 1 GB — enough for sklearn model
  execution_role_arn       = aws_iam_role.ecs_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_role.arn

  container_definitions = jsonencode([{
    name      = "diabetes-ml-api"
    image     = "${var.repo}:${var.image_tag}"
    essential = true
    portMappings = [{ containerPort = 8501, protocol = "tcp" }]
    environment = [
      { name = "ENV",        value = "production" },
      { name = "LOG_LEVEL",  value = "INFO" }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"         = "/ecs/diabetes-ml-api"
        "awslogs-region"        = "us-east-1"
        "awslogs-stream-prefix" = "ecs"
      }
    }
    healthCheck = {
      command     = ["CMD-SHELL","curl -f http://localhost:8501/health || exit 1"]
      interval    = 30
      timeout     = 10
      retries     = 3
      startPeriod = 60
    }
  }])
}


resource "aws_ecs_service" "ml_svc" {
  name            = "diabetes-ml-api"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.ml.arn
  desired_count   = 2    # 2 replicas for HA
  launch_type     = "FARGATE"

  network_configuration {
  subnets = module.vpc.public_subnets

  security_groups = [aws_security_group.main.id]

  assign_public_ip = true
}

  load_balancer {
    target_group_arn = aws_lb_target_group.ml_api.arn
    container_name   = "diabetes-ml-api"
    container_port   = 8501
  }

  deployment_circuit_breaker {
    enable   = true     # auto-rollback if new deployment fails health checks
    rollback = true
  }

   depends_on = [aws_lb_listener.http]
}

