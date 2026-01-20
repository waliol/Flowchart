# Dependency Audit Quick Reference

## 🚀 Quick Commands

### Node.js / NPM

```bash
# Security audit
npm audit
npm audit --audit-level=moderate
npm audit fix  # Auto-fix if possible

# Check outdated packages
npm outdated

# Update packages
npm update              # Update to latest within package.json constraints
npm update --save-dev   # Update dev dependencies
npm install pkg@latest  # Update specific package to latest

# Find unused dependencies
npx depcheck

# Check licenses
npx license-checker --summary
npx license-checker --onlyAllow 'MIT;Apache-2.0;BSD'

# Bundle size analysis
npx bundlephobia [package-name]
du -sh node_modules/
```

### Python / Pip

```bash
# Security audit
pip-audit
safety check

# Check outdated packages
pip list --outdated

# Update packages
pip install --upgrade [package]
pip install -U -r requirements.txt  # Update all

# View dependency tree
pipdeptree

# Check vulnerabilities in requirements.txt
safety check -r requirements.txt
```

### Ruby / Bundler

```bash
# Security audit
bundle audit

# Check outdated gems
bundle outdated

# Update gems
bundle update [gem]
bundle update  # Update all
```

### Yarn (Alternative to NPM)

```bash
# Security audit
yarn audit
yarn audit --level moderate

# Check outdated
yarn outdated

# Update
yarn upgrade [package]
yarn upgrade-interactive
```

## 🎯 Priority Matrix

| Severity | Action | Timeline |
|----------|--------|----------|
| 🔴 Critical | Fix immediately | 24 hours |
| 🟠 High | Plan fix | 7 days |
| 🟡 Medium | Schedule fix | 30 days |
| 🟢 Low | Next update cycle | 90 days |

## 📋 Pre-Install Checklist

Before adding any dependency:

- [ ] Can I build this in <50 lines?
- [ ] Is it actively maintained? (updated in last 6 months)
- [ ] Does it have >1000 weekly downloads?
- [ ] Is the license compatible? (prefer MIT, Apache, BSD)
- [ ] Is the bundle size acceptable? (<50KB for utilities)
- [ ] Are there any security vulnerabilities?
- [ ] Have I evaluated 2+ alternatives?

## 🚨 Red Flags

**Don't install if:**
- ❌ No updates in >2 years
- ❌ <100 weekly downloads (without good reason)
- ❌ GPL/AGPL license
- ❌ Known security issues
- ❌ >500KB bundle size (without good reason)
- ❌ Duplicates existing functionality

## 💡 Common Replacements

### Heavy → Light

| Heavy (Avoid) | Light (Prefer) | Savings |
|--------------|----------------|---------|
| moment.js | date-fns / native Intl | ~2.8MB |
| lodash | lodash-es + tree-shaking | ~70KB |
| axios | native fetch | ~13KB |
| jquery | vanilla JavaScript | ~87KB |
| request | node-fetch / undici | ~1MB |

### Build Your Own (Often <50 lines)

- UUID generation → `crypto.randomUUID()`
- Query string parsing → `URLSearchParams`
- Debounce/throttle → Simple function
- Deep clone → `structuredClone()`
- Array utilities → Native array methods
- Promise utilities → Native async/await

## 🔍 Investigation Commands

### Check package before installing

```bash
# NPM
npm view [package] version
npm view [package] license
npm view [package] dependencies
npm view [package] homepage

# Package analysis
npx bundlephobia [package]  # Size
npm info [package] repository  # Source code
```

### Check package security record

```bash
# Check for known vulnerabilities
npm audit [package]

# Check on Snyk
# Visit: https://security.snyk.io/package/npm/[package-name]
```

### Analyze what's using a dependency

```bash
# Why is this installed?
npm ls [package]

# Who depends on this?
npm explain [package]  # NPM 7+

# Python
pipdeptree -p [package]
```

## 🛠️ Run Full Audit

```bash
# Quick method
./scripts/audit-dependencies.sh

# Manual method
npm audit --audit-level=info
npm outdated
npx depcheck
npx license-checker --summary
du -sh node_modules/
```

## 📊 Metrics to Track

| Metric | Command | Target |
|--------|---------|--------|
| Total dependencies | `jq '.dependencies \| length' package.json` | <50 |
| Bundle size | `du -sh node_modules/` | <200MB |
| Vulnerabilities | `npm audit --json \| jq '.metadata'` | 0 |
| Outdated | `npm outdated \| wc -l` | <10% |

## 🔄 Update Workflow

### Weekly (Automated)
1. Dependabot creates PRs for patches
2. Review and merge if tests pass

### Monthly (Semi-automated)
1. Review minor version updates
2. Test in staging
3. Merge and deploy

### Quarterly (Manual)
1. Run full audit script
2. Review major versions
3. Plan breaking changes
4. Update and test thoroughly

## 📝 Version Syntax

| Syntax | Example | Meaning |
|--------|---------|---------|
| `1.2.3` | Exact | Only this version |
| `^1.2.3` | Caret | >=1.2.3 <2.0.0 (minor updates) |
| `~1.2.3` | Tilde | >=1.2.3 <1.3.0 (patch updates) |
| `*` | Wildcard | Any version (⚠️ dangerous) |
| `latest` | Latest | Current latest (⚠️ dangerous) |

**Recommendation:** Use `^` for dev dependencies, exact versions for critical production dependencies.

## 🆘 Emergency: Critical Vulnerability

```bash
# 1. Check impact
npm audit
npm ls [vulnerable-package]  # Who uses it?

# 2. Quick fix
npm audit fix  # Try automatic fix first

# 3. If auto-fix fails
npm install [package]@[patched-version]  # Manual update

# 4. If no patch exists
npm uninstall [package]  # Remove if possible
# Or find alternative
# Or implement workaround

# 5. Verify fix
npm audit
npm test
npm run build

# 6. Deploy ASAP
git add package*.json
git commit -m "security: fix critical vulnerability in [package]"
git push
```

## 🔗 Useful Links

- **NPM Audit**: https://docs.npmjs.com/cli/v8/commands/npm-audit
- **Snyk**: https://security.snyk.io/
- **Bundlephobia**: https://bundlephobia.com/
- **GitHub Advisory**: https://github.com/advisories
- **OpenSSF Scorecard**: https://scorecard.dev/
- **Can I Use**: https://caniuse.com/ (for native alternatives)

## 📞 When in Doubt

1. Check the [Dependency Policy](.github/DEPENDENCY_POLICY.md)
2. Run `./scripts/audit-dependencies.sh`
3. Ask in team chat
4. Create issue for review

## 🎓 Learning Resources

- [NPM Security Best Practices](https://docs.npmjs.com/packages-and-modules/securing-your-code)
- [OWASP Dependency Check](https://owasp.org/www-project-dependency-check/)
- [Awesome Node.js Security](https://github.com/lirantal/awesome-nodejs-security)
