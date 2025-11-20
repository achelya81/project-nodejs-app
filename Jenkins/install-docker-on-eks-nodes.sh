#!/bin/bash
# WARNING: This is NOT recommended for production
# This script installs Docker on EKS nodes (which use containerd by default)
# Better approach: Use Kaniko instead

# Run this on each EKS worker node via SSH or user-data

# Install Docker
sudo yum update -y
sudo yum install -y docker
sudo systemctl start docker
sudo systemctl enable docker

# Add ec2-user to docker group (if using Amazon Linux)
sudo usermod -a -G docker ec2-user

# Verify
sudo systemctl status docker
ls -la /var/run/docker.sock
