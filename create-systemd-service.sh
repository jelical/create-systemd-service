#!/bin/bash

# Script to create systemd service from arbitrary command line
# Usage: ./create-systemd-service.sh [options]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default values
SERVICE_NAME=""
COMMAND=""
WORKING_DIR=""
USER="root"
DESCRIPTION=""
RESTART_POLICY="on-failure"
ENABLE_SERVICE=false
START_SERVICE=false
INSTALL_LOCATION="/etc/systemd/system"
PRE_COMMANDS=()
ENV_VARS=()
USE_SHELL=false

# Function to print usage
usage() {
    cat << EOF
Usage: $0 -n SERVICE_NAME -c "COMMAND" [options]

Create a systemd service from an arbitrary command line.

Required arguments:
  -n, --name NAME               Service name (without .service extension)
  -c, --command "COMMAND"       Command to execute (full command line)

Optional arguments:
  -d, --description "DESC"      Service description (default: "SERVICE_NAME service")
  -w, --working-dir PATH        Working directory (default: current directory)
  -u, --user USERNAME           User to run service as (default: root)
  -r, --restart POLICY          Restart policy: no|on-success|on-failure|on-abnormal|on-watchdog|on-abort|always
                                (default: on-failure)
  -p, --pre-command "CMD"       Command to run before main command (can be used multiple times)
  -E, --env "KEY=VALUE"         Environment variable (can be used multiple times)
  --shell                       Run command through bash shell (for complex commands with pipes, &&, etc)
  -e, --enable                  Enable service to start on boot
  -s, --start                   Start service immediately after creation
  -h, --help                    Show this help message

Examples:
  # Basic service
  $0 -n myapp -c "/usr/local/bin/myapp --config /etc/myapp.conf"

  # Python app with virtualenv activation
  $0 -n webapp -c "python3 app.py" -u www-data -w /var/www/webapp \\
     -p ". venv/bin/activate" -e -s

  # Multiple pre-commands and environment variables
  $0 -n myapp -c "python app.py" -w /opt/myapp \\
     -p "mkdir -p /var/log/myapp" \\
     -p "chown myuser:myuser /var/log/myapp" \\
     -E "FLASK_ENV=production" \\
     -E "LOG_LEVEL=info" -e -s

  # Service with shell wrapper for complex command
  $0 -n backup -c "cd /data && tar czf backup-\$(date +%Y%m%d).tar.gz * && aws s3 cp ..." \\
     --shell -r on-failure

  # Node.js with nvm/environment setup
  $0 -n nodeapp -c "node server.js" -w /opt/nodeapp -u nodeuser \\
     -E "NODE_ENV=production" \\
     -E "PORT=3000" -e -s

EOF
    exit 1
}

# Function to check if running as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        echo -e "${RED}Error: This script must be run as root${NC}"
        echo "Please run with sudo: sudo $0 $@"
        exit 1
    fi
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--name)
            SERVICE_NAME="$2"
            shift 2
            ;;
        -c|--command)
            COMMAND="$2"
            shift 2
            ;;
        -d|--description)
            DESCRIPTION="$2"
            shift 2
            ;;
        -w|--working-dir)
            WORKING_DIR="$2"
            shift 2
            ;;
        -u|--user)
            USER="$2"
            shift 2
            ;;
        -r|--restart)
            RESTART_POLICY="$2"
            shift 2
            ;;
        -p|--pre-command)
            PRE_COMMANDS+=("$2")
            shift 2
            ;;
        -E|--env)
            ENV_VARS+=("$2")
            shift 2
            ;;
        --shell)
            USE_SHELL=true
            shift
            ;;
        -e|--enable)
            ENABLE_SERVICE=true
            shift
            ;;
        -s|--start)
            START_SERVICE=true
            shift
            ;;
        -h|--help)
            usage
            ;;
        *)
            echo -e "${RED}Error: Unknown option: $1${NC}"
            usage
            ;;
    esac
done

# Validate required arguments
if [[ -z "$SERVICE_NAME" ]]; then
    echo -e "${RED}Error: Service name is required${NC}"
    usage
fi

if [[ -z "$COMMAND" ]]; then
    echo -e "${RED}Error: Command is required${NC}"
    usage
fi

# Validate restart policy
valid_policies=("no" "on-success" "on-failure" "on-abnormal" "on-watchdog" "on-abort" "always")
if [[ ! " ${valid_policies[@]} " =~ " ${RESTART_POLICY} " ]]; then
    echo -e "${RED}Error: Invalid restart policy: $RESTART_POLICY${NC}"
    echo "Valid policies: ${valid_policies[@]}"
    exit 1
fi

# Set default description if not provided
if [[ -z "$DESCRIPTION" ]]; then
    DESCRIPTION="$SERVICE_NAME service"
fi

# Set working directory to current directory if not specified
if [[ -z "$WORKING_DIR" ]]; then
    WORKING_DIR="$(pwd)"
fi

# Check if running as root
check_root

