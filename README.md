# Python Environment Reset Script

A comprehensive bash script to reset and properly configure your Python environment on Ubuntu/Debian systems with `pipx` and `pipenv`.

## 📋 Features

- ✅ Automatic system package updates
- ✅ Python 3 setup with `python-is-python3` mapping
- ✅ `pipx` installation and configuration for global tools
- ✅ `pipenv` installation for project environments
- ✅ Persistent PATH configuration via `.zshrc`
- ✅ Optional cleanup of user-level pip packages
- ✅ Interactive and automatic modes
- ✅ Comprehensive verification and logging
- ✅ Production-ready with CI/CD support

## 🚀 Quick Start

### Interactive Mode (Default)
```bash
chmod +x reset-python.sh
./reset-python.sh
```

The script will prompt you for:
1. Initial confirmation to modify Python environment
2. Whether to clean up existing user-level pip packages

### Automatic Mode (No Prompts)
```bash
./reset-python.sh --auto
```

Perfect for:
- CI/CD pipelines
- Automated deployments
- Cron jobs
- Unattended systems

## 📦 What Gets Installed

| Package | Purpose |
|---------|---------|
| `python-is-python3` | Maps `python` command to `python3` |
| `python3-pip` | Python package manager |
| `python3-venv` | Virtual environment support |
| `pipx` | Isolated global Python packages |
| `pipenv` | Project-specific environment manager |

## 🔄 Script Steps

1. **Update system packages** - `sudo apt update`
2. **Install Python tools** - Core packages and pipx
3. **Configure pipx** - Add to system PATH
4. **Add to PATH** - Configure `.zshrc` for persistent PATH
5. **Install Pipenv** - Global tool via pipx
6. **Optional cleanup** - Remove user-level pip packages
7. **Verify installations** - Display versions of all tools

## 📝 Virtual Environment Best Practices

### Project Workflow

```bash
# 1. Create a new project
mkdir my_project
cd my_project

# 2. Initialize with specific Python version
pipenv --python 3.10

# 3. Install packages
pipenv install flask requests
pipenv install --dev pytest black

# 4. Activate virtual environment
pipenv shell

# 5. Run code
python script.py

# 6. Deactivate
exit
```

### Key Files Created

- `Pipfile` - Dependency declarations (like requirements.txt but better)
- `Pipfile.lock` - Exact versions locked for reproducibility

### Running Commands Without Activation

```bash
# Run Python script in the venv without activating shell
pipenv run python script.py

# Run tests
pipenv run pytest

# Run linter
pipenv run black .
```

### Updating Dependencies

```bash
# Install a new package
pipenv install package_name

# Update all packages
pipenv update

# Remove a package
pipenv uninstall package_name

# Create lock file for production
pipenv lock --requirements > requirements.txt
```

## 🧪 Testing

Run the test suite to validate the reset script:

```bash
chmod +x test-reset-script.sh
./test-reset-script.sh reset-python.sh
```

### What the Tests Verify

- ✅ Bash syntax validation
- ✅ Script file properties (shebang, executable)
- ✅ Required functions and variables
- ✅ Command availability
- ✅ Argument handling for `--auto` mode
- ✅ PATH configuration
- ✅ Error handling
- ✅ Script structure completeness
- ✅ Documentation presence

## 🔄 GitHub Actions CI/CD

### Setup

1. Commit the script to your GitHub repository:
   ```bash
   git add reset-python.sh test-reset-script.sh .github/workflows/test.yml
   git commit -m "Add Python reset script with CI/CD pipeline"
   git push
   ```

2. The workflow will run automatically on:
   - Push to `main` or `develop` branches
   - Pull requests
   - Manual trigger via "Actions" tab

### Workflow Jobs

**Test Job**
- Runs validation tests
- Checks bash syntax
- Verifies script structure

**Lint Job**
- Shell code quality checks
- Using shellcheck

**Documentation Job**
- Checks for README.md
- Verifies inline documentation

### View Results

1. Go to your GitHub repository
2. Click "Actions" tab
3. Select the workflow run to view results
4. Expand each job to see details

### Trigger Manually

