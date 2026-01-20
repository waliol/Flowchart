#!/bin/bash

# Dependency Audit Script for Flowchart Project
# This script performs a comprehensive dependency audit

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Report file
REPORT_FILE="dependency-audit-report-$(date +%Y%m%d-%H%M%S).md"

echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}    Dependency Audit for Flowchart Project${NC}"
echo -e "${BLUE}    $(date)${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

# Initialize report
cat > "$REPORT_FILE" << EOF
# Dependency Audit Report
**Date:** $(date)
**Project:** Flowchart

---

EOF

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to add section to report
add_section() {
    echo -e "\n## $1\n" >> "$REPORT_FILE"
}

# Function to add content to report
add_content() {
    echo "$1" >> "$REPORT_FILE"
}

# ============================================
# NODE.JS / NPM AUDIT
# ============================================
if [ -f "package.json" ]; then
    echo -e "${GREEN}[✓] Found package.json - Running Node.js audits${NC}"
    add_section "Node.js Dependencies"

    # Count dependencies
    if command_exists jq; then
        DEP_COUNT=$(jq '.dependencies | length' package.json 2>/dev/null || echo "N/A")
        DEV_DEP_COUNT=$(jq '.devDependencies | length' package.json 2>/dev/null || echo "N/A")
        echo -e "${BLUE}   Dependencies: ${DEP_COUNT} production, ${DEV_DEP_COUNT} development${NC}"
        add_content "**Total Dependencies:** $DEP_COUNT production, $DEV_DEP_COUNT development"
    fi

    # Security audit
    echo -e "${YELLOW}[→] Running npm audit...${NC}"
    add_section "Security Vulnerabilities (npm audit)"
    if npm audit --audit-level=info > /tmp/npm-audit.txt 2>&1; then
        echo -e "${GREEN}   ✓ No vulnerabilities found${NC}"
        add_content "✅ No vulnerabilities found"
    else
        echo -e "${RED}   ✗ Vulnerabilities detected - see report${NC}"
        add_content '```'
        npm audit >> "$REPORT_FILE" 2>&1 || true
        add_content '```'
    fi

    # Outdated packages
    echo -e "${YELLOW}[→] Checking for outdated packages...${NC}"
    add_section "Outdated Packages"
    if npm outdated > /tmp/npm-outdated.txt 2>&1; then
        echo -e "${GREEN}   ✓ All packages up to date${NC}"
        add_content "✅ All packages are up to date"
    else
        echo -e "${YELLOW}   ⚠ Outdated packages found - see report${NC}"
        add_content '```'
        npm outdated >> "$REPORT_FILE" 2>&1 || true
        add_content '```'
    fi

    # Unused dependencies
    echo -e "${YELLOW}[→] Checking for unused dependencies...${NC}"
    add_section "Unused Dependencies (depcheck)"
    if command_exists npx; then
        npx depcheck > /tmp/depcheck.txt 2>&1 || true
        if grep -q "No depcheck issue" /tmp/depcheck.txt; then
            echo -e "${GREEN}   ✓ No unused dependencies${NC}"
            add_content "✅ No unused dependencies detected"
        else
            echo -e "${YELLOW}   ⚠ Unused dependencies found - see report${NC}"
            add_content '```'
            cat /tmp/depcheck.txt >> "$REPORT_FILE"
            add_content '```'
        fi
    else
        echo -e "${YELLOW}   ⚠ npx not available, skipping depcheck${NC}"
        add_content "⚠️ Skipped (npx not available)"
    fi

    # License check
    echo -e "${YELLOW}[→] Checking licenses...${NC}"
    add_section "License Summary"
    if command_exists npx; then
        add_content '```'
        npx license-checker --summary >> "$REPORT_FILE" 2>&1 || add_content "Failed to generate license report"
        add_content '```'

        # Check for problematic licenses
        add_section "Problematic Licenses Check"
        if npx license-checker --onlyAllow 'MIT;Apache-2.0;BSD-2-Clause;BSD-3-Clause;ISC;0BSD;CC0-1.0;Unlicense' > /tmp/license-check.txt 2>&1; then
            echo -e "${GREEN}   ✓ All licenses are permissive${NC}"
            add_content "✅ All licenses are permissive and compatible"
        else
            echo -e "${RED}   ✗ Potentially problematic licenses found${NC}"
            add_content "⚠️ **Warning:** Some packages may have restrictive licenses"
            add_content '```'
            npx license-checker --exclude 'MIT,Apache-2.0,BSD-2-Clause,BSD-3-Clause,ISC,0BSD,CC0-1.0,Unlicense' >> "$REPORT_FILE" 2>&1 || true
            add_content '```'
        fi
    fi

    # Bundle size analysis
    if [ -d "node_modules" ]; then
        echo -e "${YELLOW}[→] Analyzing bundle size...${NC}"
        add_section "Bundle Size Analysis"
        SIZE=$(du -sh node_modules/ 2>/dev/null | cut -f1)
        echo -e "${BLUE}   node_modules size: ${SIZE}${NC}"
        add_content "**node_modules size:** $SIZE"

        # Top 10 largest packages
        add_content "\n**Top 10 Largest Packages:**"
        add_content '```'
        du -sh node_modules/* 2>/dev/null | sort -rh | head -10 >> "$REPORT_FILE"
        add_content '```'
    fi

else
    echo -e "${YELLOW}[!] No package.json found - skipping Node.js audits${NC}"
fi

# ============================================
# PYTHON AUDIT
# ============================================
if [ -f "requirements.txt" ] || [ -f "Pipfile" ] || [ -f "pyproject.toml" ]; then
    echo -e "${GREEN}[✓] Found Python project - Running Python audits${NC}"
    add_section "Python Dependencies"

    # Security audit with pip-audit
    if command_exists pip-audit; then
        echo -e "${YELLOW}[→] Running pip-audit...${NC}"
        add_section "Security Vulnerabilities (pip-audit)"
        if pip-audit > /tmp/pip-audit.txt 2>&1; then
            echo -e "${GREEN}   ✓ No vulnerabilities found${NC}"
            add_content "✅ No vulnerabilities found"
        else
            echo -e "${RED}   ✗ Vulnerabilities detected - see report${NC}"
            add_content '```'
            cat /tmp/pip-audit.txt >> "$REPORT_FILE"
            add_content '```'
        fi
    else
        echo -e "${YELLOW}   ⚠ pip-audit not installed, skipping (install: pip install pip-audit)${NC}"
    fi

    # Safety check
    if command_exists safety; then
        echo -e "${YELLOW}[→] Running safety check...${NC}"
        add_section "Safety Database Check"
        if safety check > /tmp/safety.txt 2>&1; then
            echo -e "${GREEN}   ✓ No known vulnerabilities${NC}"
            add_content "✅ No known vulnerabilities in Safety DB"
        else
            echo -e "${RED}   ✗ Vulnerabilities found - see report${NC}"
            add_content '```'
            cat /tmp/safety.txt >> "$REPORT_FILE"
            add_content '```'
        fi
    fi

    # Outdated packages
    if command_exists pip; then
        echo -e "${YELLOW}[→] Checking for outdated packages...${NC}"
        add_section "Outdated Python Packages"
        add_content '```'
        pip list --outdated >> "$REPORT_FILE" 2>&1 || add_content "No outdated packages or unable to check"
        add_content '```'
    fi

else
    echo -e "${YELLOW}[!] No Python project files found - skipping Python audits${NC}"
fi

# ============================================
# RUBY AUDIT
# ============================================
if [ -f "Gemfile" ]; then
    echo -e "${GREEN}[✓] Found Gemfile - Running Ruby audits${NC}"
    add_section "Ruby Dependencies (Bundler)"

    if command_exists bundle; then
        # Security audit
        echo -e "${YELLOW}[→] Running bundle audit...${NC}"
        add_section "Security Vulnerabilities (bundle audit)"
        if bundle audit > /tmp/bundle-audit.txt 2>&1; then
            echo -e "${GREEN}   ✓ No vulnerabilities found${NC}"
            add_content "✅ No vulnerabilities found"
        else
            echo -e "${RED}   ✗ Vulnerabilities detected - see report${NC}"
            add_content '```'
            cat /tmp/bundle-audit.txt >> "$REPORT_FILE"
            add_content '```'
        fi

        # Outdated gems
        echo -e "${YELLOW}[→] Checking for outdated gems...${NC}"
        add_section "Outdated Gems"
        add_content '```'
        bundle outdated >> "$REPORT_FILE" 2>&1 || add_content "All gems up to date"
        add_content '```'
    fi
else
    echo -e "${YELLOW}[!] No Gemfile found - skipping Ruby audits${NC}"
fi

# ============================================
# RECOMMENDATIONS
# ============================================
add_section "Recommendations"

echo -e "${YELLOW}[→] Generating recommendations...${NC}"

cat >> "$REPORT_FILE" << 'RECOMMENDATIONS'
### Immediate Actions Required
- [ ] Review and address any HIGH or CRITICAL security vulnerabilities
- [ ] Update packages with known security issues
- [ ] Remove unused dependencies to reduce attack surface

### Short-term Actions (This Week)
- [ ] Update outdated patch versions (x.x.X)
- [ ] Review packages with restrictive licenses
- [ ] Document why each dependency is needed

### Medium-term Actions (This Month)
- [ ] Evaluate outdated minor versions (x.X.x)
- [ ] Consider alternatives for large packages
- [ ] Set up automated dependency updates (Dependabot/Renovate)

### Long-term Actions (This Quarter)
- [ ] Review and plan major version updates (X.x.x)
- [ ] Audit transitive dependencies
- [ ] Establish dependency approval process
- [ ] Schedule regular dependency reviews

### Best Practices
1. **Lock your dependencies** - Commit lock files
2. **Automate security scanning** - Use GitHub Dependabot
3. **Review before updating** - Don't blindly update everything
4. **Test after updates** - Run full test suite
5. **Monitor bundle size** - Track impact on application size
6. **Document decisions** - Why each dependency was chosen

RECOMMENDATIONS

# ============================================
# SUMMARY
# ============================================
echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}[✓] Audit complete!${NC}"
echo -e "${BLUE}   Report saved to: ${REPORT_FILE}${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

# Display quick summary if tools are available
if [ -f "package.json" ]; then
    echo -e "${YELLOW}Quick Summary:${NC}"
    npm audit --audit-level=info 2>&1 | grep -E "found|vulnerabilities" | head -1 || echo "No vulnerabilities found"
fi

echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Review the full report: cat $REPORT_FILE"
echo "2. Address critical and high severity issues first"
echo "3. Update outdated packages: npm update (or equivalent)"
echo "4. Remove unused dependencies"
echo "5. Consider setting up automated security scanning"
echo ""

# Open report in default markdown viewer if available
if command_exists bat; then
    echo -e "${BLUE}Opening report with bat...${NC}"
    bat "$REPORT_FILE"
elif command_exists less; then
    echo -e "${BLUE}Opening report with less...${NC}"
    less "$REPORT_FILE"
fi
