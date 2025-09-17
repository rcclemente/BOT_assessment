#!/bin/bash

# Setup git hooks for automatic module documentation

echo "Setting up git hooks..."

# Configure git to use local hooks directory
git config core.hooksPath .githooks

echo "✅ Git hooks configured"
echo ""
echo "Install terraform-docs if not already installed:"
echo "  brew install terraform-docs"
echo ""
echo "The pre-commit hook will now auto-generate README.md files for modules in modules/"
