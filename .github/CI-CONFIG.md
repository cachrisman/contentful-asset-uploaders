# CI Configuration System

This project uses a modular CI configuration system where each language directory contains its own `.ci-config.json` file that defines how to build, test, and lint that implementation.

## How It Works

### 1. Language Configuration Files

Each language directory (ts, python, ruby, php, csharp, java) contains a `.ci-config.json` file that specifies:

- **Runtime setup**: Language version, package manager, etc.
- **Commands**: install, build, test, lint, format, type-check

### 2. Simple CI Workflow

The main CI workflow (`ci.yml`) reads these configuration files and runs the commands:

```yaml
jobs:
  build:
    strategy:
      matrix:
        lang: [ts, python, ruby, php, csharp, java]
    steps:
      - uses: actions/checkout@v4
      
      - name: Read config
        id: config
        run: cat ${{ matrix.lang }}/.ci-config.json | jq -r 'to_entries[] | "\(.key)=\(.value)"' >> $GITHUB_OUTPUT
      
      - name: Setup Node.js
        if: contains(steps.config.outputs.setup, 'node')
        uses: actions/setup-node@v4
        with:
          node-version: ${{ steps.config.outputs.node-version }}
          cache: 'pnpm'
      
      - name: Install
        working-directory: ${{ matrix.lang }}
        run: ${{ steps.config.outputs.install }}
      
      - name: Test
        working-directory: ${{ matrix.lang }}
        run: ${{ steps.config.outputs.test }}
```

**That's it!** Each language owns its configuration, and the workflow just reads it.

## Why This Approach?

The runtime setup (Node.js, Python, Ruby, etc.) must happen in the GitHub Actions workflow because that's where GitHub's runner environment is configured. However, **all the language-specific details** (versions, commands, dependencies) are stored in each language's `.ci-config.json` file.

This gives us:
- **Simplicity**: One workflow file, language configs in their own directories
- **Ownership**: Each language team controls their CI configuration
- **Maintainability**: Change build process by editing the language's config file
- **Clarity**: Runtime setup in workflow, commands in language folder

## Configuration File Format

Each `.ci-config.json` file can include the following fields:

### Common Fields

```json
{
  "name": "Language Name",
  "setup": "node|python|ruby|php|dotnet|java",
  "install": "command to install dependencies",
  "build": "command to build (optional)",
  "test": "command to run tests",
  "lint": "command to run linter (optional)",
  "format": "command to check formatting (optional)",
  "type-check": "command to run type checker (optional)"
}
```

### Language-Specific Fields

#### Node.js/TypeScript
```json
{
  "setup": "node",
  "node-version": "18",
  "package-manager": "pnpm",
  "cache": "pnpm"
}
```

#### Python
```json
{
  "setup": "python",
  "python-version": "3.11",
  "cache": "pip",
  "cache-dependency-path": "python/pyproject.toml"
}
```

#### Ruby
```json
{
  "setup": "ruby",
  "ruby-version": "3.2",
  "cache": "bundler"
}
```

#### PHP
```json
{
  "setup": "php",
  "php-version": "8.2",
  "php-extensions": "mbstring, xml, ctype, json, fileinfo",
  "cache": "composer"
}
```

#### C#/.NET
```json
{
  "setup": "dotnet",
  "dotnet-version": "6.0.x"
}
```

#### Java
```json
{
  "setup": "java",
  "java-version": "11",
  "java-distribution": "temurin",
  "cache": "maven"
}
```

## Adding a New Language

To add a new language implementation:

1. **Create a directory** for the new language (e.g., `go/`, `rust/`)

2. **Create `.ci-config.json`** in that directory:
   ```json
   {
     "name": "Go",
     "setup": "go",
     "go-version": "1.21",
     "install": "go mod download",
     "build": "go build ./...",
     "test": "go test ./...",
     "lint": "golangci-lint run"
   }
   ```

3. **Update the CI workflow** to include the new language:
   ```yaml
   matrix:
     lang: [ts, python, ruby, php, csharp, java, go]
   ```

4. **Update `setup-language` action** if needed (for new language runtimes)

## Modifying CI Behavior

### Change a Language's Build Command

Just edit the `.ci-config.json` in that language's directory:

```json
{
  "build": "npm run build:production"
}
```

### Add a New Task

Add the task to `.ci-config.json`:

```json
{
  "security-scan": "npm audit"
}
```

Then add it to the workflow:

```yaml
- name: Security Scan
  uses: ./.github/actions/run-language-task
  with:
    lang: ${{ matrix.lang }}
    task: security-scan
```

### Change Language Version

Update the version in `.ci-config.json`:

```json
{
  "python-version": "3.12"
}
```

## Benefits

1. **Simplicity**: CI workflow is ~100 lines instead of ~200+ lines
2. **Maintainability**: Each language owns its own CI configuration
3. **Consistency**: All languages use the same workflow structure
4. **Flexibility**: Easy to add new languages or modify existing ones
5. **Discoverability**: Configuration is in each language directory, not buried in `.github/workflows/`

## Turborepo Integration

The TypeScript implementation also uses Turborepo for task orchestration:

```yaml
turborepo:
  strategy:
    matrix:
      task: [build, test, lint]
  steps:
    - run: pnpm turbo run ${{ matrix.task }}
```

This provides:
- Intelligent caching across CI runs
- Parallel task execution
- Dependency-aware task ordering

## Caching Strategy

Each language uses its ecosystem's standard caching:

- **pnpm**: Automatic via `cache: 'pnpm'`
- **pip**: Automatic via `cache: 'pip'`
- **bundler**: Automatic via `bundler-cache: true`
- **composer**: Manual caching with `actions/cache`
- **maven**: Automatic via `cache: 'maven'`
- **.NET**: Automatic NuGet package caching

## Local Testing

To test CI configuration changes locally:

1. **Install act** (runs GitHub Actions locally):
   ```bash
   brew install act
   ```

2. **Run a specific job**:
   ```bash
   act -j build --matrix lang:ts
   ```

3. **Test setup action**:
   ```bash
   cd .github/actions/setup-language
   # Review action.yml
   ```

## Troubleshooting

### Task not running?

Check if the task is defined in `.ci-config.json`:
```bash
jq '.test' ts/.ci-config.json
```

### Setup failing?

Verify the setup type matches the action conditions:
```bash
jq '.setup' python/.ci-config.json
```

### Command failing?

Test the command locally in the language directory:
```bash
cd python
pytest
```

## Future Improvements

- [ ] Add support for custom Docker containers
- [ ] Implement artifact uploading (test results, coverage)
- [ ] Add job dependencies between languages
- [ ] Create a validation script for `.ci-config.json` files
- [ ] Add support for conditional task execution (only on main branch, etc.)

