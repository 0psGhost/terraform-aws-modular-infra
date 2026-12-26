#!/bin/bash
sudo yum update -y
sudo yum install nginx mariadb105 -y
sudo systemctl start nginx
sudo systemctl enable nginx