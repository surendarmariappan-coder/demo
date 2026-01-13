# Spring Cloud Multi-Module Setup Guide

## ✅ Project Successfully Created

Your Spring Cloud ecosystem has been successfully set up with the following components:

### Project Components

1. **Config Server** (Port 8888)
   - Spring Cloud Config Server
   - Git-based configuration management
   - Serves configuration to other services

2. **Gateway** (Port 8080)
   - Spring Cloud Gateway (MVC - Non-Reactive)
   - Routes requests to microservices
   - Auto-refreshable routes from Config Server
   - Management endpoints for route inspection

3. **Sample Application** (Port 9090)
   - Spring Boot microservice
   - Example endpoints for testing
   - Connected to Config Server for configuration

### Configuration Repository

- Location: `~/config-repo`
- Format: Git repository with YAML configuration files
- Contains: `gateway.yml` with route definitions

## 🚀 Quick Start

### Step 1: Verify Setup (Optional)
```bash
./start-services.sh
```

### Step 2: Start All Services

Open three separate terminals and run these commands:

**Terminal 1 - Config Server:**
```bash
./gradlew :config-server:bootRun
```
Wait for: "Started ConfigServerApplication"

**Terminal 2 - Sample Application:**
```bash
./gradlew :sample-app:bootRun
```
Wait for: "Started SampleApplication"

**Terminal 3 - Gateway:**
```bash
./gradlew :gateway:bootRun
```
Wait for: "Started GatewayApplication"

### Step 3: Test the Setup
```bash
./test-services.sh
```

## 🧪 Manual Testing

### Test Config Server
```bash
curl http://localhost:8888/gateway/main/gateway.yml
```

### Test Sample App (Direct Access)
```bash
curl http://localhost:9090/api/hello
curl http://localhost:9090/api/status
curl http://localhost:9090/api/health
```

### Test Gateway (Proxied Access)
```bash
curl http://localhost:8080/api/hello
curl http://localhost:8080/api/status
curl http://localhost:8080/api/health
```

### View Gateway Routes
```bash
curl http://localhost:8080/actuator/gateway/routes
```

## 📝 Updating Routes

### Using the Interactive Script (Recommended)
```bash
./update-routes.sh
```
This will:
- Show current routes
- Open editor for you to modify
- Commit changes to Git
- Automatically refresh gateway

### Manual Process
1. Edit `~/config-repo/gateway.yml`
2. Commit changes: `cd ~/config-repo && git add . && git commit -m "Update routes"`
3. Refresh gateway: `curl -X POST http://localhost:8080/actuator/refresh`

## 📦 Module Details

### Config Server
- **Location**: `config-server/`
- **Main Class**: `org.example.configserver.ConfigServerApplication`
- **Config**: `config-server/src/main/resources/application.yml`
- **Port**: 8888

### Gateway
- **Location**: `gateway/`
- **Main Class**: `org.example.gateway.GatewayApplication`
- **Config**: `gateway/src/main/resources/bootstrap.yml` and `application.yml`
- **Port**: 8080
- **Route Config Class**: `org.example.gateway.config.GatewayConfig`

### Sample App
- **Location**: `sample-app/`
- **Main Class**: `org.example.sampleapp.SampleApplication`
- **Controller**: `org.example.sampleapp.controller.SampleController`
- **Config**: `sample-app/src/main/resources/bootstrap.yml` and `application.yml`
- **Port**: 9090
- **Endpoints**:
  - `GET /api/hello` - Returns greeting
  - `GET /api/status` - Returns status
  - `GET /api/health` - Returns health info

## 🔧 Configuration Files

### Route Configuration
**File**: `~/config-repo/gateway.yml`

Current routes:
```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: sample-app-route
          uri: http://localhost:9090
          predicates:
            - Path=/api/**
          filters:
            - StripPrefix=0
```

### Config Server
**File**: `config-server/src/main/resources/application.yml`

```yaml
spring:
  application:
    name: config-server
  cloud:
    config:
      server:
        git:
          uri: file:///${user.home}/config-repo
          default-label: main
          force-pull: true

server:
  port: 8888
```

