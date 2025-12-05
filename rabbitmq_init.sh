#!/bin/bash
# Script to initialize RabbitMQ container
# Usage: ./rabbitmq_init.sh

RABBITMQ_USER=${RABBITMQ_USER:-admin}
RABBITMQ_PASS=${RABBITMQ_PASS:-admin123456}
RABBITMQ_PORT=${RABBITMQ_PORT:-5672}
RABBITMQ_MANAGEMENT_PORT=${RABBITMQ_MANAGEMENT_PORT:-15672}
RABBITMQ_CONTAINER_NAME=${RABBITMQ_CONTAINER_NAME:-rabbitmq}

echo "=========================================="
echo "RabbitMQ Docker Setup Script"
echo "=========================================="
echo ""

# Create directories for RabbitMQ data and config
echo "Creating RabbitMQ directories..."
mkdir -p ~/rabbitmq/{data,config,logs}

# Check if RabbitMQ container already exists
if docker ps -a --format '{{.Names}}' | grep -q "^${RABBITMQ_CONTAINER_NAME}$"; then
    echo "Container '${RABBITMQ_CONTAINER_NAME}' already exists."
    read -p "Do you want to remove it and create a new one? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Stopping and removing existing container..."
        docker stop ${RABBITMQ_CONTAINER_NAME}
        docker rm ${RABBITMQ_CONTAINER_NAME}
    else
        echo "Exiting..."
        exit 0
    fi
fi

# Run RabbitMQ container
echo ""
echo "Starting RabbitMQ container..."
docker run -d \
  --name ${RABBITMQ_CONTAINER_NAME} \
  --hostname rabbitmq-host \
  -p ${RABBITMQ_PORT}:5672 \
  -p ${RABBITMQ_MANAGEMENT_PORT}:15672 \
  -e RABBITMQ_DEFAULT_USER=${RABBITMQ_USER} \
  -e RABBITMQ_DEFAULT_PASS=${RABBITMQ_PASS} \
  -v ~/rabbitmq/data:/var/lib/rabbitmq \
  -v ~/rabbitmq/logs:/var/log/rabbitmq \
  --restart unless-stopped \
  rabbitmq:3-management

# Wait for RabbitMQ to start
echo ""
echo "Waiting for RabbitMQ to start..."
sleep 10

# Check if container is running
if docker ps --format '{{.Names}}' | grep -q "^${RABBITMQ_CONTAINER_NAME}$"; then
    echo ""
    echo "=========================================="
    echo "RabbitMQ installed successfully!"
    echo "=========================================="
    echo ""
    echo "Connection Information:"
    echo "  - AMQP Port: ${RABBITMQ_PORT}"
    echo "  - Management UI: http://localhost:${RABBITMQ_MANAGEMENT_PORT}"
    echo "  - Username: ${RABBITMQ_USER}"
    echo "  - Password: ${RABBITMQ_PASS}"
    echo ""
    echo "Management Commands:"
    echo "  - View logs: docker logs ${RABBITMQ_CONTAINER_NAME}"
    echo "  - Stop: docker stop ${RABBITMQ_CONTAINER_NAME}"
    echo "  - Start: docker start ${RABBITMQ_CONTAINER_NAME}"
    echo "  - Restart: docker restart ${RABBITMQ_CONTAINER_NAME}"
    echo "  - Remove: docker rm -f ${RABBITMQ_CONTAINER_NAME}"
    echo ""
    echo "Access RabbitMQ CLI:"
    echo "  docker exec -it ${RABBITMQ_CONTAINER_NAME} rabbitmqctl status"
    echo ""
else
    echo "Error: Failed to start RabbitMQ container"
    echo "Check logs with: docker logs ${RABBITMQ_CONTAINER_NAME}"
    exit 1
fi
