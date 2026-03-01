#!/usr/bin/env bash
# bootstrap.sh — local orchestration script
# Usage: ./bootstrap.sh
# Runs Terraform to provision EC2, then Ansible to configure it.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TF_DIR="$SCRIPT_DIR/terraform"
ANSIBLE_DIR="$SCRIPT_DIR/ansible"
INVENTORY="$ANSIBLE_DIR/inventory.ini"

# ── Colors ───────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
info()    { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $*"; }
die()     { echo -e "${RED}[ERROR]${NC} $*" >&2; exit 1; }

# ── Preflight checks ─────────────────────────────────────────────────────────
command -v terraform &>/dev/null || die "terraform not installed"
command -v ansible-playbook &>/dev/null || die "ansible-playbook not installed"
command -v aws &>/dev/null || die "aws CLI not installed"

# ── Step 1: Terraform ─────────────────────────────────────────────────────────
info "=== Step 1: Terraform — provisioning EC2 ==="
cd "$TF_DIR"

terraform init -upgrade
terraform validate
terraform apply -auto-approve

# Extract public IP from Terraform output
EC2_IP=$(terraform output -raw instance_public_ip)
info "EC2 instance ready at: $EC2_IP"

# ── Step 2: Build Ansible inventory ──────────────────────────────────────────
info "=== Step 2: Building Ansible inventory ==="
cat > "$INVENTORY" <<EOF
[tunijob]
$EC2_IP ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_rsa

[tunijob:vars]
ansible_python_interpreter=/usr/bin/python3
EOF
info "Inventory written to $INVENTORY"

# ── Step 3: Wait for SSH to be available ─────────────────────────────────────
info "=== Step 3: Waiting for SSH to be ready ==="
MAX_RETRIES=20
for i in $(seq 1 $MAX_RETRIES); do
  if ssh -o StrictHostKeyChecking=no -o ConnectTimeout=5 \
         -i ~/.ssh/id_rsa "ubuntu@$EC2_IP" "exit" 2>/dev/null; then
    info "SSH is ready"
    break
  fi
  warn "SSH not ready yet (attempt $i/$MAX_RETRIES) — waiting 10s..."
  sleep 10
  [[ $i -eq $MAX_RETRIES ]] && die "SSH never became available"
done

# ── Step 4: Ansible ───────────────────────────────────────────────────────────
info "=== Step 4: Ansible — configuring server ==="
cd "$ANSIBLE_DIR"
ansible-playbook -i "$INVENTORY" playbook.yml

info "=== ✅ Deployment complete ==="
echo -e "${GREEN}  App URL: http://$EC2_IP${NC}"
echo -e "${GREEN}  SSH:     ssh -i ~/.ssh/id_rsa ubuntu@$EC2_IP${NC}"
