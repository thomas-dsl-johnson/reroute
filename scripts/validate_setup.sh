#!/bin/bash

# GitLab CI/CD Setup Validation Script for Flutter

echo "Validating CI/CD Setup Requirements..."
echo "========================================"

# Check if we're in a Flutter project
if [ ! -f "pubspec.yaml" ]; then
    echo "[ERROR] Not in a Flutter project directory (pubspec.yaml not found)"
    exit 1
fi

echo "[OK] Flutter project detected"

# Check Flutter installation
if command -v flutter &> /dev/null; then
    echo "[OK] Flutter CLI found"
    flutter --version
else
    echo "[ERROR] Flutter CLI not found in PATH"
    echo "   Please install Flutter: https://docs.flutter.dev/get-started/install"
fi

# Check lcov installation (for coverage)
if command -v lcov &> /dev/null; then
    echo "[OK] lcov found (required for coverage reports)"
    lcov --version
else
    echo "[WARN] lcov not found (coverage reports will fail)"
    echo "   Install with:"
    echo "   - macOS: brew install lcov"
    echo "   - Ubuntu/Debian: sudo apt-get install lcov"
fi

# GitLab Runner check skipped (using shared runners)

# Check if CI/CD file exists
if [ -f ".gitlab-ci.yml" ]; then
    echo "[OK] .gitlab-ci.yml found"
else
    echo "[ERROR] .gitlab-ci.yml not found"
fi

# Check test directory
if [ -d "test" ]; then
    echo "[OK] Test directory found"
    test_count=$(find test -name "*.dart" | wc -l)
    echo "   Found $test_count test files"
else
    echo "[WARN] Test directory not found"
fi

# Validate pubspec.yaml for required dependencies
echo ""
echo "Checking pubspec.yaml..."
if grep -q "flutter_test:" pubspec.yaml; then
    echo "[OK] flutter_test dependency found"
else
    echo "[WARN] flutter_test dependency not found in dev_dependencies"
fi

# Test Flutter commands
echo ""
echo "Testing Flutter commands..."

if flutter doctor > /dev/null 2>&1; then
    echo "[OK] flutter doctor runs successfully"
else
    echo "[ERROR] flutter doctor failed"
fi

if flutter analyze > /dev/null 2>&1; then
    echo "[OK] flutter analyze runs successfully"
else
    echo "[WARN] flutter analyze found issues (check with: flutter analyze)"
fi

if flutter test --help > /dev/null 2>&1; then
    echo "[OK] flutter test command available"
else
    echo "[ERROR] flutter test command failed"
fi

echo ""
echo "SUMMARY:"
echo "========"
echo "If all items show [OK], your setup is ready for CI/CD!"
echo "Items marked with [WARN] are recommended but not critical"
echo "Items marked with [ERROR] must be fixed before CI/CD will work"
echo ""
echo "Next steps:"
echo "1. Push .gitlab-ci.yml to your GitLab repository"
echo "2. Set up a GitLab Runner with 'flutter' tag"
echo "3. Push code to trigger your first pipeline!" 