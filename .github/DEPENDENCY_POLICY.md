# Dependency Policy

## Purpose
This document defines the policy for adding, updating, and removing dependencies in the Flowchart project.

## Core Principles

### 1. Minimize Dependencies
- Start with native/built-in solutions
- Only add dependencies that provide significant value
- Prefer small, focused packages over large frameworks
- Question every new dependency

### 2. Security First
- All dependencies must pass security audits
- Critical vulnerabilities must be addressed within 24 hours
- High vulnerabilities must be addressed within 7 days
- Enable automated security scanning

### 3. Quality Standards
- Active maintenance (updated within last 6 months)
- Good documentation
- Comprehensive test coverage
- Compatible license (MIT, Apache 2.0, BSD preferred)
- Strong community support (>1000 weekly downloads for public packages)

### 4. Performance Awareness
- Consider bundle size impact
- Evaluate runtime performance
- Support tree-shaking where applicable
- Monitor and optimize total bundle size

## Adding a Dependency

### Before Adding

Complete this checklist:

- [ ] **Necessity**: Is this absolutely necessary, or can it be built in <50 lines?
- [ ] **Alternatives**: Have at least 2 alternatives been evaluated?
- [ ] **Size**: Is the bundle size impact acceptable (<50KB for utilities)?
- [ ] **Maintenance**: Last updated within 6 months?
- [ ] **Security**: No known vulnerabilities?
- [ ] **License**: Compatible with project license?
- [ ] **Popularity**: >1000 weekly downloads (or justified reason)?

### Decision Template

Create an issue using this template:

```markdown
## Dependency Addition Request: [Package Name]

### Basic Information
- Package: [npm/pip/gem package name]
- Version: [proposed version]
- License: [license type]
- Size: [bundle size impact]
- Weekly Downloads: [from npm/etc]
- Last Updated: [date]

### Justification
**Problem to Solve:**
[Describe what problem this solves]

**Why Not Build It:**
[Explain why we shouldn't implement this ourselves]

**Alternatives Considered:**
1. [Alternative 1] - Rejected because: [reason]
2. [Alternative 2] - Rejected because: [reason]
3. Build ourselves - Rejected because: [reason]

### Due Diligence
- [ ] Security audit passed (npm audit / pip-audit)
- [ ] License is compatible
- [ ] Package is actively maintained
- [ ] Documentation is adequate
- [ ] Test coverage is >70%
- [ ] No critical GitHub issues
- [ ] Bundle size impact is acceptable

### Impact Analysis
**Bundle Size Impact:** [X KB]
**Performance Impact:** [description or N/A]
**Breaking Changes Risk:** [Low/Medium/High]

### Usage Plan
**Where it will be used:**
[List specific files/modules]

**Alternatives if deprecated:**
[What we'll do if this package is abandoned]

**Update Strategy:**
[How we'll handle major version updates]

### Approval
- [ ] Reviewed by: [Name]
- [ ] Approved by: [Tech Lead]
- [ ] Added to project: [Date]
```

### Automatic Approval

These changes don't require the full process:

- Patch version updates (x.x.X) with no breaking changes
- Security patches
- Updates to dev dependencies that don't affect production

## Updating Dependencies

### Update Frequency

- **Security patches**: Immediate
- **Patch versions**: Weekly review
- **Minor versions**: Monthly review
- **Major versions**: Quarterly evaluation

### Update Process

1. **Check Release Notes**
   - Review changelog for breaking changes
   - Understand new features and fixes
   - Check deprecation notices

2. **Test Thoroughly**
   ```bash
   npm update [package]  # or equivalent
   npm test
   npm run build
   npm run e2e  # if applicable
   ```

3. **Verify Impact**
   - Check bundle size didn't significantly increase
   - Run performance benchmarks
   - Review console for new warnings

4. **Document Changes**
   - Update CHANGELOG.md if user-facing impact
   - Note any configuration changes needed
   - Update documentation if API changed

## Removing Dependencies

### When to Remove

Remove a dependency if:
- No longer used in the codebase
- Abandoned by maintainer (>1 year no updates)
- Better alternative available
- Can be replaced with <50 lines of code
- Has persistent security issues

### Removal Process