# Verify user exists
if ! id "$USER" &>/dev/null; then
    echo -e "${YELLOW}Warning: User '$USER' does not exist on this system${NC}"
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Create service file path
SERVICE_FILE="${INSTALL_LOCATION}/${SERVICE_NAME}.service"

# Check if service already exists
if [[ -f "$SERVICE_FILE" ]]; then
    echo -e "${YELLOW}Warning: Service file already exists: $SERVICE_FILE${NC}"
    read -p "Overwrite? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
    # Stop and disable existing service if running
    if systemctl is-active --quiet "${SERVICE_NAME}.service"; then
        echo "Stopping existing service..."
        systemctl stop "${SERVICE_NAME}.service"
    fi
    if systemctl is-enabled --quiet "${SERVICE_NAME}.service"; then
        echo "Disabling existing service..."
        systemctl disable "${SERVICE_NAME}.service"
    fi
fi

# Generate the service file
echo -e "${GREEN}Creating systemd service: ${SERVICE_NAME}.service${NC}"
echo "Description: $DESCRIPTION"
echo "Command: $COMMAND"
echo "User: $USER"
echo "Working Directory: $WORKING_DIR"
echo "Restart Policy: $RESTART_POLICY"
if [[ ${#PRE_COMMANDS[@]} -gt 0 ]]; then
    echo "Pre-commands: ${#PRE_COMMANDS[@]}"
fi
if [[ ${#ENV_VARS[@]} -gt 0 ]]; then
    echo "Environment variables: ${#ENV_VARS[@]}"
fi
if [[ "$USE_SHELL" == true ]]; then
    echo "Shell wrapper: enabled"
fi
echo

# Prepare the ExecStart command
if [[ "$USE_SHELL" == true ]]; then
    EXEC_START="/bin/bash -c '$COMMAND'"
else
    EXEC_START="$COMMAND"
fi

cat > "$SERVICE_FILE" << EOF
[Unit]
Description=$DESCRIPTION
After=network.target

[Service]
Type=simple
User=$USER
WorkingDirectory=$WORKING_DIR
EOF

# Add environment variables
if [[ ${#ENV_VARS[@]} -gt 0 ]]; then
    for env_var in "${ENV_VARS[@]}"; do
        echo "Environment=\"$env_var\"" >> "$SERVICE_FILE"
    done
    echo "" >> "$SERVICE_FILE"
fi

# Add pre-commands
if [[ ${#PRE_COMMANDS[@]} -gt 0 ]]; then
    for pre_cmd in "${PRE_COMMANDS[@]}"; do
        if [[ "$USE_SHELL" == true ]]; then
            echo "ExecStartPre=/bin/bash -c '$pre_cmd'" >> "$SERVICE_FILE"
        else
            echo "ExecStartPre=$pre_cmd" >> "$SERVICE_FILE"
        fi
    done
    echo "" >> "$SERVICE_FILE"
fi

cat >> "$SERVICE_FILE" << EOF
ExecStart=$EXEC_START
Restart=$RESTART_POLICY
RestartSec=5s

# Security settings
# Uncomment and adjust as needed:
# NoNewPrivileges=true
# PrivateTmp=true
# ProtectSystem=strict
# ProtectHome=true
# ReadWritePaths=$WORKING_DIR

[Install]
WantedBy=multi-user.target
EOF

echo -e "${GREEN}Service file created: $SERVICE_FILE${NC}"
echo

# Show the created service file
echo "=== Service File Contents ==="
cat "$SERVICE_FILE"
echo "=============================="
echo

# Reload systemd
echo "Reloading systemd daemon..."
systemctl daemon-reload

# Enable service if requested
if [[ "$ENABLE_SERVICE" == true ]]; then
    echo "Enabling service to start on boot..."
    systemctl enable "${SERVICE_NAME}.service"
    echo -e "${GREEN}✓ Service enabled${NC}"
fi

# Start service if requested
if [[ "$START_SERVICE" == true ]]; then
    echo "Starting service..."
    systemctl start "${SERVICE_NAME}.service"
    sleep 2
    if systemctl is-active --quiet "${SERVICE_NAME}.service"; then
        echo -e "${GREEN}✓ Service started successfully${NC}"
    else
        echo -e "${RED}✗ Service failed to start${NC}"
        echo "Check status with: systemctl status ${SERVICE_NAME}.service"
        echo "View logs with: journalctl -u ${SERVICE_NAME}.service -f"
        exit 1
    fi
fi

# Print useful commands
echo
echo "=== Useful Commands ==="
echo "Check status:    systemctl status ${SERVICE_NAME}.service"
echo "Start service:   systemctl start ${SERVICE_NAME}.service"
echo "Stop service:    systemctl stop ${SERVICE_NAME}.service"
echo "Restart service: systemctl restart ${SERVICE_NAME}.service"
echo "Enable on boot:  systemctl enable ${SERVICE_NAME}.service"
echo "Disable on boot: systemctl disable ${SERVICE_NAME}.service"
echo "View logs:       journalctl -u ${SERVICE_NAME}.service -f"
echo "Edit service:    systemctl edit --full ${SERVICE_NAME}.service"
echo "========================"
echo

echo -e "${GREEN}Done!${NC}"
