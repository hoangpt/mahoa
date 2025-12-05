#!/bin/bash

# Script to create a new group and user
# Usage: ./create_user.sh <group_name> <username>

if [ $# -ne 2 ]; then
    echo "Usage: $0 <group_name> <username>"
    echo "Example: $0 dev john"
    exit 1
fi

GROUP_NAME=$1
USERNAME=$2

# Check if script is run with sudo
if [ "$EUID" -ne 0 ]; then
    echo "Please run this script with sudo"
    exit 1
fi

# Create group if it doesn't exist
if getent group "$GROUP_NAME" > /dev/null 2>&1; then
    echo "Group '$GROUP_NAME' already exists"
else
    groupadd "$GROUP_NAME"
    echo "Group '$GROUP_NAME' created successfully"
fi

# Create user if it doesn't exist
if id "$USERNAME" > /dev/null 2>&1; then
    echo "User '$USERNAME' already exists"
    # Add user to group if not already a member
    usermod -aG "$GROUP_NAME" "$USERNAME"
    echo "User '$USERNAME' added to group '$GROUP_NAME'"
else
    # Create user with home directory, bash shell, and add to group
    useradd -m -G "$GROUP_NAME" -s /bin/bash "$USERNAME"
    echo "User '$USERNAME' created successfully"
    
    # Set password for the user
    echo "Setting password for user '$USERNAME':"
    passwd "$USERNAME"
    
    echo "User '$USERNAME' created and added to group '$GROUP_NAME'"
fi

echo ""
echo "User info:"
id "$USERNAME"

# Display Group info:
echo ""
echo "Group info:"
getent group "$GROUP_NAME"
