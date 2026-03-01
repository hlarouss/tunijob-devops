output "instance_public_ip" {
  description = "Public IP of the EC2 instance — used by Ansible inventory"
  value       = aws_instance.tunijob.public_ip
}

output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.tunijob.id
}

output "ssh_command" {
  description = "Ready-to-use SSH command"
  value       = "ssh -i ~/.ssh/id_rsa ubuntu@${aws_instance.tunijob.public_ip}"
}
