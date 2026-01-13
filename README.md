# Spring Cloud Multi-Module Project

A complete Spring Cloud ecosystem with a Config Server, Gateway MVC, and sample microservice with automatic route reloading.

## Project Structure

```
demo/
├── config-server/              # Spring Cloud Config Server (port 8888)
│   ├── src/main/java/...
│   └── src/main/resources/application.yml
├── gateway/                    # Spring Cloud Gateway MVC (port 8080)
│   ├── src/main/java/...
│   └── src/main/resources/
│       ├── bootstrap.yml
│       └── application.yml
├── sample-app/                 # Sample microservice (port 9090)
│   ├── src/main/java/...
│   └── src/main/resources/
│       ├── bootstrap.yml
│       └── application.yml
├── setup-config-repo.sh        # Initialize Git config repository
├── start-services.sh           # Build and prepare services
├── update-routes.sh            # Update gateway routes
├── test-services.sh            # Test all services
├── build.gradle                # Root Gradle configuration
└── README.md                   # This file
```

## Features

✅ **Spring Cloud Config Server** - Centralized configuration management  
✅ **Spring Cloud Gateway MVC** - Non-reactive gateway with route management  
✅ **Automatic Route Reloading** - Routes update without restarting gateway  
✅ **Configuration-Driven Routes** - Define routes in YAML files  
✅ **Multi-Module Gradle Build** - Clean project structure  
✅ **Spring Boot 3.5.9** - Latest stable version  

## Prerequisites

- Java 17 or higher
- Gradle 7.0 or higher (included via gradlew)
- Git
- macOS, Linux, or Windows with appropriate shell

## Quick Start

### 1. Initialize Configuration Repository

The first time you set up the project, initialize the configuration repository:

```bash
./setup-config-repo.sh
```

This creates `~/config-repo` as a Git repository with initial gateway routes.

### 2. Build the Project

```bash
./start-services.sh
```

This script will:
- Check prerequisites
- Build all modules
- Ensure config repository exists
- Display startup instructions

### 3. Start Services (Three Terminals)

**Terminal 1 - Config Server:**
```bash
./gradlew :config-server:bootRun
```
Runs on `http://localhost:8888`

**Terminal 2 - Sample Application:**
```bash
./gradlew :sample-app:bootRun
```
Runs on `http://localhost:9090`

**Terminal 3 - Gateway:**
```bash
./gradlew :gateway:bootRun
```
Runs on `http://localhost:8080`

Wait for all services to fully start before testing.

## Testing the Setup

### Run Automated Tests

```bash
./test-services.sh
```

This script tests:
- Config Server availability and configuration
- Sample Application endpoints
- Gateway availability
- Gateway routing to Sample App
- Additional health checks

### Manual Testing

**Test Sample App directly:**
```bash
curl http://localhost:9090/api/hello
curl http://localhost:9090/api/status
curl http://localhost:9090/api/health
```

**Test through Gateway:**
```bash
curl http://localhost:8080/api/hello
curl http://localhost:8080/api/status
curl http://localhost:8080/api/health
```

**View Gateway Routes:**
```bash
curl http://localhost:8080/actuator/gateway/routes
```

**View Config Server Configuration:**
```bash
curl http://localhost:8888/gateway/main/gateway.yml
```

## Updating Routes Automatically

### Method 1: Using the Update Script (Recommended)

```bash
./update-routes.sh
```

This interactive script will:
- Display current routes
- Open your default editor to modify routes
- Commit changes to Git
- Trigger automatic gateway refresh

### Method 2: Manual Update

1. Edit the configuration file:
```bash
nano ~/config-repo/gateway.yml
```

