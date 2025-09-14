# Contributing to Interior Design E-Commerce Platform

Thank you for your interest in contributing to this project! We welcome contributions from the community.

## 🚀 Getting Started

### Prerequisites
- Java 17+
- Maven 3.6+
- Docker & Docker Compose
- Git

### Development Setup
1. Fork the repository
2. Clone your fork: `git clone https://github.com/YOUR_USERNAME/interior-design-ecommerce.git`
3. Set up development environment: `docker-compose up -d`
4. Build the project: `mvn clean install`

## 📋 Development Guidelines

### Code Style
- Follow Google Java Style Guide
- Use meaningful variable and method names
- Add JavaDoc comments for public methods
- Maximum line length: 120 characters

### Commit Messages
We follow the [Conventional Commits](https://www.conventionalcommits.org/) specification:

```
type(scope): subject

body

footer
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

**Examples:**
```
feat(auth): add JWT token refresh functionality

fix(user): resolve profile update validation issue

docs(readme): update API documentation
```

### Branch Naming
- `feature/feature-name` - New features
- `bugfix/bug-description` - Bug fixes
- `hotfix/critical-fix` - Critical production fixes
- `docs/documentation-update` - Documentation updates

## 🔧 Development Workflow

### 1. Create Feature Branch
```bash
git checkout -b feature/amazing-new-feature
```

### 2. Make Changes
- Write clean, testable code
- Follow existing code patterns
- Add unit tests for new functionality
- Update documentation as needed

### 3. Test Your Changes
```bash
# Run unit tests
mvn test

# Run integration tests
mvn verify

# Test with Docker
docker-compose down && docker-compose up --build
```

### 4. Commit Changes
```bash
git add .
git commit -m "feat(service): add amazing new feature"
```

### 5. Push and Create PR
```bash
git push origin feature/amazing-new-feature
```
Then create a Pull Request from your fork.

## 🧪 Testing Guidelines

### Unit Tests
- Write unit tests for all service methods
- Use Mockito for mocking dependencies
- Aim for >80% code coverage
- Place tests in `src/test/java`

### Integration Tests
- Test API endpoints with realistic data
- Use TestContainers for database testing
- Test security configurations
- Verify JWT token handling

### Test Naming Convention
```java
// Pattern: methodName_condition_expectedResult
@Test
void authenticateUser_withValidCredentials_returnsJwtToken() {
    // Test implementation
}

@Test
void authenticateUser_withInvalidCredentials_throwsAuthenticationException() {
    // Test implementation
}
```

## 📊 Code Review Process

### Before Submitting PR
- [ ] Code compiles without warnings
- [ ] All tests pass
- [ ] Code follows style guidelines
- [ ] Documentation is updated
- [ ] Security considerations addressed
- [ ] Performance impact considered

### PR Requirements
- Clear title and description
- Link to related issues
- Screenshots for UI changes
- Test coverage report
- Security implications noted

### Review Criteria
- **Functionality**: Does it work as intended?
- **Code Quality**: Is it readable and maintainable?
- **Performance**: Are there any performance concerns?
- **Security**: Are there any security vulnerabilities?
- **Testing**: Is it adequately tested?

## 🔒 Security Guidelines

### Sensitive Information
- Never commit passwords, API keys, or secrets
- Use environment variables for configuration
- Add sensitive files to `.gitignore`

### Authentication & Authorization
- Always validate user input
- Use proper JWT token validation
- Implement proper role-based access control
- Log security events appropriately

### Database Security
- Use parameterized queries
- Validate all input data
- Implement proper error handling
- Don't expose internal details in error messages

## 🐛 Bug Reports

### Before Reporting
1. Check existing issues
2. Test with latest version
3. Reproduce in clean environment

### Bug Report Template
```markdown
## Bug Description
Brief description of the bug

## Steps to Reproduce
1. Step one
2. Step two
3. Step three

## Expected Behavior
What should happen

## Actual Behavior
What actually happens

## Environment
- OS: [e.g., Windows 10, macOS 12, Ubuntu 20.04]
- Java Version: [e.g., OpenJDK 17]
- Docker Version: [e.g., 20.10.14]
- Browser: [if applicable]

## Additional Context
Screenshots, logs, or other relevant information
```

## 💡 Feature Requests

### Before Requesting
1. Check existing feature requests
2. Consider if it fits project scope
3. Think about implementation complexity

### Feature Request Template
```markdown
## Feature Description
Clear description of the proposed feature

## Problem Statement
What problem does this solve?

## Proposed Solution
How should this feature work?

## Alternatives Considered
What other approaches were considered?

## Additional Context
Screenshots, mockups, or examples
```

## 🎯 Areas for Contribution

### High Priority
- [ ] Order management service
- [ ] Payment processing integration
- [ ] Email notification system
- [ ] File upload service (AWS S3)
- [ ] Search and filtering improvements

### Medium Priority
- [ ] Admin dashboard
- [ ] Performance optimizations
- [ ] Monitoring and logging enhancements
- [ ] API rate limiting
- [ ] Caching implementation

### Documentation
- [ ] API documentation improvements
- [ ] Deployment guides
- [ ] Architecture diagrams
- [ ] Performance tuning guides
- [ ] Security best practices

## 📞 Getting Help

### Community Support
- **GitHub Discussions**: For general questions and ideas
- **GitHub Issues**: For bug reports and feature requests
- **Stack Overflow**: Tag questions with `interior-design-ecommerce`

### Development Questions
- Check existing documentation first
- Search closed issues for similar problems
- Create detailed GitHub issue if needed

## 🏆 Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes for significant contributions
- GitHub contributors graph

## 📜 License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing to the Interior Design E-Commerce Platform! 🎉