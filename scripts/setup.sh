#!/bin/bash

# AI Workflow Automation Setup Script
# This script automates the setup process for the AI Workflow Automation system

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check Node.js version
check_node_version() {
    if command_exists node; then
        NODE_VERSION=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
        if [ "$NODE_VERSION" -ge 16 ]; then
            print_success "Node.js version $(node --version) is compatible"
            return 0
        else
            print_error "Node.js version $(node --version) is too old. Version 16+ required."
            return 1
        fi
    else
        print_error "Node.js is not installed"
        return 1
    fi
}

# Function to install n8n
install_n8n() {
    print_status "Installing n8n..."
    
    if command_exists n8n; then
        print_warning "n8n is already installed"
        return 0
    fi
    
    if command_exists npm; then
        npm install -g n8n
        print_success "n8n installed successfully"
    else
        print_error "npm is not installed. Please install Node.js first."
        exit 1
    fi
}

# Function to setup environment file
setup_env_file() {
    print_status "Setting up environment configuration..."
    
    if [ -f ".env" ]; then
        print_warning ".env file already exists. Backing up to .env.backup"
        cp .env .env.backup
    fi
    
    if [ -f "env.example" ]; then
        cp env.example .env
        print_success "Environment file created from template"
        print_warning "Please edit .env file with your actual API credentials"
    else
        print_error "env.example file not found"
        exit 1
    fi
}

# Function to create Docker Compose file
create_docker_compose() {
    print_status "Creating Docker Compose configuration..."
    
    cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  n8n:
    image: n8nio/n8n
    container_name: ai-workflow-n8n
    ports:
      - "5678:5678"
    environment:
      - N8N_BASIC_AUTH_ACTIVE=true
      - N8N_BASIC_AUTH_USER=admin
      - N8N_BASIC_AUTH_PASSWORD=aiworkflow2024
      - N8N_HOST=0.0.0.0
      - N8N_PORT=5678
      - N8N_PROTOCOL=http
      - WEBHOOK_URL=http://localhost:5678/
      - GENERIC_TIMEZONE=UTC
    volumes:
      - n8n_data:/home/node/.n8n
      - ./workflows:/home/node/.n8n/workflows
    restart: unless-stopped
    networks:
      - ai-workflow-network

  # Optional: Add monitoring with Prometheus and Grafana
  prometheus:
    image: prom/prometheus:latest
    container_name: ai-workflow-prometheus
    ports:
      - "9090:9090"
    volumes:
      - ./config/prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus_data:/prometheus
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
      - '--storage.tsdb.path=/prometheus'
      - '--web.console.libraries=/etc/prometheus/console_libraries'
      - '--web.console.templates=/etc/prometheus/consoles'
      - '--storage.tsdb.retention.time=200h'
      - '--web.enable-lifecycle'
    restart: unless-stopped
    networks:
      - ai-workflow-network

  grafana:
    image: grafana/grafana:latest
    container_name: ai-workflow-grafana
    ports:
      - "3000:3000"
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=aiworkflow2024
    volumes:
      - grafana_data:/var/lib/grafana
    restart: unless-stopped
    networks:
      - ai-workflow-network

volumes:
  n8n_data:
  prometheus_data:
  grafana_data:

networks:
  ai-workflow-network:
    driver: bridge
EOF

    print_success "Docker Compose file created"
}

# Function to create Prometheus configuration
create_prometheus_config() {
    print_status "Creating Prometheus configuration..."
    
    mkdir -p config
    
    cat > config/prometheus.yml << 'EOF'
global:
  scrape_interval: 15s
  evaluation_interval: 15s

rule_files:
  # - "first_rules.yml"
  # - "second_rules.yml"

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']

  - job_name: 'n8n'
    static_configs:
      - targets: ['n8n:5678']
    metrics_path: '/metrics'
    scrape_interval: 30s

  - job_name: 'ai-workflow-health'
    static_configs:
      - targets: ['localhost:5678']
    metrics_path: '/health'
    scrape_interval: 60s
EOF

    print_success "Prometheus configuration created"
}

# Function to create systemd service
create_systemd_service() {
    print_status "Creating systemd service for n8n..."
    
    if [ "$EUID" -ne 0 ]; then
        print_warning "Skipping systemd service creation (requires root privileges)"
        return 0
    fi
    
    cat > /etc/systemd/system/n8n.service << 'EOF'
[Unit]
Description=n8n Workflow Automation
After=network.target

[Service]
Type=simple
User=n8n
Group=n8n
WorkingDirectory=/opt/n8n
ExecStart=/usr/bin/n8n start
Restart=always
RestartSec=10
Environment=NODE_ENV=production
Environment=N8N_BASIC_AUTH_ACTIVE=true
Environment=N8N_BASIC_AUTH_USER=admin
Environment=N8N_BASIC_AUTH_PASSWORD=aiworkflow2024

[Install]
WantedBy=multi-user.target
EOF

    # Create n8n user if it doesn't exist
    if ! id "n8n" &>/dev/null; then
        useradd -r -s /bin/false n8n
    fi
    
    # Create n8n directory
    mkdir -p /opt/n8n
    chown n8n:n8n /opt/n8n
    
    # Reload systemd and enable service
    systemctl daemon-reload
    systemctl enable n8n.service
    
    print_success "Systemd service created and enabled"
}

# Function to validate setup
validate_setup() {
    print_status "Validating setup..."
    
    # Check if n8n is accessible
    if command_exists n8n; then
        print_success "n8n is installed and accessible"
    else
        print_error "n8n is not accessible"
        return 1
    fi
    
    # Check if environment file exists
    if [ -f ".env" ]; then
        print_success "Environment file exists"
    else
        print_error "Environment file not found"
        return 1
    fi
    
    # Check if workflows directory exists
    if [ -d "workflows" ]; then
        print_success "Workflows directory exists"
    else
        print_error "Workflows directory not found"
        return 1
    fi
    
    print_success "Setup validation completed"
}

# Function to display next steps
display_next_steps() {
    echo
    print_success "Setup completed successfully!"
    echo
    echo "Next steps:"
    echo "1. Edit .env file with your API credentials:"
    echo "   - OpenAI API Key"
    echo "   - Google Calendar credentials"
    echo "   - Notion API key"
    echo
    echo "2. Start n8n:"
    echo "   - Local: n8n start"
    echo "   - Docker: docker-compose up -d"
    echo "   - Systemd: sudo systemctl start n8n"
    echo
    echo "3. Access n8n interface:"
    echo "   - URL: http://localhost:5678"
    echo "   - Username: admin"
    echo "   - Password: aiworkflow2024"
    echo
    echo "4. Import workflows from the workflows/ directory"
    echo
    echo "5. Configure API credentials in n8n"
    echo
    echo "6. Test the workflows using the testing guide"
    echo
    echo "For more information, see the documentation in docs/"
}

# Main setup function
main() {
    echo "=========================================="
    echo "AI Workflow Automation Setup Script"
    echo "=========================================="
    echo
    
    # Check Node.js version
    if ! check_node_version; then
        print_error "Please install Node.js version 16 or higher"
        exit 1
    fi
    
    # Install n8n
    install_n8n
    
    # Setup environment file
    setup_env_file
    
    # Create Docker Compose file
    create_docker_compose
    
    # Create Prometheus configuration
    create_prometheus_config
    
    # Create systemd service (if running as root)
    create_systemd_service
    
    # Validate setup
    if validate_setup; then
        display_next_steps
    else
        print_error "Setup validation failed"
        exit 1
    fi
}

# Run main function
main "$@"