2. Add or modify routes:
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
        
        - id: external-service-route
          uri: http://example.com
          predicates:
            - Path=/external/**
```

3. Commit changes:
```bash
cd ~/config-repo
git add gateway.yml
git commit -m "Update gateway routes"
```

4. Trigger refresh on gateway:
```bash
curl -X POST http://localhost:8080/actuator/refresh
```

## Architecture Overview

```
┌─────────────┐
│ Git Config  │
│  Repository │
└──────┬──────┘
       │
       ▼
┌──────────────────┐
│  Config Server   │ (Port 8888)
│    (Spring       │
│  Cloud Config)   │
└──────┬───────────┘
       │
       ├─────────────────────────┬──────────────────┐
       │                         │                  │
       ▼                         ▼                  ▼
┌──────────────┐         ┌──────────────┐  ┌──────────────┐
│   Gateway    │         │ Sample App   │  │ Other Apps   │
│  (Port 8080) │────────▶│ (Port 9090)  │  │ (Configured) │
│ (MVC, Loads  │         │              │  │              │
│   Routes)    │         │ Controllers: │  │              │
│              │         │ /api/hello   │  │              │
│ Endpoints:   │         │ /api/status  │  │              │
│ /api/**      │         │ /api/health  │  │              │
│              │         │              │  │              │
└──────────────┘         └──────────────┘  └──────────────┘
```

## Configuration Details

### Config Server (`config-server/src/main/resources/application.yml`)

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

- **Git URI**: Points to local Git repository at `~/config-repo`
- **Force Pull**: Always fetches latest from repository
- **Default Label**: Uses 'main' branch

### Gateway (`gateway/src/main/resources/bootstrap.yml`)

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

- **Config Server**: Connects to `http://localhost:8888`
- **Fail-Fast**: Application fails if Config Server unavailable on startup
- **Auto-Retry**: Retries connection 6 times with 3-second intervals
- **Management Endpoints**: Exposes `/actuator/refresh` and `/actuator/gateway/routes`

### Sample App (`sample-app/src/main/resources/bootstrap.yml`)

```yaml
spring:
  application:
    name: sample-app
  cloud:
    config:
      uri: http://localhost:8888
      fail-fast: true
      retry:
        initial-interval: 3000
        max-attempts: 6
```

## API Endpoints

### Config Server
- `GET /gateway/main/gateway.yml` - Get gateway configuration

### Gateway
- `GET /actuator/gateway/routes` - List all active routes
- `POST /actuator/refresh` - Refresh configuration from Config Server
- `GET /api/**` - Proxied to sample-app

### Sample App
- `GET /api/hello` - Returns greeting message
- `GET /api/status` - Returns status message
- `GET /api/health` - Returns health status

## Troubleshooting

### Problem: Config Server fails to start

**Symptom**: Port 8888 already in use or `~/config-repo` not found

**Solution**:
```bash
# Check if port is in use
lsof -i :8888

# Ensure config repo exists
ls -la ~/config-repo/
./setup-config-repo.sh
```

### Problem: Gateway can't connect to Config Server

**Symptom**: Gateway won't start with connection errors

**Solution**:
- Ensure Config Server is running on port 8888
- Check firewall settings
- Verify `bootstrap.yml` has correct `config.uri`

### Problem: Routes not updating after refresh

**Symptom**: Changes committed to Git but gateway still uses old routes

**Solution**:
```bash
# Verify changes are committed
cd ~/config-repo && git log -1

# Check gateway logs for refresh messages
./gradlew :gateway:bootRun | grep -i refresh

# Manually trigger refresh
curl -X POST http://localhost:8080/actuator/refresh

# Verify new routes
curl http://localhost:8080/actuator/gateway/routes
```

### Problem: Sample App not responding through Gateway

**Symptom**: Direct access to Sample App works, but gateway returns 502/503

**Solution**:
```bash
# Verify Sample App is running
curl http://localhost:9090/api/hello

# Check gateway routes configuration
curl http://localhost:8080/actuator/gateway/routes

# View gateway logs for errors
./gradlew :gateway:bootRun

# Verify route predicate matches
# Routes are defined with Path=/api/** in config
```

### Problem: Port conflicts

**Symptom**: Services fail to start due to port already in use

**Solution**:
```bash
# Find what's using the ports
lsof -i :8080  # Gateway
lsof -i :8888  # Config Server
lsof -i :9090  # Sample App

# Kill the process using the port
kill -9 <PID>

# Or change ports in respective application.yml files
```

## Project Dependencies

### Root (build.gradle)
- Spring Boot 3.5.9
- Spring Cloud 2025.0.1
- Gradle Dependency Management

### Config Server
- spring-cloud-config-server
- spring-boot-starter-web

### Gateway
- spring-cloud-starter-gateway
- spring-cloud-starter-config
- spring-boot-starter-web
- spring-boot-starter-actuator

### Sample App
- spring-boot-starter-web
- spring-cloud-starter-config

## Running Tests

```bash
# Run unit tests for all modules
./gradlew test

# Run only config-server tests
./gradlew :config-server:test

# Run integration tests
./test-services.sh  # (after services are running)
```

## Building for Production

```bash
# Build JAR files
./gradlew clean build

# JAR files will be in:
# config-server/build/libs/
# gateway/build/libs/
# sample-app/build/libs/

# Run individual JAR files
java -jar config-server/build/libs/config-server-0.0.1-SNAPSHOT.jar
java -jar sample-app/build/libs/sample-app-0.0.1-SNAPSHOT.jar
java -jar gateway/build/libs/gateway-0.0.1-SNAPSHOT.jar
```

## Adding New Routes

To add new routes to the gateway:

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
        
        - id: new-microservice
          uri: http://localhost:3000
          predicates:
            - Path=/service/**
          filters:
            - StripPrefix=1
```

2. Commit and refresh:

```bash
cd ~/config-repo
git add gateway.yml
git commit -m "Add new microservice route"
curl -X POST http://localhost:8080/actuator/refresh
```

3. Verify the new route:

```bash
curl http://localhost:8080/actuator/gateway/routes
```

## Development Workflow

1. **Local Development**:
   - Start all three services
   - Run `./test-services.sh` to verify setup
   - Develop and test endpoints

2. **Route Changes**:
   - Use `./update-routes.sh` to modify routes
   - Routes reload automatically without restarting gateway

3. **Configuration Changes**:
   - Update YAML files in `~/config-repo`
   - Commit to Git
   - Trigger `curl -X POST http://localhost:8080/actuator/refresh`

4. **Testing New Services**:
   - Add route to gateway configuration
   - Refresh gateway
   - Test with curl or Postman

## Spring Cloud Versions

- **Spring Boot**: 3.5.9
- **Spring Cloud**: 2025.0.1
- **Java Target**: 17+

## Additional Resources

- [Spring Cloud Config Documentation](https://docs.spring.io/spring-cloud-config/docs/current/reference/html/)
- [Spring Cloud Gateway Documentation](https://docs.spring.io/spring-cloud-gateway/docs/current/reference/html/)
- [Spring Boot Documentation](https://docs.spring.io/spring-boot/docs/current/reference/html/)
- [Spring Cloud Dependencies](https://docs.spring.io/spring-cloud/docs/current/reference/html/)

## License

This project is provided as-is for educational and development purposes.

