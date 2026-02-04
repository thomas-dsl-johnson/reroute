# GitLab CI/CD Setup Validation Script for Flutter (PowerShell)

Write-Host "Validating CI/CD Setup Requirements..." -ForegroundColor Cyan
Write-Host "========================================"

# Check if we're in a Flutter project
if (-not (Test-Path "pubspec.yaml")) {
    Write-Host "[ERROR] Not in a Flutter project directory (pubspec.yaml not found)" -ForegroundColor Red
    exit 1
}

Write-Host "[OK] Flutter project detected" -ForegroundColor Green

# Check Flutter installation
try {
    $null = flutter --version 2>$null
    Write-Host "[OK] Flutter CLI found" -ForegroundColor Green
    flutter --version
} catch {
    Write-Host "[ERROR] Flutter CLI not found in PATH" -ForegroundColor Red
    Write-Host "   Please install Flutter: https://docs.flutter.dev/get-started/install" -ForegroundColor Yellow
}

# Check lcov installation (for coverage)
try {
    $null = lcov --version 2>$null
    Write-Host "[OK] lcov found (required for coverage reports)" -ForegroundColor Green
    lcov --version
} catch {
    Write-Host "[WARN] lcov not found (coverage reports will fail)" -ForegroundColor Yellow
    Write-Host "   Install with WSL or use alternative coverage tools" -ForegroundColor Yellow
}

# GitLab Runner check skipped (using shared runners)

# Check if CI/CD file exists
if (Test-Path ".gitlab-ci.yml") {
    Write-Host "[OK] .gitlab-ci.yml found" -ForegroundColor Green
} else {
    Write-Host "[ERROR] .gitlab-ci.yml not found" -ForegroundColor Red
}

# Check test directory
if (Test-Path "test" -PathType Container) {
    Write-Host "[OK] Test directory found" -ForegroundColor Green
    $testFiles = Get-ChildItem -Path "test" -Filter "*.dart" -Recurse
    Write-Host "   Found $($testFiles.Count) test files"
} else {
    Write-Host "[WARN] Test directory not found" -ForegroundColor Yellow
}

# Validate pubspec.yaml for required dependencies
Write-Host ""
Write-Host "Checking pubspec.yaml..."
$pubspecFile = "pubspec.yaml"
if (Test-Path $pubspecFile) {
    $pubspecContent = Get-Content $pubspecFile -Raw
    if ($pubspecContent -match "flutter_test:") {
        Write-Host "[OK] flutter_test dependency found" -ForegroundColor Green
    } else {
        Write-Host "[WARN] flutter_test dependency not found in dev_dependencies" -ForegroundColor Yellow
    }
} else {
    Write-Host "[ERROR] pubspec.yaml file not found" -ForegroundColor Red
}

# Test Flutter commands
Write-Host ""
Write-Host "Testing Flutter commands..."

try {
    $null = flutter doctor 2>$null
    Write-Host "[OK] flutter doctor runs successfully" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] flutter doctor failed" -ForegroundColor Red
}

try {
    $null = flutter analyze 2>$null
    Write-Host "[OK] flutter analyze runs successfully" -ForegroundColor Green
} catch {
    Write-Host "[WARN] flutter analyze found issues (check with: flutter analyze)" -ForegroundColor Yellow
}

try {
    $null = flutter test --help 2>$null
    Write-Host "[OK] flutter test command available" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] flutter test command failed" -ForegroundColor Red
}

Write-Host ""
Write-Host "SUMMARY:" -ForegroundColor Cyan
Write-Host "========="
Write-Host "If all items show [OK], your setup is ready for CI/CD!"
Write-Host "Items marked with [WARN] are recommended but not critical"
Write-Host "Items marked with [ERROR] must be fixed before CI/CD will work"
Write-Host ""
Write-Host "Next steps:"
Write-Host "1. Push .gitlab-ci.yml to your GitLab repository"
Write-Host "2. Set up a GitLab Runner with 'flutter' tag"
Write-Host "3. Push code to trigger your first pipeline!" 