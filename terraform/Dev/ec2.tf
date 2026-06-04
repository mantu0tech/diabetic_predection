resource "aws_instance" "my_server" {
  region          = "us-east-1"  
  key_name        = "task"
  vpc_security_group_ids = ["sg-09d377b0dfb79d388"]
  instance_type   = "m7i-flex.large"
  ami             = "ami-091138d0f0d41ff90" #image id from the aws console
  iam_instance_profile = "ECR"
  root_block_device {
    volume_size = 25
    volume_type = "gp3"
  }
  tags = {
    Name = "demo_server"
  }

}
output "instance_public_ip" {
  description = "The public IP address of the EC2 instance"
  value       = aws_instance.my_server.public_ip
}