### Gateway Bootstrap
**File**: `gateway/src/main/resources/bootstrap.yml`

```yaml
spring:
  application:
    name: gateway
  cloud:
    config:
      uri: http://localhost:8888
      fail-fast: true
      retry:
        initial-interval: 3000
        max-attempts: 6

management:
  endpoints:
    web:
      exposure:
        include: refresh,gateway
  endpoint:
    gateway:
      enabled: true
```

## 🐛 Troubleshooting

### Issue: Port Already in Use
```bash
# Find process using the port
lsof -i :8080   # Gateway
lsof -i :8888   # Config Server
lsof -i :9090   # Sample App

# Kill the process
kill -9 <PID>
```

### Issue: Config Server Connection Error
- Ensure Config Server is running first
- Check that `~/config-repo` exists
- Run `./setup-config-repo.sh` to reinitialize

### Issue: Routes Not Updating
```bash
# Verify changes are in Git
cd ~/config-repo && git log -1

# Manually trigger refresh
curl -X POST http://localhost:8080/actuator/refresh

# Check routes
curl http://localhost:8080/actuator/gateway/routes
```

### Issue: Gateway Can't Route to Sample App
```bash
# Check Sample App is running
curl http://localhost:9090/api/hello

# Check gateway logs for errors
# Look for "RoutePredicateFactory" errors in logs
```

## 📚 Available Commands

### Build
```bash
./gradlew clean build          # Build all modules
./gradlew :config-server:build # Build specific module
```

### Run
```bash
./gradlew :config-server:bootRun
./gradlew :gateway:bootRun
./gradlew :sample-app:bootRun
```

### Test
```bash
./gradlew test                 # Run all tests
./test-services.sh            # Integration tests
```

### Scripts
```bash
./setup-config-repo.sh        # Initialize config repository
./start-services.sh           # Prepare and build
./update-routes.sh            # Update gateway routes
./test-services.sh            # Test all services
```

## 🔗 API Reference

### Config Server
```
GET  /gateway/main/gateway.yml        - Get gateway configuration
```

### Gateway
```
GET  /actuator/gateway/routes         - List all routes
POST /actuator/refresh                - Refresh configuration
GET  /api/**                          - Proxied to sample-app
```

### Sample App
```
GET  /api/hello                       - Returns greeting
GET  /api/status                      - Returns status
GET  /api/health                      - Returns health
```

## 🎯 Next Steps

1. ✅ Verify all services are running
2. ✅ Run `./test-services.sh` to confirm setup
3. ✅ Test accessing endpoints through gateway
4. ✅ Try updating routes with `./update-routes.sh`
5. 🔄 Add your own routes to gateway configuration
6. 🔄 Integrate additional microservices

## 📖 Example: Adding a New Route

1. Edit `~/config-repo/gateway.yml`:
```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: sample-app-route
          uri: http://localhost:9090
          predicates:
            - Path=/api/**
        
        - id: my-service
          uri: http://localhost:3000
          predicates:
            - Path=/myservice/**
```

2. Commit changes:
```bash
cd ~/config-repo
git add gateway.yml
git commit -m "Add my-service route"
```

3. Refresh gateway:
```bash
curl -X POST http://localhost:8080/actuator/refresh
```

4. Verify:
```bash
curl http://localhost:8080/actuator/gateway/routes
```

## 📊 Project Information

- **Spring Boot Version**: 3.5.9
- **Spring Cloud Version**: 2025.0.1
- **Java Version**: 17+
- **Build Tool**: Gradle 7.0+
- **Configuration**: YAML-based

## ✨ Key Features

✅ Multi-module Gradle project  
✅ Centralized configuration with Config Server  
✅ Non-reactive Gateway (MVC)  
✅ Automatic route reloading  
✅ Git-based configuration management  
✅ Actuator endpoints for monitoring  
✅ Spring Cloud best practices  
✅ Production-ready structure  

## 📞 Getting Help

Refer to the main README.md for detailed documentation.

---

**Project is ready to use!** Start the services and test the endpoints.

