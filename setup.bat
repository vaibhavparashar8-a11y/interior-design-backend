@echo off

echo 🏗️ Setting up Interior Design E-Commerce Microservices...

REM Check if Java is installed
java -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Java is not installed. Please install Java 17+
    exit /b 1
)

REM Check if Maven is installed
mvn -version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Maven is not installed. Please install Maven 3.6+
    exit /b 1
)

REM Check if Docker is installed
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Docker is not installed. Please install Docker
    exit /b 1
)

REM Check if Docker Compose is installed
docker-compose --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ❌ Docker Compose is not installed. Please install Docker Compose
    exit /b 1
)

echo ✅ All prerequisites are met!

REM Build the project
echo 🔨 Building the project...
call mvn clean install -DskipTests

if %errorlevel% neq 0 (
    echo ❌ Build failed!
    exit /b 1
)

echo ✅ Build successful!

REM Start infrastructure services
echo 🚀 Starting infrastructure services...
docker-compose up -d auth-db user-db product-db zookeeper kafka

REM Wait for services to be ready
echo ⏳ Waiting for services to start...
timeout /t 30 /nobreak >nul

REM Start microservices
echo 🚀 Starting microservices...
docker-compose up --build -d

echo ⏳ Waiting for microservices to start...
timeout /t 60 /nobreak >nul

echo.
echo 🎉 Setup complete!
echo.
echo 📚 Available Services:
echo   • Auth Service: http://localhost:8081/swagger-ui.html
echo   • User Service: http://localhost:8082/swagger-ui.html
echo   • Product Service: http://localhost:8083/swagger-ui.html
echo.
echo 🔧 Management:
echo   • View running containers: docker ps
echo   • View logs: docker-compose logs -f [service-name]
echo   • Stop services: docker-compose down
echo.
echo 📖 Check README.md for detailed API documentation and usage examples.

pause