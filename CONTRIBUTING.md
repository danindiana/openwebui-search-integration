# Contributing to OpenWebUI Search Integration

Thank you for your interest in contributing! This project aims to make search functionality for OpenWebUI easy to deploy and maintain.

## How to Contribute

### Reporting Issues
- Use the GitHub issue tracker
- Include your environment details (OS, Docker version, etc.)
- Provide steps to reproduce the issue
- Include relevant logs

### Pull Requests
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Test thoroughly (run `./scripts/test-stack.sh`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

### Code Style
- Use clear, descriptive variable names
- Comment complex logic
- Follow existing code patterns
- Test scripts should be executable and include error handling

### Testing
- Run the test suite: `./scripts/test-stack.sh`
- Test health checks: `./scripts/health-check.sh`
- Verify documentation accuracy

### Documentation
- Update README.md for user-facing changes
- Update docs/ for architectural changes
- Include examples in your documentation
- Keep QUICKSTART.md concise and practical

## Development Setup

1. Clone the repository
2. Copy `.env.example` to `.env`
3. Generate a secure master key: `openssl rand -hex 32`
4. Update `.env` with your key
5. Run `./scripts/start-docker.sh`
6. Test with `./scripts/test-stack.sh`

## Areas for Contribution

- Additional auto-discovery methods
- Monitoring and alerting integration
- Backup/restore scripts
- Performance optimization
- Documentation improvements
- Additional search backend support
- Integration examples

## Questions?

Open an issue for discussion before starting major work.

Thank you for contributing! 🎉
