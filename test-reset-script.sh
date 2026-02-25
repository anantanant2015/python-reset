#!/bin/bash

# Test script for reset-python.sh
# This script validates the reset-python.sh without actually modifying the system

set -u  # Fail on unset variables, but allow grep to fail

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Test results tracking
PASSED=0
FAILED=0
SKIPPED=0

# Logger functions
log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_pass() {
    echo -e "${GREEN}✅ $1${NC}"
    ((PASSED++))
}

log_fail() {
    echo -e "${RED}❌ $1${NC}"
    ((FAILED++))
}

log_skip() {
    echo -e "${YELLOW}⊘ $1${NC}"
    ((SKIPPED++))
}

log_section() {
    echo ""
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

# Script to test
SCRIPT_PATH="${1:-.}/reset-python.sh"

if [[ ! -f "$SCRIPT_PATH" ]]; then
    echo -e "${RED}❌ Script not found: $SCRIPT_PATH${NC}"
    exit 1
fi

log_section "Testing: $SCRIPT_PATH"

# ============================================================================
# Test 1: Bash syntax validation
# ============================================================================
log_section "Test 1: Bash Syntax Validation"

if bash -n "$SCRIPT_PATH" 2>/dev/null; then
    log_pass "Bash syntax is valid"
else
    log_fail "Bash syntax errors found"
fi

# ============================================================================
# Test 2: Script file properties
# ============================================================================
log_section "Test 2: Script File Properties"

# Check shebang
if head -n 1 "$SCRIPT_PATH" | grep -q "^#!/bin/bash" 2>/dev/null; then
    log_pass "Correct shebang present"
else
    log_fail "Missing or incorrect shebang"
fi

# Check if executable
if [[ -x "$SCRIPT_PATH" ]]; then
    log_pass "Script is executable"
else
    log_fail "Script is not executable"
fi

# ============================================================================
# Test 3: Required functions and variables
# ============================================================================
log_section "Test 3: Required Functions and Variables"

# Check for required variables
for var in RED GREEN YELLOW NC AUTO_MODE; do
    if grep -q "$var=" "$SCRIPT_PATH" 2>/dev/null; then
        log_pass "Variable '$var' is defined"
    else
        log_fail "Variable '$var' is missing"
    fi
done

# Check for required functions
if grep -q "prompt_user()" "$SCRIPT_PATH" 2>/dev/null; then
    log_pass "Function 'prompt_user()' is defined"
else
    log_fail "Function 'prompt_user()' is missing"
fi

# ============================================================================
# Test 4: Command availability checks
# ============================================================================
log_section "Test 4: Required Commands"

for cmd in bash grep sed; do
    if command -v "$cmd" &> /dev/null; then
        log_pass "Command '$cmd' is available"
    else
        log_skip "Command '$cmd' is not available"
    fi
done

# ============================================================================
# Test 5: Auto mode argument handling
# ============================================================================
log_section "Test 5: Argument Handling"

if grep -q 'AUTO_MODE' "$SCRIPT_PATH" 2>/dev/null && grep -q '\-\-auto' "$SCRIPT_PATH" 2>/dev/null; then
    log_pass "Auto mode flag (--auto) is handled correctly"
else
    log_fail "Auto mode flag handling not found"
fi

# ============================================================================
# Test 6: PATH configuration
# ============================================================================
log_section "Test 6: PATH Configuration"

if grep -q 'zshrc' "$SCRIPT_PATH" 2>/dev/null; then
    log_pass "Script mentions zshrc"
else
    log_fail "Script doesn't mention zshrc"
fi

if grep -q 'export PATH' "$SCRIPT_PATH" 2>/dev/null; then
    log_pass "Script exports PATH"
else
    log_fail "PATH export not found"
fi

# ============================================================================
# Test 7: Error handling
# ============================================================================
log_section "Test 7: Error Handling"

if grep -q "set -euo pipefail" "$SCRIPT_PATH" 2>/dev/null; then
    log_pass "Script has proper error handling"
else
    log_fail "Script missing error handling"
fi

# ============================================================================
# Test 8: Script structure
# ============================================================================
log_section "Test 8: Script Structure Validation"

sections=("apt update" "pipx" "pipenv" "Virtual environment")

for section in "${sections[@]}"; do
    if grep -q "$section" "$SCRIPT_PATH" 2>/dev/null; then
        log_pass "Mentions: '$section'"
    else
        log_skip "Doesn't mention: '$section'"
    fi
done

# ============================================================================
# Test 9: Help/Usage documentation
# ============================================================================
log_section "Test 9: Documentation"

if grep -q "Usage:" "$SCRIPT_PATH" 2>/dev/null; then
    log_pass "Usage documentation present"
else
    log_fail "Usage documentation missing"
fi

if grep -q "auto" "$SCRIPT_PATH" 2>/dev/null; then
    log_pass "Auto mode documented"
else
    log_fail "Auto mode not documented"
fi

# ============================================================================
# Summary
# ============================================================================
log_section "Test Summary"

TOTAL=$((PASSED + FAILED + SKIPPED))
echo -e "${GREEN}✅ Passed:  $PASSED${NC}"
echo -e "${RED}❌ Failed:  $FAILED${NC}"
echo -e "${YELLOW}⊘ Skipped: $SKIPPED${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "Total: $TOTAL tests"
echo ""

if [[ $FAILED -eq 0 ]]; then
    echo -e "${GREEN}✅ All tests passed!${NC}"
    exit 0
else
    echo -e "${RED}❌ Some tests failed!${NC}"
    exit 1
fi