1. **Verify Not Used**
   ```bash
   npx depcheck  # for Node.js
   # Or search codebase
   ```

2. **Plan Removal**
   - Identify all usage locations
   - Plan replacement (native code, alternative, etc.)
   - Estimate effort

3. **Remove and Test**
   ```bash
   npm uninstall [package]
   npm test
   npm run build
   ```

4. **Document**
   - Add to CHANGELOG.md
   - Update relevant documentation
   - Note replacement in commit message

## Dependency Review Process

### Quarterly Audit

Every quarter, review all dependencies:

1. **Run Audit Script**
   ```bash
   ./scripts/audit-dependencies.sh
   ```

2. **Review Report**
   - Address all security vulnerabilities
   - Identify outdated packages
   - Find unused dependencies
   - Check license compliance

3. **Create Action Plan**
   - Prioritize by severity and impact
   - Assign owners
   - Set deadlines
   - Track in project board

4. **Execute and Verify**
   - Make updates
   - Run tests
   - Deploy to staging
   - Monitor for issues

### Automated Checks

Enable these automated checks:

1. **GitHub Dependabot**
   - Configure `.github/dependabot.yml`
   - Auto-create PRs for updates
   - Enable security updates

2. **CI/CD Pipeline**
   - Run `npm audit` on every PR
   - Check license compliance
   - Monitor bundle size changes
   - Fail build on high/critical vulnerabilities

3. **Pre-commit Hooks**
   - Verify no new vulnerabilities introduced
   - Check package-lock.json is committed

## Red Flags

🚩 **Do not add** dependencies that:

- Haven't been updated in >2 years
- Have <100 weekly downloads (without strong justification)
- Have GPL/AGPL licenses (unless approved by legal)
- Have unresolved critical security issues
- Depend on deprecated packages
- Have >10 open critical issues
- Bundle >500KB (without strong justification)
- Duplicate existing functionality

## Exceptions

Exceptions to this policy require:

1. Written justification
2. Tech lead approval
3. Documentation in project wiki
4. Mitigation plan for risks

Example exception:
```markdown
## Exception: Using [Package X]

**Why exception needed:**
[Business justification]

**Risks:**
- [Risk 1]
- [Risk 2]

**Mitigation:**
- [How we'll handle Risk 1]
- [How we'll handle Risk 2]

**Review date:** [When we'll re-evaluate]

**Approved by:** [Name, Date]
```

## License Compatibility

### Preferred Licenses (No approval needed)
- MIT
- Apache 2.0
- BSD (2-Clause, 3-Clause)
- ISC
- CC0-1.0
- Unlicense

### Requires Review
- LGPL (case-by-case)
- MPL 2.0 (case-by-case)
- EPL (case-by-case)

### Not Permitted
- GPL 2.0/3.0 (viral, incompatible)
- AGPL (viral, incompatible)
- SSPL (not OSI-approved)
- Proprietary/Commercial (without license)
- WTFPL (no patent protection)

## Emergency Procedures

### Critical Vulnerability Discovered

1. **Immediate Assessment** (within 1 hour)
   - Is the vulnerable code path used?
   - Is it exploitable in our context?
   - What's the blast radius?

2. **Immediate Actions** (within 24 hours)
   ```bash
   # Check for patch
   npm audit fix

   # If no patch, check for alternative
   # If no alternative, remove feature or implement workaround

   # Deploy fix ASAP
   ```

3. **Communication**
   - Notify team immediately
   - Document in incident log
   - Post-mortem within 1 week

4. **Prevention**
   - Add to test suite
   - Update dependencies
   - Review monitoring

## Resources

- [NPM Audit Docs](https://docs.npmjs.com/cli/v8/commands/npm-audit)
- [Snyk Vulnerability DB](https://security.snyk.io/)
- [OWASP Dependency Check](https://owasp.org/www-project-dependency-check/)
- [OpenSSF Best Practices](https://bestpractices.coreinfrastructure.org/)

## Policy Review

This policy should be reviewed and updated:
- Annually at minimum
- When major incidents occur
- When technology stack changes
- When team size changes significantly

**Last Updated:** 2026-01-20
**Next Review:** 2027-01-20
**Policy Owner:** [To be assigned]
