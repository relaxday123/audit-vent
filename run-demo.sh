#!/bin/bash

# InvenAudit Full Stack Demo Launcher
# This script starts the full InvenAudit stack: Backend + Mobile Web + All Services

set -e

COMMAND=${1:-up}
BUILD=${2:---nobuild}
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

print_header() {
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║          InvenAudit Full Stack Demo Launcher                  ║"
    echo "║  https://github.com/invenaudit/invenaudit                     ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
}

show_usage() {
    echo "Usage: ./run-demo.sh [command] [options]"
    echo ""
    echo "Commands:"
    echo "  up       - Start all services (default)"
    echo "  down     - Stop all services"
    echo "  logs     - Show container logs"
    echo "  restart  - Restart all services"
    echo "  clean    - Remove all containers and volumes (WARNING: data loss)"
    echo ""
    echo "Options:"
    echo "  --build  - Rebuild Docker images before starting"
    echo "  --nobuild - Don't rebuild (default)"
    echo ""
    echo "Examples:"
    echo "  ./run-demo.sh                # Start demo"
    echo "  ./run-demo.sh up --build     # Rebuild images and start"
    echo "  ./run-demo.sh logs           # Show logs"
    echo "  ./run-demo.sh down           # Stop all services"
}

start_stack() {
    echo "Starting InvenAudit stack..."

    export APP_JWT_SECRET="my-demo-secret-key-change-in-production-at-least-256-bits-long-for-hs256"

    if [ "$BUILD" == "--build" ]; then
        echo "Building Docker images (this may take 5-10 minutes)..."
        docker-compose -f "$SCRIPT_DIR/docker-compose.yml" up -d --build
    else
        docker-compose -f "$SCRIPT_DIR/docker-compose.yml" up -d
    fi

    echo ""
    echo "✓ Stack started successfully!"
    echo ""
    show_access_info
}

stop_stack() {
    echo "Stopping InvenAudit stack..."
    docker-compose -f "$SCRIPT_DIR/docker-compose.yml" down
    echo "✓ Stack stopped."
}

show_logs() {
    docker-compose -f "$SCRIPT_DIR/docker-compose.yml" logs -f
}

restart_stack() {
    echo "Restarting InvenAudit stack..."
    docker-compose -f "$SCRIPT_DIR/docker-compose.yml" restart
    echo "✓ Stack restarted."
    echo ""
    show_access_info
}

clean_stack() {
    echo "WARNING: This will delete all containers and volumes (data loss)!"
    read -p "Type 'yes' to confirm: " confirm
    if [ "$confirm" == "yes" ]; then
        docker-compose -f "$SCRIPT_DIR/docker-compose.yml" down -v
        echo "✓ Stack cleaned."
    else
        echo "Cancelled."
    fi
}

show_access_info() {
    echo "=========================================================="
    echo "Access the application:"
    echo ""
    echo "  Backend API:        http://localhost:8080/api/v1"
    echo "  Swagger UI:         http://localhost:8080/swagger-ui.html"
    echo "  PostgreSQL:         localhost:5432 (user: invenaudit)"
    echo "  RabbitMQ:           http://localhost:15672 (guest/guest)"
    echo ""
    echo "Run Flutter Mobile App (in another terminal):"
    echo "  cd mobile"
    echo "  flutter run -d web"
    echo "  Then open: http://localhost:55432"
    echo ""
    echo "Demo Accounts:"
    echo "  Admin:       admin / admin123"
    echo "  Warehouse:   warehouse / wh123"
    echo "  Auditor:     auditor / audit123"
    echo "  Accountant:  accountant / acc123"
    echo "  Sales:       sales / sales123"
    echo ""
    echo "Useful Commands:"
    echo "  View logs:     ./run-demo.sh logs"
    echo "  Restart:       ./run-demo.sh restart"
    echo "  Stop:          ./run-demo.sh down"
    echo "=========================================================="
}

# Check if docker and docker-compose are available
if ! command -v docker &> /dev/null; then
    echo "Error: Docker not found!"
    echo "Please install Docker from https://www.docker.com/products/docker-desktop"
    exit 1
fi

if ! command -v docker-compose &> /dev/null; then
    echo "Error: docker-compose not found!"
    echo "Please install Docker Compose: https://docs.docker.com/compose/install/"
    exit 1
fi

print_header

# Execute command
case "$COMMAND" in
    up)
        start_stack
        ;;
    down)
        stop_stack
        ;;
    logs)
        show_logs
        ;;
    restart)
        restart_stack
        ;;
    clean)
        clean_stack
        ;;
    *)
        show_usage
        ;;
esac
