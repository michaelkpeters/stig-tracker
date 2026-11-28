#!/bin/bash
set -e

# STIG Tracker - Proxmox LXC Installer
# Run this on your Proxmox host to create a turnkey LXC container

CTID=${CTID:-$(pvesh get /cluster/nextid)}
HOSTNAME=${HOSTNAME:-stig-tracker}
STORAGE=${STORAGE:-local-lvm}
BRIDGE=${BRIDGE:-vmbr0}
IP=${IP:-dhcp}
MEMORY=${MEMORY:-512}
CORES=${CORES:-1}
DISK=${DISK:-8}

echo "=========================================="
echo "  STIG Tracker - Proxmox LXC Installer"
echo "=========================================="
echo ""
echo "Creating LXC container:"
echo "  CTID:     $CTID"
echo "  Hostname: $HOSTNAME"
echo "  Memory:   ${MEMORY}MB"
echo "  Cores:    $CORES"
echo "  Disk:     ${DISK}GB"
echo "  Network:  $IP"
echo ""

# Download Debian 12 template if not present
echo "[1/6] Ensuring Debian 12 template..."
if ! pveam list $STORAGE | grep -q debian-12-standard; then
    pveam download $STORAGE debian-12-standard_12_amd64.tar.zst
fi

# Create the container
echo "[2/6] Creating LXC container..."
pct create $CTID $(pveam list $STORAGE | grep debian-12-standard | awk '{print $2}') \
    --hostname $HOSTNAME \
    --storage $STORAGE \
    --memory $MEMORY \
    --cores $CORES \
    --rootfs ${DISK} \
    --net0 name=eth0,bridge=$BRIDGE,ip=$IP \
    --features nesting=1 \
    --onboot 1 \
    --start 1

# Wait for container to be ready
echo "[3/6] Waiting for container..."
sleep 5

# Install Docker inside the container
echo "[4/6] Installing Docker..."
pct exec $CTID -- bash -c '
    apt-get update
    apt-get install -y ca-certificates curl gnupg
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(. /etc/os-release && echo VERSION_CODENAME) stable" > /etc/apt/sources.list.d/docker.list
    apt-get update
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin git
'

# Clone and deploy
echo "[5/6] Deploying STIG Tracker..."
pct exec $CTID -- bash -c '
    git clone https://github.com/michaelkpeters/stig-tracker.git /opt/stig-tracker
    cd /opt/stig-tracker
    docker compose up -d --build
'

# Get the container IP
CT_IP=$(pct exec $CTID -- hostname -I | awk '{print $1}')

echo "[6/6] Done!"
echo ""
echo "=========================================="
echo "  STIG Tracker is deployed!"
echo "=========================================="
echo ""
echo "  Access:     http://${CT_IP}:8765"
echo "  Container:  $CTID ($HOSTNAME)"
echo ""
echo "  Default login:"
echo "    Username: admin"
echo "    Password: admin"
echo ""
echo "  To update:"
echo "    pct exec $CTID -- bash -c 'cd /opt/stig-tracker && git pull && docker compose up -d --build'"
echo ""
echo "=========================================="
