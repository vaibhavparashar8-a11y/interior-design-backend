# Interior Design E-Commerce Microservices

[![Java](https://img.shields.io/badge/Java-17-orange.svg)](https://www.oracle.com/java/)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.2.0-green.svg)](https://spring.io/projects/spring-boot)
[![Docker](https://img.shields.io/badge/Docker-Containerized-blue.svg)](https://www.docker.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-blue.svg)](https://www.postgresql.org/)
[![Apache Kafka](https://img.shields.io/badge/Apache%20Kafka-Event%20Streaming-red.svg)](https://kafka.apache.org/)
[![JWT](https://img.shields.io/badge/JWT-Authentication-yellow.svg)](https://jwt.io/)
[![AWS RDS](https://img.shields.io/badge/AWS%20RDS-Cloud%20Database-orange.svg)](https://aws.amazon.com/rds/)

## 🏗️ Architecture Overview

This project implements a **microservices architecture** for an interior design e-commerce platform with comprehensive **JWT authentication**, **event-driven communication**, and **cloud-ready deployment**.

### 🎯 **Microservices**

| Service | Port | Purpose | Database | Key Features |
|---------|------|---------|----------|--------------|
| **Auth Service** | 8081 | JWT Authentication & Authorization | `auth_db` | User registration, login, JWT tokens, admin management |
| **User Service** | 8082 | User Profile Management | `user_db` | Profile CRUD, Kafka event handling, user data |
| **Product Service** | 8083 | Product & Category Management | `product_db` | Product catalog, categories, inventory, search |
| **Common Module** | - | Shared DTOs & Events | - | UserEvent, ApiResponse, enums, exceptions |

### 🔄 **Communication Patterns**
- **Synchronous**: REST APIs with JWT authentication
- **Asynchronous**: Apache Kafka for event-driven communication
- **Data Consistency**: Each service has its own database (Database per Service pattern)

## 🛠️ Technology Stack

### **Core Technologies**
- **Framework**: Spring Boot 3.2.0
- **Java Version**: 17 (LTS)
- **Database**: PostgreSQL 15+ (AWS RDS compatible)
- **Message Broker**: Apache Kafka 2.8+
- **Security**: JWT with Spring Security
- **Documentation**: Swagger/OpenAPI 3
- **Containerization**: Docker & Docker Compose
- **Build Tool**: Maven 3.9+

### **Key Dependencies**
- **Spring Boot Starters**: Web, Data JPA, Security, Validation
- **JWT**: jjwt-api, jjwt-impl, jjwt-jackson
- **Database**: PostgreSQL JDBC, HikariCP
- **Messaging**: Spring Kafka
- **Mapping**: MapStruct, Lombok
- **Documentation**: SpringDoc OpenAPI

### **Cloud & DevOps**
- **Cloud Database**: AWS RDS PostgreSQL (Free Tier compatible)
- **Deployment**: Docker Compose, AWS-ready configuration
- **Monitoring**: Spring Actuator endpoints
- **Environment**: Profile-based configuration (local, aws)

## 🚀 Quick Start

### **Prerequisites**

- ☑️ **Java 17+** - [Download OpenJDK](https://adoptium.net/)
- ☑️ **Maven 3.6+** - [Download Maven](https://maven.apache.org/download.cgi)
- ☑️ **Docker & Docker Compose** - [Download Docker](https://www.docker.com/get-started)
- ☑️ **Git** - [Download Git](https://git-scm.com/downloads)
- ☑️ **PostgreSQL Client** (optional) - For database access

### **🏃‍♂️ Local Development Setup**

#### **1. Clone the Repository**
```bash
git clone https://github.com/yourusername/interior-design-ecommerce.git
cd interior-design-ecommerce
```

#### **2. Build All Services**
```bash
# Build common module first
cd common
mvn clean install

# Build all services
cd ..
mvn clean install
```

#### **3. Start Infrastructure Services**
```bash
# Start databases and Kafka
| **Product Service** | [Health](http://localhost:8083/actuator/health) | [Swagger](http://localhost:8083/swagger-ui/index.html) | `http://localhost:8083/api/products` |

## 🔐 **Authentication & Testing**

### **Default Admin Credentials**
```json
{
  "email": "admin@interiordesign.com",
  "password": "Admin123!",
  "role": "ADMIN"
}
```

### **Sample API Testing Flow**

#### **1. User Registration**
```bash
curl -X POST http://localhost:8081/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "UserPassword123",
    "firstName": "John",
    "lastName": "Doe"
  }'
```

#### **2. User Login & Get Token**
```bash
curl -X POST http://localhost:8081/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com", 
    "password": "UserPassword123"
  }'

# Copy the JWT token from response
```

#### **3. Access Protected Endpoints**
```bash
# Get user profile
curl -X GET http://localhost:8082/api/users/profile \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"

# Update user profile
curl -X PUT http://localhost:8082/api/users/profile \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "phoneNumber": "+1234567890",
    "address": "123 Main St",
    "city": "New York",
    "bio": "Interior design enthusiast"
  }'

# Get products (requires authentication)
curl -X GET http://localhost:8083/api/products \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## ☁️ **AWS RDS Integration**

### **Free Tier Setup**
The project includes AWS RDS integration scripts for production deployment while staying within AWS Free Tier limits.

#### **Quick AWS RDS Deployment**
```powershell
# Windows PowerShell
.\deploy-rds.ps1 deploy

# The script will:
# ✅ Check AWS CLI and credentials  
# ✅ Auto-detect your IP address
# ✅ Deploy CloudFormation stack
# ✅ Create environment configuration
```

#### **Manual AWS RDS Setup**
```bash
# Deploy CloudFormation stack
aws cloudformation create-stack \
  --stack-name interior-design-rds \
  --template-body file://aws-rds-cloudformation.yaml \
  --parameters ParameterKey=DBPassword,ParameterValue=SecurePassword123! \
               ParameterKey=MyIPAddress,ParameterValue=YOUR.IP.HERE/32
```

### **AWS Configuration**
After RDS deployment, update environment variables:
```bash
# Use generated aws-rds-production.env file
AUTH_DATABASE_URL=jdbc:postgresql://your-rds-endpoint:5432/auth_db
USER_DATABASE_URL=jdbc:postgresql://your-rds-endpoint:5432/user_db  
PRODUCT_DATABASE_URL=jdbc:postgresql://your-rds-endpoint:5432/product_db
SPRING_PROFILES_ACTIVE=aws
```

## 🏗️ **Architecture Deep Dive**

### **Design Patterns Implemented**
- 🏭 **Dependency Injection** - IoC container for loose coupling
- 🗂️ **Repository Pattern** - Data access abstraction
- 🎯 **DTO Pattern** - API contract and validation
- 🔄 **Mapper Pattern** - Entity-DTO transformations
- 🎭 **Facade Pattern** - Complex business operations
- 📢 **Observer Pattern** - Event-driven communication via Kafka
- 🛡️ **Proxy Pattern** - Security filters and lazy loading
- 🎨 **Builder Pattern** - JWT tokens and complex objects
- 🏛️ **MVC Pattern** - Controller-Service-Repository layers

### **Security Implementation**
- **JWT Authentication** - Stateless token-based auth
- **Role-Based Access Control** - USER/ADMIN role separation  
- **Password Security** - BCrypt hashing with salt
- **Input Validation** - Bean validation with custom constraints
- **CORS Configuration** - Cross-origin request handling
- **Security Headers** - XSS, CSRF, and clickjacking protection

### **Event-Driven Architecture**
```mermaid
graph LR
    A[Auth Service] -->|UserEvent| K[Kafka]
    K -->|UserEvent| U[User Service]
    U -->|ProfileEvent| K
    K -->|ProfileEvent| P[Product Service]
```

### **Database Design**
Each microservice has its own database following the **Database per Service** pattern:
- `auth_db` - User credentials, roles, authentication data
- `user_db` - User profiles, preferences, contact information  
- `product_db` - Product catalog, categories, inventory

## 🔧 **Development Guide**

### **Project Structure**
```
interior-design-ecommerce/
├── common/                    # Shared module
│   ├── src/main/java/com/interiordesign/common/
│   │   ├── dto/              # Shared DTOs
│   │   ├── enums/            # Enums (UserRole, etc.)
│   │   ├── events/           # Kafka events  
│   │   └── exception/        # Custom exceptions
├── auth-service/             # Authentication microservice
│   ├── src/main/java/com/interiordesign/auth/
│   │   ├── controller/       # REST controllers
│   │   ├── service/          # Business logic
│   │   ├── repository/       # Data access
│   │   ├── entity/           # JPA entities
│   │   ├── dto/             # Request/Response DTOs
│   │   ├── security/         # JWT & security config
│   │   └── config/           # Spring configuration
├── user-service/            # User management microservice
├── product-service/         # Product management microservice
├── docker-compose.yml       # Local development environment
├── aws-rds-cloudformation.yaml # AWS RDS deployment
└── deploy-rds.ps1          # AWS deployment script
```

### **Adding New Microservices**
1. **Create service module** following existing structure
2. **Add to parent pom.xml** as a module
3. **Configure in docker-compose.yml** with unique port
4. **Add database** and security configuration
5. **Implement JWT authentication** filter
6. **Add Swagger documentation** configuration

### **Environment Profiles**
- **`default`** - Local development with Docker databases
- **`aws`** - Production with AWS RDS
- **`test`** - Integration testing configuration

### **Testing Strategy**
```bash
# Unit tests
mvn test

# Integration tests  
mvn verify

# Test specific service
cd auth-service
mvn test
```

## 📊 **Monitoring & Observability**

### **Health Checks**
All services expose Spring Actuator endpoints:
- `/actuator/health` - Service health status
- `/actuator/info` - Service information
- `/actuator/metrics` - Application metrics

### **Logging**
- **Structured logging** with JSON format (AWS CloudWatch ready)
- **Security events** - Login attempts, token validation
- **Business events** - User registration, profile updates
- **Error tracking** - Exception handling and reporting

### **Database Monitoring**
```sql
-- Check database sizes (useful for AWS free tier)
SELECT 
    datname as "Database",
    pg_size_pretty(pg_database_size(datname)) as "Size"
FROM pg_database 
WHERE datistemplate = false
ORDER BY pg_database_size(datname) DESC;
```

## 🚀 **Deployment Options**

### **Local Development**
```bash
docker-compose up -d  # All services with local databases
```

### **AWS Cloud Deployment**
```bash
# 1. Deploy RDS infrastructure
.\deploy-rds.ps1 deploy

# 2. Update application configuration
export SPRING_PROFILES_ACTIVE=aws

# 3. Deploy services to AWS ECS/EC2 (future enhancement)
```

### **Production Considerations**
- ✅ **Environment Variables** - All secrets externalized
- ✅ **Database Migration** - Flyway/Liquibase integration (planned)
- ✅ **Load Balancing** - Ready for AWS ALB integration
- ✅ **Container Registry** - Docker images ready for AWS ECR
- ✅ **CI/CD Pipeline** - GitHub Actions integration (planned)

## 🔍 **Troubleshooting**

### **Common Issues**

#### **Service Won't Start**
```bash
# Check logs
docker-compose logs auth-service

# Check port conflicts
netstat -an | grep :8081

# Rebuild and restart
docker-compose down
docker-compose up --build
```

#### **Database Connection Issues**
```bash
# Check database status
docker-compose ps

# Test database connection
docker exec -it auth-db psql -U postgres -d auth_db

# Reset databases
docker-compose down -v  # WARNING: Deletes all data
docker-compose up -d
```

#### **JWT Token Issues**
```bash
# Validate token at
curl -X GET "http://localhost:8081/api/auth/validate?token=YOUR_TOKEN"

# Check token expiration (default: 1 hour)
# Regenerate token by logging in again
```

### **Performance Optimization**
- **Database Connection Pooling** - HikariCP configuration
- **JVM Tuning** - Memory and GC optimization for containers
- **Kafka Optimization** - Batch processing and compression
- **Caching** - Redis integration (planned enhancement)

## 🤝 **Contributing**

### **Development Workflow**
1. **Fork** the repository
2. **Create feature branch** - `git checkout -b feature/amazing-feature`
3. **Follow coding standards** - Use provided `.editorconfig`
4. **Add tests** for new functionality
5. **Update documentation** as needed
6. **Submit pull request** with clear description

### **Code Standards**
- **Java Style** - Google Java Style Guide
- **Commit Messages** - Conventional Commits format
- **API Documentation** - Always update Swagger annotations
- **Security** - No hardcoded credentials or secrets

## 📋 **Roadmap**

### **Phase 1 - Core Platform** ✅
- [x] Authentication service with JWT
- [x] User management service  
- [x] Product catalog service
- [x] Event-driven communication
- [x] AWS RDS integration
- [x] Docker containerization

### **Phase 2 - E-commerce Features** 🚧
- [ ] Order management service
- [ ] Payment processing integration
- [ ] Inventory management
- [ ] Shopping cart functionality
- [ ] Email notification service

### **Phase 3 - Advanced Features** 📋
- [ ] File upload service (AWS S3)
- [ ] Search and recommendations
- [ ] Admin dashboard
- [ ] Analytics and reporting  
- [ ] Mobile API optimization

### **Phase 4 - DevOps & Production** 📋
- [ ] CI/CD pipeline (GitHub Actions)
- [ ] Kubernetes deployment
- [ ] Monitoring and alerting
- [ ] Performance testing
- [ ] Security scanning

## 📄 **License**

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 **Acknowledgments**

- **Spring Boot Team** - For the excellent framework
- **AWS** - For free tier cloud services
- **Docker** - For containerization platform
- **Apache Kafka** - For event streaming
- **PostgreSQL** - For reliable database

---

**⭐ Star this repository if you find it helpful!**

**🐛 Found a bug? [Open an issue](https://github.com/yourusername/interior-design-ecommerce/issues)**

**💡 Have a feature request? [Start a discussion](https://github.com/yourusername/interior-design-ecommerce/discussions)**

# Wait for services to be ready (30-60 seconds)
docker-compose logs -f kafka  # Check if Kafka is ready
```

#### **4. Start Application Services**
```bash
# Start all microservices
docker-compose up -d auth-service user-service product-service

# Check service health
docker-compose ps
docker-compose logs -f auth-service  # Check logs
```

#### **5. Verify Deployment**
```bash
# Test auth service
curl http://localhost:8081/actuator/health

# Test user service
curl http://localhost:8082/actuator/health

# Test product service  
curl http://localhost:8083/actuator/health
```

### **🌐 API Access URLs**

| Service | Health Check | Swagger UI | Base API |
|---------|-------------|------------|----------|
| **Auth Service** | [Health](http://localhost:8081/actuator/health) | [Swagger](http://localhost:8081/swagger-ui/index.html) | `http://localhost:8081/api/auth` |
| **User Service** | [Health](http://localhost:8082/actuator/health) | [Swagger](http://localhost:8082/swagger-ui/index.html) | `http://localhost:8082/api/users` |
| **Product Service** | [Health](http://localhost:8083/actuator/health) | [Swagger](http://localhost:8083/swagger-ui/index.html) | `http://localhost:8083/api/products` |
   ```

4. **Build and start microservices**
   ```bash
   docker-compose up --build
   ```

5. **Access the services**
   - Auth Service: http://localhost:8081/swagger-ui/index.html
   - User Service: http://localhost:8082/swagger-ui/index.html
   - Product Service: http://localhost:8083/swagger-ui/index.html

## 📱 API Documentation

### Authentication Service (Port 8081)

#### Register User
```http
POST /api/auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123",
  "firstName": "John",
  "lastName": "Doe"
}
```

#### Login
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

Response:
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "token": "eyJhbGciOiJIUzUxMiJ9...",
    "type": "Bearer",
    "userId": "uuid",
    "email": "user@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "role": "USER"
  }
}
```

### User Service (Port 8082)

#### Get Current User Profile
```http
GET /api/users/profile
Authorization: Bearer <jwt-token>
```

#### Update User Profile
```http
PUT /api/users/profile
Authorization: Bearer <jwt-token>
Content-Type: application/json

{
  "firstName": "John",
  "lastName": "Doe",
  "phoneNumber": "+1234567890",
  "address": "123 Main St",
  "city": "New York",
  "state": "NY",
  "country": "USA",
  "zipCode": "10001",
  "bio": "Interior design enthusiast",
  "designPreferences": "Modern, minimalist style"
}
```

### Product Service (Port 8083)

#### Create Category (Admin only)
```http
POST /api/categories
Authorization: Bearer <admin-jwt-token>
Content-Type: application/json

{
  "name": "Living Room",
  "description": "Furniture and decor for living rooms",
  "imageUrl": "https://example.com/image.jpg"
}
```

#### Get All Categories
```http
GET /api/categories/active
```

#### Create Product (Admin only)
```http
POST /api/products
Authorization: Bearer <admin-jwt-token>
Content-Type: application/json

{
  "name": "Modern Sofa",
  "description": "Comfortable 3-seater sofa",
  "price": 1299.99,
  "stockQuantity": 10,
  "sku": "SOF-001",
  "brand": "ComfortLiving",
  "imageUrls": ["https://example.com/sofa1.jpg"],
  "tags": ["sofa", "furniture", "living room"],
  "specifications": "Dimensions: 84\"W x 36\"D x 32\"H",
  "color": "Gray",
  "material": "Fabric",
  "featured": true,
  "categoryId": "category-uuid"
}
```

#### Search Products
```http
GET /api/products/search?name=sofa&minPrice=500&maxPrice=2000&page=0&size=10
```

## 🔧 Configuration

### Environment Variables

Create environment variables for production deployment:

```bash
# Database Configuration
DB_USERNAME=your_db_username
DB_PASSWORD=your_db_password

# JWT Configuration
JWT_SECRET=your_super_secret_jwt_key_minimum_256_bits

# Kafka Configuration
KAFKA_BOOTSTRAP_SERVERS=your_kafka_servers

# AWS Configuration (for File Storage Service)
AWS_ACCESS_KEY_ID=your_aws_access_key
AWS_SECRET_ACCESS_KEY=your_aws_secret_key
AWS_S3_BUCKET_NAME=your_s3_bucket_name
AWS_REGION=your_aws_region
```

### Database Setup

Each service uses its own PostgreSQL database:

- `auth_db` - Authentication data
- `user_db` - User profiles
- `product_db` - Products and categories
- `order_db` - Orders and order items

### Kafka Topics

The following Kafka topics are used for inter-service communication:

- `user-events` - User registration, updates, deactivation
- `order-events` - Order placement, updates, cancellation
- `product-events` - Product updates, stock changes
- `notification-events` - Email/SMS notifications

## 🏛️ Service Architecture

### Auth Service
- User registration and authentication
- JWT token generation and validation
- Role-based access control (USER, ADMIN)
- Password encryption with BCrypt

### User Service
- User profile management
- Listens to user registration events from Auth Service
- Profile updates and deactivation
- Admin user management endpoints

### Product Service
- Product and category CRUD operations
- Product search and filtering
- Stock management
- Featured products handling

### Kafka Event Flow

```
Auth Service → user-events → User Service
Order Service → order-events → Notification Service
Product Service → product-events → Order Service
```

## 🛡️ Security

### JWT Implementation
- HS512 algorithm for token signing
- 24-hour token expiration
- Role-based authorization with Spring Security
- Stateless authentication

### Authorization Levels
- **Public**: Registration, login, product browsing
- **USER**: Profile management, order placement
- **ADMIN**: User management, product/category management, order management

## 📊 Monitoring & Health Checks

Each service includes Spring Boot Actuator endpoints:

```http
GET /actuator/health
GET /actuator/info
GET /actuator/metrics
```

## 🚀 Deployment

### Production Deployment Steps

1. **Build JAR files**
   ```bash
   mvn clean package -DskipTests
   ```

2. **Build Docker images**
   ```bash
   docker-compose build
   ```

3. **Deploy to production**
   ```bash
   docker-compose -f docker-compose.prod.yml up -d
   ```

### AWS Deployment Considerations

- Use AWS RDS for PostgreSQL databases
- Deploy Kafka on AWS MSK (Managed Streaming for Apache Kafka)
- Use AWS ECS or EKS for container orchestration
- Configure Application Load Balancer for service routing
- Use AWS S3 for file storage
- Implement AWS CloudWatch for monitoring

## 🧪 Testing

### Running Tests
```bash
# Run all tests
mvn test

# Run tests for specific service
cd auth-service && mvn test
```

### Integration Testing
```bash
# Start test environment
docker-compose -f docker-compose.test.yml up -d

# Run integration tests
mvn verify
```

## 📝 API Collections

Import the Postman collection available at `/docs/postman-collection.json` for easy API testing.

## 🔄 Development Workflow

1. Create feature branch from `develop`
2. Implement changes in respective service
3. Write unit and integration tests
4. Update API documentation
5. Create pull request for code review
6. Deploy to staging environment
7. Merge to `develop` after approval

## 🐛 Troubleshooting

### Common Issues

1. **Kafka Connection Issues**
   ```bash
   # Check Kafka container logs
   docker logs kafka
   
   # Verify topic creation
   docker exec kafka kafka-topics --list --bootstrap-server localhost:9092
   ```

2. **Database Connection Issues**
   ```bash
   # Check database container status
   docker ps | grep postgres
   
   # Check database logs
   docker logs auth-db
   ```

3. **JWT Token Issues**
   - Verify JWT secret is consistent across services
   - Check token expiration time
   - Validate token format and signing algorithm

## 📞 Support

For technical support and questions:
- Create GitHub issues for bugs and feature requests
- Check existing documentation and FAQ
- Contact the development team

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

**Note**: This is a production-ready microservices architecture that follows industry best practices for scalability, security, and maintainability.