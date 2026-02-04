# GitLab CI/CD Setup Guide for Flutter

## Prerequisites

1. GitLab account with this repository
2. Flutter SDK installed on the runner machine
3. Basic understanding of GitLab CI/CD

## Runner Setup

### 1. Install GitLab Runner

**macOS:**

```bash
sudo curl --output /usr/local/bin/gitlab-runner https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-darwin-amd64
sudo chmod +x /usr/local/bin/gitlab-runner
```

**Windows:**

```powershell
# Download from: https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-windows-amd64.exe
# Rename to gitlab-runner.exe and place in PATH
```

**Linux:**

```bash
curl -L https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh | sudo bash
sudo apt-get install gitlab-runner
```

### 2. Register Your Runner

```bash
sudo gitlab-runner register
```

When prompted, provide:

- **GitLab instance URL:** `https://gitlab.com/`
- **Registration token:** (Get from GitLab → Settings → CI/CD → Runners)
- **Description:** `flutter_runner`
- **Tags:** `flutter`
- **Executor:** `shell`

### 3. Install Dependencies on Runner Machine

Make sure the following are installed on your runner machine:

```bash
# Flutter SDK
# Follow: https://docs.flutter.dev/get-started/install

# lcov (for coverage reports)
# macOS:
brew install lcov

# Ubuntu/Debian:
sudo apt-get install lcov

# Windows:
# Install via WSL or use alternative coverage tools
```

### 4. Start the Runner

```bash
sudo gitlab-runner run
```

## Pipeline Stages

The CI/CD pipeline includes the following stages:

### 1. Lints Stage

- Runs `flutter analyze` to check code quality
- Fails if there are any linting errors

### 2. Tests Stage

- Runs `flutter test --coverage` to execute unit tests
- Generates code coverage reports
- Creates HTML coverage reports
- Stores coverage artifacts

### 3. Build Stage

- **Android Build:**
  - Builds APK and AAB files
  - Uses pipeline ID as build number
  - Stores artifacts for download
- **Web Build:**
  - Builds web version of the app
  - Stores web artifacts

## Pipeline Configuration

The pipeline is configured to run on:

- `main` branch
- `develop` branch  
- Merge requests

## Artifacts

The following artifacts are generated and stored:

- **Coverage reports** (1 week retention)
- **Android APK/AAB files** (1 week retention)
- **Web build files** (1 week retention)

## Usage

1. Push code to trigger the pipeline
2. Monitor pipeline progress in GitLab CI/CD → Pipelines
3. Download artifacts from completed pipeline jobs
4. View coverage reports in the pipeline artifacts

## Troubleshooting

### Common Issues

1. **Runner not picking up jobs:**
   - Check runner is registered and running
   - Verify tags match (`flutter`)
   - Ensure runner has necessary permissions

2. **Flutter command not found:**
   - Ensure Flutter SDK is in PATH on runner machine
   - Test with `flutter --version` on runner

3. **lcov not found:**
   - Install lcov package on runner machine
   - For Windows, consider using WSL or alternative tools

4. **Build failures:**
   - Check Flutter doctor output
   - Ensure all required SDKs are installed
   - Verify Android SDK/tools are properly configured

## Next Steps

Once basic CI/CD is working, you can:

- Add deployment stages
- Integrate with app stores
- Add more comprehensive testing
- Set up notifications
- Configure different environments (staging, production)
