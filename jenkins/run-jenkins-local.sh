#!/bin/bash
# =============================================================================
# Run Jenkins locally using Docker — zero installation needed
# Usage: ./jenkins/run-jenkins-local.sh
# Then open: http://localhost:8080
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'; CYAN='\033[0;36m'; YELLOW='\033[1;33m'; NC='\033[0m'

echo -e "${CYAN}Starting Jenkins locally via Docker...${NC}"

# Create a volume to persist Jenkins data between restarts
docker volume create jenkins-data 2>/dev/null || true

# Run Jenkins
# -p 8080:8080     = Jenkins web UI
# -p 50000:50000   = Jenkins agent communication port
# -v jenkins-data  = Persist Jenkins config and jobs
# -v docker.sock   = Allow Jenkins to run Docker commands (Docker-in-Docker)
docker run -d \
  --name jenkins-local \
  --restart unless-stopped \
  -p 8080:8080 \
  -p 50000:50000 \
  -v jenkins-data:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  jenkins/jenkins:lts-jdk17

echo -e "${YELLOW}Waiting for Jenkins to start (30 seconds)...${NC}"
sleep 30

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  Jenkins is starting!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "  URL: ${CYAN}http://localhost:8080${NC}"
echo ""
echo -e "  Initial admin password:"
docker exec jenkins-local cat /var/jenkins_home/secrets/initialAdminPassword 2>/dev/null \
  || echo "  (still starting, run: docker exec jenkins-local cat /var/jenkins_home/secrets/initialAdminPassword)"
echo ""
echo -e "${YELLOW}  Next steps:${NC}"
echo "  1. Open http://localhost:8080"
echo "  2. Paste the password above"
echo "  3. Install suggested plugins"
echo "  4. Create your admin user"
echo "  5. New Item > Pipeline > paste contents of jenkins/Jenkinsfile"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
