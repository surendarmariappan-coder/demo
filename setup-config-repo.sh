#!/bin/bash

# Create the config repository directory
mkdir -p ~/config-repo
cd ~/config-repo

# Initialize git repository if not already initialized
if [ ! -d .git ]; then
    git init
    git config user.email "config-repo@example.com"
    git config user.name "Config Repository"
fi

# Create the gateway configuration file
cat > gateway.yml << 'EOF'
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
EOF

# Add and commit
git add gateway.yml
git commit -m "Initial gateway routes configuration"

echo "Config repository initialized at ~/config-repo"

