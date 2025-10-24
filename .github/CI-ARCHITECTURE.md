# CI Architecture

## Design Philosophy

**Configuration lives with the code, not in centralized CI files.**

## Structure

```
contentful-asset-uploaders/
├── .github/
│   └── workflows/
│       └── ci.yml          ← Single workflow, reads configs
├── ts/
│   └── .ci-config.json     ← TypeScript CI config
├── python/
│   └── .ci-config.json     ← Python CI config
├── ruby/
│   └── .ci-config.json     ← Ruby CI config
├── php/
│   └── .ci-config.json     ← PHP CI config
├── csharp/
│   └── .ci-config.json     ← C# CI config
└── java/
    └── .ci-config.json     ← Java CI config
```

## How It Works

### 1. Each Language Owns Its Config

Example `ts/.ci-config.json`:
```json
{
  "name": "TypeScript/Node.js",
  "setup": "node",
  "node-version": "18",
  "cache": "pnpm",
  "install": "pnpm install",
  "build": "pnpm build",
  "test": "pnpm test",
  "lint": "pnpm lint"
}
```

### 2. Workflow Reads Configs Dynamically

The CI workflow:
1. Runs in a matrix for all languages: `[ts, python, ruby, php, csharp, java]`
2. Reads each language's `.ci-config.json`
3. Sets up the runtime based on `setup` field
4. Runs commands from the config

### 3. Language-Specific Setup is Conditional

```yaml
- name: Setup Python
  if: contains(steps.config.outputs.setup, 'python')
  uses: actions/setup-python@v5
  with:
    python-version: ${{ steps.config.outputs.python-version }}
```

Only runs for languages where `"setup": "python"`.

## Why Runtime Setup is in the Workflow

**Q: Why is language-specific setup (Node.js, Python, etc.) in `.github/workflows/ci.yml` instead of each language folder?**

**A:** Because GitHub Actions requires runner environment setup to happen at the workflow level. You can't install Node.js or Python from within a shell script in the language folder - it must be done via GitHub Actions' `uses:` syntax.

**What IS in each language folder:**
- Version requirements (`"python-version": "3.11"`)
- Commands to run (`"install": "pip install -e .[dev]"`)
- What to cache (`"cache": "pip"`)

**What MUST be in the workflow:**
- The actual `uses: actions/setup-python@v5` step
- The conditional logic for which language to set up
- The GitHub Actions syntax for caching

## Benefits

✅ **One workflow file** - Easy to understand the full CI process  
✅ **Config per language** - Each team controls their own settings  
✅ **No duplication** - Commands defined once in config  
✅ **Easy to extend** - Add a new language = add config + matrix entry  
✅ **Version control** - Config changes are tracked with the code

## To Modify a Language's CI

Just edit that language's `.ci-config.json`:

```bash
# Update Python version
jq '.["python-version"] = "3.12"' python/.ci-config.json > tmp && mv tmp python/.ci-config.json

# Change test command
jq '.test = "pytest -v"' python/.ci-config.json > tmp && mv tmp python/.ci-config.json
```

No need to touch `.github/workflows/ci.yml`!

## To Add a New Language

1. Create `newlang/.ci-config.json`:
```json
{
  "name": "Go",
  "setup": "go",
  "go-version": "1.21",
  "install": "go mod download",
  "test": "go test ./..."
}
```

2. Add to workflow matrix:
```yaml
matrix:
  lang: [ts, python, ruby, php, csharp, java, newlang]
```

3. Add setup step in workflow (one-time):
```yaml
- name: Setup Go
  if: contains(steps.config.outputs.setup, 'go')
  uses: actions/setup-go@v5
  with:
    go-version: ${{ steps.config.outputs.go-version }}
```

## Trade-offs

### What We Gain
- Configuration lives with the code
- Easy to modify per-language settings
- Clear ownership boundaries

### What We Accept
- Runtime setup steps are still in the workflow (but driven by config)
- Some repetition in the workflow (but generic/reusable)
- Need to add a setup step when adding a new language type

### Why This is Better Than Alternatives

**Alternative 1: All config in workflow**
- ❌ Hard to maintain
- ❌ Language teams can't easily change their CI
- ❌ Harder to see what's different between languages

**Alternative 2: Complex reusable actions**
- ❌ Abstracts away what's actually happening
- ❌ Harder to debug
- ❌ Still needs language-specific logic somewhere

**Our approach: Config in language folders, workflow reads it**
- ✅ Simple and explicit
- ✅ Easy to understand and modify
- ✅ Best of both worlds

