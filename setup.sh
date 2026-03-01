#!/bin/bash
# ~/workspace/github.com/canklefark/ai-skills/setup.sh

SKILLS_DIR="$HOME/workspace/github.com/canklefark/ai-skills"
OPENCODE_SKILLS="$HOME/.config/opencode/skills"
HOMELAB_PATH="$HOME/workspace/git.home.casadelcankle.xyz/canklefark/homelab"
HOMELAB_SKILLS="$HOMELAB_PATH/.opencode/skills"

# Create target directories
mkdir -p "$OPENCODE_SKILLS"
mkdir -p "$HOMELAB_SKILLS"

# Function to symlink a skill
link_skill() {
    local source=$1
    local dest=$2
    local name=$(basename "$source")

    if [ -L "$dest" ]; then
        echo "↺  Already linked: $name"
    elif [ -d "$dest" ]; then
        echo "⚠️  Real directory exists, skipping: $name"
    else
        ln -s "$source" "$dest"
        echo "✓  Linked: $name"
    fi
}

# ─── Global Dev Skills ───────────────────────────────────────────────
echo ""
echo "── Dev Skills ──────────────────────────────"
link_skill "$SKILLS_DIR/development/backend-development" "$OPENCODE_SKILLS/backend-development"
link_skill "$SKILLS_DIR/development/better-auth" "$OPENCODE_SKILLS/better-auth"
link_skill "$SKILLS_DIR/development/github-workflow-automation" "$OPENCODE_SKILLS/github-workflow-automation"
link_skill "$SKILLS_DIR/devops/docker-expert" "$OPENCODE_SKILLS/docker-expert"
link_skill "$SKILLS_DIR/ui/ui-ux-pro-max" "$OPENCODE_SKILLS/ui-ux-pro-max"
link_skill "$SKILLS_DIR/database/database-expert" "$OPENCODE_SKILLS/database-expert"
link_skill "$SKILLS_DIR/database/postgres-expert" "$OPENCODE_SKILLS/postgres-expert"
link_skill "$SKILLS_DIR/database/prisma-expert" "$OPENCODE_SKILLS/prisma-expert"
link_skill "$SKILLS_DIR/database/redis-expert" "$OPENCODE_SKILLS/redis-expert"
link_skill "$SKILLS_DIR/database/sqlite-expert" "$OPENCODE_SKILLS/sqlite-expert"

# ─── Homelab - Ansible Skills ───────────────────────────────────────
echo ""
echo "── Homelab Ansible Skills ──────────────────"
link_skill "$SKILLS_DIR/ansible/ansible" "$HOMELAB_SKILLS/ansible"
link_skill "$SKILLS_DIR/ansible/ansible-fundamentals" "$HOMELAB_SKILLS/ansible-fundamentals"
link_skill "$SKILLS_DIR/ansible/ansible-playbook-design" "$HOMELAB_SKILLS/ansible-playbook-design"
link_skill "$SKILLS_DIR/ansible/ansible-role-design" "$HOMELAB_SKILLS/ansible-role-design"
link_skill "$SKILLS_DIR/ansible/ansible-error-handling" "$HOMELAB_SKILLS/ansible-error-handling"
link_skill "$SKILLS_DIR/ansible/ansible-idempotency" "$HOMELAB_SKILLS/ansible-idempotency"
link_skill "$SKILLS_DIR/ansible/ansible-secrets" "$HOMELAB_SKILLS/ansible-secrets"
link_skill "$SKILLS_DIR/ansible/ansible-testing" "$HOMELAB_SKILLS/ansible-testing"

# ─── Homelab - Infrastructure & Monitoring ──────────────────────────
echo ""
echo "── Homelab Infrastructure Skills ──────────"
link_skill "$SKILLS_DIR/devops/server-management" "$HOMELAB_SKILLS/server-management"
link_skill "$SKILLS_DIR/devops/helm-chart-scaffolding" "$HOMELAB_SKILLS/helm-chart-scaffolding"
link_skill "$SKILLS_DIR/devops/k8s-manifest-generator" "$HOMELAB_SKILLS/k8s-manifest-generator"
link_skill "$SKILLS_DIR/observability/grafana-dashboards" "$HOMELAB_SKILLS/grafana-dashboards"
link_skill "$SKILLS_DIR/observability/prometheus-configuration" "$HOMELAB_SKILLS/prometheus-configuration"

echo ""
echo "✓ Setup complete!"
echo ""
echo "Global skills at: $OPENCODE_SKILLS"
echo "Homelab skills at: $HOMELAB_SKILLS"
