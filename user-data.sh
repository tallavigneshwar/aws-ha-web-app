#!/bin/bash
dnf install -y httpd
systemctl enable --now httpd
echo "Healthy from $(hostname)" > /var/www/html/index.html