1. Go to "Actions" tab
2. Click "Python Reset Script Tests"
3. Click "Run workflow"
4. Select branch and click "Run"

## ⚙️ Advanced Usage

### Scheduling with Cron

Run the script automatically on a schedule:

```bash
# Add to crontab (edit with: crontab -e)

# Run every Sunday at 2 AM
0 2 * * 0 /path/to/reset-python.sh --auto

# Run daily at 3 AM
0 3 * * * /path/to/reset-python.sh --auto
```

### Automation in Docker

```dockerfile
FROM ubuntu:22.04

COPY reset-python.sh /tmp/
RUN chmod +x /tmp/reset-python.sh && \
    /tmp/reset-python.sh --auto

WORKDIR /app
COPY . .
```

### Integration with Other Tools

```bash
# Create a symlink to a standard location
sudo ln -s /path/to/reset-python.sh /usr/local/bin/reset-python

# Now callable from anywhere
reset-python --auto
```

## 📊 Environment Variables

The script respects these environment variables if set:

- `HOME` - User home directory (default: current user's home)
- `PATH` - System PATH (automatically updated)

## ⚠️ Warnings & Considerations

### What the Cleanup Does

The optional cleanup step removes:
- All packages installed via `pip install --user`
- User-level site-packages in `~/.local/lib/pythonX.Y/site-packages`

**It does NOT affect:**
- System-wide packages in `/usr/lib/pythonX.Y/`
- Project-specific virtual environments
- Pipenv or pipx managed packages

### Before Running Cleanup

1. Backup any important configurations
2. Document manually installed packages: `pip list --user`
3. Consider if you have active projects

### Safe First Run

```bash
# First run: skip cleanup
./reset-python.sh

# Review what was installed
pip list --user

# Second run with cleanup (optional)
./reset-python.sh --auto
```

## 🐛 Troubleshooting

### Shell Integration Issues

If `pipenv` isn't found after running:
```bash
source ~/.zshrc
echo $PATH  # Verify ~/.local/bin is included
```

### Permission Denied

Make the script executable:
```bash
chmod +x reset-python.sh test-reset-script.sh
```

### Sudo Password Prompt

The script uses `sudo` for system package operations. Ensure your user has sudo privileges.

### Pre-existing Installations

The script handles existing installations gracefully:
- If packages are already installed, they're skipped
- PATH is only added if not already present
- Duplicate configurations are avoided

## 📚 Resources

- [Pipenv Documentation](https://pipenv.pypa.io/)
- [Pipx Documentation](https://pipx.pypa.io/)
- [Python Virtual Environments](https://docs.python.org/3/tutorial/venv.html)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)

## 📄 License

MIT

## 🤝 Contributing

Found a bug or want to improve the script?

1. Test your changes locally
2. Run the test suite: `./test-reset-script.sh`
3. Verify both interactive and auto modes work
4. Submit a pull request

## 💡 Tips & Tricks

### Check Installed Versions

```bash
python --version
pipx --version
pipenv --version
```

### List All Pipx Applications

```bash
pipx list
```

### Completely Remove a Project Environment

```bash
cd /path/to/project
pipenv --rm  # Remove virtual environment
rm Pipfile Pipfile.lock  # Remove project files
```

### Share Project Dependencies

```bash
# Generate requirements.txt for team members
pipenv lock --requirements > requirements.txt

# Others can install with standard pip
pip install -r requirements.txt

# Or migrate to pipenv
pipenv install -r requirements.txt
```

## ❓ FAQ

**Q: Why use Pipenv instead of venv directly?**
A: Pipenv combines pip and venv, manages dependencies declaratively, and creates lock files for reproducibility.

**Q: Is it safe to run with --auto in production?**
A: Yes, but test in a staging environment first. The cleanup is optional and interactive.

**Q: Can I use this with fish or bash shells?**
A: Yes, modify the PATH update line to target your shell's config file (`.bashrc`, `.fishrc`, etc.).

**Q: What if I already have Python setup?**
A: The script handles existing installations gracefully and won't duplicate configurations.

---

**Last Updated:** February 2026
**Python Version:** 3.10+
**Ubuntu Version:** 22.04 LTS +
