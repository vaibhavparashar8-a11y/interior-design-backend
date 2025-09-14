#!/bin/bash

# Interior Design E-Commerce Setup Script

echo "🏗️ Setting up Interior Design E-Commerce Microservices..."

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
echo "📋 Checking prerequisites..."

if ! command_exists java; then
    echo "❌ Java is not installed. Please install Java 17+"
    exit 1
fi

if ! command_exists mvn; then
    echo "❌ Maven is not installed. Please install Maven 3.6+"
    exit 1
fi

if ! command_exists docker; then
    echo "❌ Docker is not installed. Please install Docker"
    exit 1
fi

if ! command_exists docker-compose; then
    echo "❌ Docker Compose is not installed. Please install Docker Compose"
    exit 1
fi

echo "✅ All prerequisites are met!"

# Build the project
echo "🔨 Building the project..."
mvn clean install -DskipTests

if [ $? -ne 0 ]; then
    echo "❌ Build failed!"
    exit 1
fi

echo "✅ Build successful!"

# Start infrastructure services
echo "🚀 Starting infrastructure services..."
docker-compose up -d auth-db user-db product-db zookeeper kafka

# Wait for services to be ready
echo "⏳ Waiting for services to start..."
sleep 30

# Start microservices
echo "🚀 Starting microservices..."
docker-compose up --build -d

echo "⏳ Waiting for microservices to start..."
sleep 60

# Health check
echo "🏥 Performing health checks..."

services=("auth-service:8081" "user-service:8082" "product-service:8083")

for service in "${services[@]}"; do
    IFS=':' read -r name port <<< "$service"
    
    echo "Checking $name on port $port..."
    
    # Try to connect to the service
    if curl -s "http://localhost:$port/actuator/health" > /dev/null; then
        echo "✅ $name is healthy"
    else
        echo "⚠️ $name might not be ready yet"
    fi
done

echo ""
echo "🎉 Setup complete!"
echo ""
echo "📚 Available Services:"
echo "  • Auth Service: http://localhost:8081/swagger-ui.html"
echo "  • User Service: http://localhost:8082/swagger-ui.html"
echo "  • Product Service: http://localhost:8083/swagger-ui.html"
echo ""
echo "🔧 Management:"
echo "  • View running containers: docker ps"
echo "  • View logs: docker-compose logs -f [service-name]"
echo "  • Stop services: docker-compose down"
echo ""
echo "📖 Check README.md for detailed API documentation and usage examples."