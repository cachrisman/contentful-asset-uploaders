# Contributing to Contentful Uploaders

Thank you for your interest in contributing to Contentful Uploaders! This document provides guidelines and information for contributors.

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone https://github.com/your-username/contentful-asset-uploaders.git`
3. Create a feature branch: `git checkout -b feature/your-feature-name`
4. Make your changes
5. Test your changes
6. Commit your changes: `git commit -m "Add your feature"`
7. Push to your fork: `git push origin feature/your-feature-name`
8. Create a Pull Request

## Development Setup

### TypeScript/Node.js
```bash
cd ts
npm install
npm run build
npm test
```

### Python
```bash
cd python
pip install -e ".[dev]"
pytest
black contentful_uploader/
isort contentful_uploader/
```

### Ruby
```bash
cd ruby
bundle install
bundle exec rspec
bundle exec rubocop
```

### PHP
```bash
cd php
composer install
composer test
composer cs-fix
```

### C#
```bash
cd csharp
dotnet restore
dotnet build
dotnet test
```

### Java
```bash
cd java
mvn clean install
mvn test
```

## Code Style

Each language implementation follows the standard conventions for that language:

- **TypeScript**: ESLint + Prettier
- **Python**: Black + isort + Flake8
- **Ruby**: RuboCop
- **PHP**: PHP CS Fixer + PHPStan
- **C#**: .NET coding conventions
- **Java**: Maven checkstyle

## Testing Requirements

All contributions must include:

1. **Unit Tests**: Test individual components
2. **Integration Tests**: Test API interactions (use mocks)
3. **Code Coverage**: Maintain or improve existing coverage
4. **Documentation**: Update README files as needed

## Pull Request Guidelines

### Before Submitting

- [ ] All tests pass
- [ ] Code follows style guidelines
- [ ] Documentation is updated
- [ ] Commit messages are clear and descriptive
- [ ] Branch is up to date with main

### PR Description

Include in your PR description:

1. **What**: What changes are you making?
2. **Why**: Why are these changes necessary?
3. **How**: How did you implement the changes?
4. **Testing**: How did you test the changes?

### Example PR Description

```markdown
## What
Add support for custom timeout configuration

## Why
Users need the ability to set custom timeouts for large file uploads

## How
- Added timeout option to UploadOptions
- Updated CLI to accept --timeout flag
- Implemented timeout logic in all language implementations

## Testing
- Added unit tests for timeout configuration
- Tested with large files (>100MB)
- Verified timeout behavior with slow connections
```

## Cross-Language Parity

When adding features or making changes:

1. **Consistency**: Implement the feature in all six languages
2. **Naming**: Use consistent naming conventions across languages
3. **Behavior**: Ensure identical behavior across implementations
4. **Documentation**: Update all relevant README files

## Commit Message Guidelines

Follow conventional commits:

- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation changes
- `style:` Code style changes (formatting, etc.)
- `refactor:` Code refactoring
- `test:` Adding or updating tests
- `chore:` Maintenance tasks

### Examples

```
feat(ts): add custom timeout configuration
fix(python): handle empty directory gracefully
docs: update installation instructions
test(ruby): add integration tests for retry logic
```

## Issue Guidelines

### Reporting Bugs

Include:

1. **Environment**: OS, language version, package versions
2. **Steps to Reproduce**: Detailed steps to reproduce the issue
3. **Expected Behavior**: What should happen
4. **Actual Behavior**: What actually happens
5. **Error Messages**: Full error messages and stack traces

### Requesting Features

Include:

1. **Use Case**: Why is this feature needed?
2. **Proposed Solution**: How should it work?
3. **Alternatives**: What alternatives have you considered?
4. **Cross-Language Impact**: How would this affect all implementations?

## Code Review Process

1. **Automated Checks**: CI must pass
2. **Peer Review**: At least one maintainer approval required
3. **Testing**: Manual testing for significant changes
4. **Documentation**: Verify documentation is updated

## Release Process

Releases are managed by maintainers:

1. Version bump in all language implementations
2. Update CHANGELOG.md
3. Create GitHub release with notes
4. Publish packages (npm, PyPI, RubyGems, etc.)

## Community Guidelines

- Be respectful and inclusive
- Provide constructive feedback
- Help others learn and grow
- Follow the [Code of Conduct](CODE_OF_CONDUCT.md)

## Questions?

- Open a [GitHub Discussion](https://github.com/cachrisman/contentful-asset-uploaders/discussions)
- File an [Issue](https://github.com/cachrisman/contentful-asset-uploaders/issues)
- Check existing documentation in `/docs`

Thank you for contributing! 🎉

