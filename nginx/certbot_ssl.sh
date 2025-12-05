#!/bin/bash

# Script to generate free SSL certificate using Certbot
# Usage: ./certbot_ssl.sh [domain]
# Default domain: iso.aiviet.qzz.io

# Set default domain
DEFAULT_DOMAIN="iso.aiviet.qzz.io"
DOMAIN="${1:-$DEFAULT_DOMAIN}"

# Email for SSL certificate notifications (change this to your email)
EMAIL="admin@${DOMAIN}"

echo "=========================================="
echo "Certbot SSL Certificate Installation"
echo "=========================================="
echo "Domain: $DOMAIN"
echo "Email: $EMAIL"
echo "=========================================="

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root or with sudo"
    exit 1
fi

# Install Certbot if not already installed
echo "Checking for Certbot installation..."
if ! command -v certbot &> /dev/null; then
    echo "Certbot not found. Installing Certbot..."
    
    # Detect OS and install accordingly
    if [ -f /etc/debian_version ]; then
        # Debian/Ubuntu
        apt-get update
        apt-get install -y certbot python3-certbot-nginx
    elif [ -f /etc/redhat-release ]; then
        # RHEL/CentOS
        yum install -y epel-release
        yum install -y certbot python3-certbot-nginx
    else
        echo "Unsupported OS. Please install Certbot manually."
        exit 1
    fi
else
    echo "Certbot is already installed."
fi

# Check if nginx is installed
if ! command -v nginx &> /dev/null; then
    echo "Warning: Nginx not found. Installing Nginx..."
    
    if [ -f /etc/debian_version ]; then
        apt-get install -y nginx
    elif [ -f /etc/redhat-release ]; then
        yum install -y nginx
    fi
    
    systemctl enable nginx
    systemctl start nginx
fi

# Stop nginx temporarily for standalone mode (alternative method)
# systemctl stop nginx

echo ""
echo "Generating SSL certificate for: $DOMAIN"
echo ""

# Method 1: Using Nginx plugin (recommended if nginx is configured)
certbot --nginx -d "$DOMAIN" \
    --non-interactive \
    --agree-tos \
    --email "$EMAIL" \
    --redirect

# Method 2: Standalone mode (uncomment if nginx plugin doesn't work)
# certbot certonly --standalone -d "$DOMAIN" \
#     --non-interactive \
#     --agree-tos \
#     --email "$EMAIL"

# Check if certificate was successfully created
if [ $? -eq 0 ]; then
    echo ""
    echo "=========================================="
    echo "SSL Certificate successfully created!"
    echo "=========================================="
    echo "Certificate location: /etc/letsencrypt/live/$DOMAIN/fullchain.pem"
    echo "Private key location: /etc/letsencrypt/live/$DOMAIN/privkey.pem"
    echo ""
    echo "Certificate will auto-renew via cron/systemd timer."
    echo "To manually renew: certbot renew"
    echo "=========================================="
    
    # Test automatic renewal
    echo "Testing automatic renewal..."
    certbot renew --dry-run
    
    # Restart nginx to apply changes
    systemctl restart nginx
    
else
    echo ""
    echo "=========================================="
    echo "Error: Failed to generate SSL certificate"
    echo "=========================================="
    echo "Please check:"
    echo "1. Domain DNS points to this server's IP"
    echo "2. Port 80 and 443 are open in firewall"
    echo "3. Nginx is properly configured"
    echo "=========================================="
    exit 1
fi

echo ""
echo "Done!"
