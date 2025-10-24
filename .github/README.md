# GitHub Configuration

This directory contains GitHub Actions workflows and CI/CD configuration.

## Files

- **`workflows/ci.yml`**: Main CI workflow that builds and tests all languages
- **`CI-CONFIG.md`**: Detailed documentation of the CI configuration system
- **`CI-ARCHITECTURE.md`**: Architecture explanation and design philosophy

## Quick Overview

### The CI System

Each language directory contains a `.ci-config.json` file:

```bash
ts/.ci-config.json       # TypeScript config
python/.ci-config.json   # Python config
ruby/.ci-config.json     # Ruby config
php/.ci-config.json      # PHP config
csharp/.ci-config.json   # C# config
java/.ci-config.json     # Java config
```

The CI workflow (`workflows/ci.yml`) reads these configs and:
1. Sets up the appropriate runtime (Node.js, Python, Ruby, etc.)
2. Runs the commands specified in each config (install, build, test, lint)

### Why This Approach?

**Each language owns its CI configuration**, not the centralized workflow.

- Want to change Python version? Edit `python/.ci-config.json`
- Want to change test command? Edit the config file
- Want to add a new language? Add a config file and one line to the matrix

The workflow file handles the runtime setup (which must happen at the GitHub Actions level), but everything else is configured in each language's folder.

## To Modify CI

### Change a Language's Build Process

Edit that language's `.ci-config.json`:

```bash
# Example: Update Python test command
cd python
cat .ci-config.json | jq '.test = "pytest -v --cov"' > .ci-config.json.tmp
mv .ci-config.json.tmp .ci-config.json
```

### Add a New Task

Add it to the config:

```json
{
  "test": "pytest",
  "security-check": "bandit -r contentful_uploader/"
}
```

Then add a step to the workflow:

```yaml
- name: Security Check
  if: steps.config.outputs.security-check != ''
  working-directory: ${{ matrix.lang }}
  run: ${{ steps.config.outputs.security-check }}
```

### Add a New Language

1. Create `newlang/.ci-config.json`
2. Add `newlang` to the matrix in `workflows/ci.yml`
3. Add runtime setup step if it's a new language type (Go, Rust, etc.)

## For More Information

- [CI-CONFIG.md](CI-CONFIG.md) - Detailed configuration guide
- [CI-ARCHITECTURE.md](CI-ARCHITECTURE.md) - Architecture and design decisions

