# GitHub Actions Setup Guide

This document provides step-by-step instructions to set up CI/CD for the Python reset script.

## Prerequisites

- GitHub account
- Git repository with the reset script
- Basic understanding of GitHub Actions

## Quick Setup (5 minutes)

### Step 1: Repository Structure

Ensure your repository has this structure:

```
your-repo/
├── reset-python.sh           # Main script
├── test-reset-script.sh      # Test script
├── README.md                 # Documentation
├── .github/
│   └── workflows/
│       └── test.yml          # GitHub Actions workflow
└── .gitignore
```

### Step 2: Files to Commit

```bash
git add reset-python.sh test-reset-script.sh .github/workflows/test.yml README.md
git commit -m "Add Python reset script with CI/CD pipeline"
git push
```

### Step 3: Verify Workflow

1. Go to your GitHub repository
2. Click the "Actions" tab
3. You should see "Python Reset Script Tests"
4. Click it to view the workflow

## Workflow Breakdown

### Triggers

The workflow runs on:

```yaml
on:
  push:
    branches: [ main, develop ]
    paths: [ 'reset-python.sh', 'test-reset-script.sh', '.github/workflows/test.yml' ]
  pull_request:
    branches: [ main, develop ]
  workflow_dispatch:  # Manual trigger
```

**This means:**
- Automatic run on push to `main`/`develop` (if script files changed)
- Automatic run on all pull requests
- Manual trigger via "Run workflow" button

### Jobs

#### 1. **Test Job**
```yaml
- Checkout code
- Make scripts executable
- Run validation tests
- Verify bash syntax
- Run shellcheck (if available)
- Simulate script structure
```

#### 2. **Lint Job**
```yaml
- Shell code quality checks
- Best practice verification
```

#### 3. **Documentation Job**
```yaml
- Verify README exists
- Check for usage documentation
- Assess comment coverage
```

## Customization

### Add Other Branches

Edit `.github/workflows/test.yml`:

```yaml
on:
  push:
    branches: [ main, develop, staging ]  # Add staging
```

### Run on Different Schedules

Add scheduled runs:

```yaml
on:
  schedule:
    # Run every Monday at 00:00 UTC
    - cron: '0 0 * * 1'
```

Full example:
```yaml
on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]
  schedule:
    - cron: '0 0 * * 1'
    - cron: '0 12 * * 3'  # Wednesday noon
  workflow_dispatch:
```

### Run Only on Specific Path Changes

```yaml
on:
  push:
    paths:
      - 'reset-python.sh'
      - '.github/workflows/test.yml'
```

## Manual Workflow Trigger

### From GitHub UI

1. Go to "Actions" tab
2. Select "Python Reset Script Tests"
3. Click "Run workflow"
4. Choose branch
5. Click "Run"

### From Command Line

Use GitHub CLI:

```bash
gh workflow run test.yml --ref main
```

## Viewing Results

### Workflow Run Details

1. Click on a workflow run
2. Expand each job section
3. View logs for each step

### Example Output

```
✅ Scripts are now executable
✅ Bash syntax validation passed
ℹ️  Shellcheck warnings (non-blocking)
✅ Script structure validation complete
✅ GitHub Actions workflow completed successfully!
```

### Handling Failures

If a test fails:

1. Click the failing job
2. Review the error message
3. Fix the issue locally
4. Commit and push
5. Workflow runs automatically

## Advanced Configuration

### Environment Variables

Add secrets and variables:

1. Go to Settings → Secrets and variables → Actions
2. Click "New repository secret"
3. Add variables (e.g., `DEPLOYMENT_URL`)

### Matrix Testing

Test across multiple configurations:

```yaml
strategy:
  matrix:
    os: [ubuntu-22.04, ubuntu-20.04]
    python: ['3.9', '3.10', '3.11']

runs-on: ${{ matrix.os }}

steps:
  - run: echo "Testing Python ${{ matrix.python }}"
```

### Badges

Add workflow status to README:

```markdown
[![Python Reset Script Tests](
  https://github.com/YOUR_USERNAME/YOUR_REPO/actions/workflows/test.yml/badge.svg
)](https://github.com/YOUR_USERNAME/YOUR_REPO/actions/workflows/test.yml)
```

Replace:
- `YOUR_USERNAME` - Your GitHub username
- `YOUR_REPO` - Your repository name

## Best Practices

### 1. **Branch Protection**

Require workflow to pass before merging:

1. Go to Settings → Branches
2. Add rule for `main` branch
3. Check "Require status checks to pass before merging"
4. Select the workflow jobs

### 2. **Notifications**

GitHub sends notifications for:
- Workflow failures
- Workflow successes (if desired)

Configure in your GitHub notification settings.

### 3. **Concurrency**

Prevent duplicate runs:

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
```

### 4. **Caching**

Speed up workflows (if needed later):

```yaml
- uses: actions/cache@v3
  with:
    path: ~/.local
    key: ${{ runner.os }}-local-${{ hashFiles('**/pipenv-requirements.txt') }}
```

### 5. **Secrets Management**

Never hardcode sensitive data:

```yaml
- name: Deploy
  env:
    SECRET_KEY: ${{ secrets.SECRET_KEY }}
  run: ./deploy.sh
```

## Troubleshooting

### Workflow Not Running

**Problem:** Pushed changes but workflow didn't run

**Solutions:**
- Check branch is in `on.push.branches`
- Verify file paths match `paths` filter
- Check `.gitignore` isn't excluding files
- Wait a few seconds (GitHub needs time)

### Workflow Stuck

**Problem:** Workflow running for more than expected

**Solutions:**
- Check for infinite loops in scripts
- View real-time logs
- Cancel workflow and try with `--auto` flag

### Permission Denied

**Problem:** Script fails with permission denied

**Solution:**
Ensure step runs `chmod +x` before executing:

```yaml
- name: Make scripts executable
  run: chmod +x reset-python.sh
```

## Integration Examples

### GitLab CI/CD

Convert to `.gitlab-ci.yml`:

```yaml
test-script:
  image: ubuntu:22.04
  script:
    - apt-get update
    - chmod +x reset-python.sh test-reset-script.sh
    - ./test-reset-script.sh reset-python.sh
```

### Jenkins

Convert to Jenkinsfile:

```groovy
pipeline {
    agent { label 'ubuntu' }

    stages {
        stage('Test') {
            steps {
                sh 'chmod +x reset-python.sh test-reset-script.sh'
                sh './test-reset-script.sh reset-python.sh'
            }
        }
    }
}
```

## Monitoring & Analytics

### View Workflow Statistics

1. Go to "Actions" tab
2. Click "All workflows"
3. Select your workflow
4. View runs history and timing

### Understanding Logs

- **Green checkmark** - Successful job
- **Red X** - Failed job
- **Yellow dot** - In progress
- **Grey dash** - Skipped

## Next Steps

1. ✅ Commit workflow file to repository
2. ✅ Verify workflow runs on first push
3. ✅ Check test results
4. ✅ Add branch protection rules
5. ✅ Configure notifications
6. ✅ Add workflow badge to README

## Resources

- [GitHub Actions Docs](https://docs.github.com/en/actions)
- [Workflow Syntax](https://docs.github.com/en/actions/using-workflows/workflow-syntax-for-github-actions)
- [Ubuntu Runners](https://github.com/actions/runner-images)
- [Actions Marketplace](https://github.com/marketplace?type=actions)

## Support

For issues or questions:

1. Check workflow logs
2. Review this guide
3. Visit GitHub Actions documentation
4. Open an issue in your repository

---

**Last Updated:** February 2026
**Status:** Production Ready ✅
