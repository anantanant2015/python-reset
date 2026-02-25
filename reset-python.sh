#!/bin/bash

# Python Reset Script for Ubuntu
# This script sets up a clean Python environment with pipx and pipenv
# Usage: ./reset-python.sh [--auto]
#   --auto: Run without prompts (automatically answer yes to all)

set -euo pipefail  # Exit on error, undefined variables, and pipe failures

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'  # No Color

# Parse command-line arguments
AUTO_MODE=false
if [[ "${1:-}" == "--auto" ]]; then
    AUTO_MODE=true
fi

# Function to prompt user (respects auto mode)
prompt_user() {
    local prompt_text="$1"
    if [[ "$AUTO_MODE" == true ]]; then
        echo -e "${YELLOW}${prompt_text}${NC} → ${GREEN}yes${NC} (auto mode)"
        return 0
    else
        read -p "${prompt_text} " -r
        if [[ ! $REPLY =~ ^[Yy][Ee][Ss]$ ]]; then
            return 1
        fi
        return 0
    fi
}

echo -e "${GREEN}=== Python Environment Reset ===${NC}"
echo ""

if [[ "$AUTO_MODE" == true ]]; then
    echo -e "${YELLOW}🤖 Running in AUTO mode (all prompts will answer 'yes')${NC}"
    echo ""
else
    echo -e "${YELLOW}📋 Running in INTERACTIVE mode (you'll be asked for confirmation)${NC}"
    echo ""
fi

# Confirmation prompt
if ! prompt_user "⚠️  This script will modify your Python environment. Continue? (yes/no):"; then
    echo "Aborted."
    exit 1
fi

echo ""

# 1. Update system packages
echo -e "${YELLOW}Step 1: Updating system packages...${NC}"
sudo apt update
echo -e "${GREEN}✓ System updated${NC}\n"

# 2. Install core Python packages
echo -e "${YELLOW}Step 2: Installing Python tools...${NC}"
sudo apt install -y python-is-python3 python3-pip python3-venv pipx 2>&1 | grep -v "done\|Processing triggers"
echo -e "${GREEN}✓ Python tools installed${NC}\n"

# 3. Configure pipx PATH
echo -e "${YELLOW}Step 3: Configuring pipx...${NC}"
pipx ensurepath
echo -e "${GREEN}✓ Pipx configured${NC}\n"

# 4. Add pipx to PATH for this session and future sessions
if ! grep -q '\.local/bin' ~/.zshrc 2>/dev/null; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
    echo -e "${GREEN}✓ Added ~/.local/bin to ~/.zshrc (reload terminal or run: source ~/.zshrc)${NC}"
else
    echo -e "${GREEN}✓ ~/.local/bin already in ~/.zshrc${NC}"
fi
export PATH="$HOME/.local/bin:$PATH"
echo ""

# 5. Install Pipenv globally
echo -e "${YELLOW}Step 4: Installing Pipenv...${NC}"
pipx install pipenv --force 2>&1 | tail -n 3
echo -e "${GREEN}✓ Pipenv installed${NC}\n"

# 6. Optional cleanup (prompt user)
echo -e "${YELLOW}Step 5: Optional cleanup${NC}"
if prompt_user "Remove all user-level pip packages? (yes/no):"; then
    echo "Removing user-level pip packages..."
    python3 -m pip list --user --format=freeze 2>/dev/null | xargs -r python3 -m pip uninstall -y 2>&1 | tail -n 3
    echo -e "${GREEN}✓ User packages cleaned${NC}"
else
    echo -e "${GREEN}⊘ Skipped cleanup${NC}"
fi
echo ""

# 7. Verify installations
echo -e "${YELLOW}Step 6: Verifying installations...${NC}"
echo "Python: $(python --version)"
echo "Python3: $(python3 --version)"
echo "Pipx: $(pipx --version)"
echo "Pipenv: $(pipenv --version)"
echo ""

echo -e "${GREEN}✅ Python environment reset complete!${NC}"
echo ""
echo -e "${YELLOW}📌 Next steps:${NC}"
echo "1. Run: source ~/.zshrc  (to reload PATH in current terminal)"
echo "2. Create a new project: pipenv --python 3.x"
echo "3. Activate venv: pipenv shell"
echo ""
echo -e "${YELLOW}💡 Usage tips:${NC}"
echo "   Interactive mode: ./reset-python.sh"
echo "   Automatic mode:   ./reset-python.sh --auto"
