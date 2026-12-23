# CJS QA Automation Framework(s) - Dockerfile
# Multi-stage build for efficient test execution

# Stage 1: Build stage
FROM maven:3.10.3-eclipse-temurin-25 AS build

LABEL maintainer="CJS Consulting, L.L.C"
LABEL description="Selenium Test Automation Framework with Cucumber BDD"
LABEL version="1.0.0"

# Set working directory
WORKDIR /app

# Copy Maven wrapper and pom.xml first (for better caching)
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./

# Download dependencies (this layer will be cached)
# Note: dependency:go-offline may fail for some plugins, continue anyway
# Clear any cached failures first to ensure fresh downloads
# Use 'mvn' directly since the base image already has Maven 3.10.3 installed
RUN rm -rf ~/.m2/repository/org/apache/maven/plugins/maven-compiler-plugin || true
RUN mvn -ntp dependency:go-offline -B || echo "Some dependencies could not be resolved offline"

# Copy source code
COPY src ./src
COPY config ./config
COPY data ./data
COPY xml ./xml

# Copy configuration files
COPY checkstyle-custom.xml checkstyle-suppressions.xml ./

# Build the project (skip tests in build stage)
# Optimized: Added cleanup of Maven cache after build to reduce image size
# Clear cached failures and force update to ensure fresh downloads
# Use 'mvn' directly since the base image already has Maven 3.10.3 installed
RUN rm -rf ~/.m2/repository/org/apache/maven/plugins/maven-compiler-plugin || true \
    && mvn -ntp -U clean package -DskipTests \
    && rm -rf ~/.m2/repository/*/SNAPSHOT \
    && rm -rf ~/.m2/repository/.cache

# Stage 2: Runtime stage
# JDK, not JRE: the ENTRYPOINT runs `./mvnw test`, which recompiles (the runtime ~/.m2 differs from
# the build stage, and docker-compose mounts ./src), and a JRE has no javac.
FROM eclipse-temurin:25-jdk

LABEL maintainer="CJS Consulting, L.L.C"

# Install required utilities and dependencies matching CI/CD environment
# This ensures Docker runs the same way as the pipeline
RUN set -eux; \
    apt-get -o Acquire::Retries=5 -o Acquire::http::Timeout=30 update; \
    apt-get install -y --no-install-recommends \
    curl \
    bash \
    tzdata \
    wget \
    gnupg \
    ca-certificates; \
    # Node.js 26 LTS (for Cypress and Playwright)
    curl -fsSL https://deb.nodesource.com/setup_26.x | bash -; \
    apt-get install -y --no-install-recommends nodejs; \
    npm install -g npm@latest; \
    # Python 3.13 (for Robot Framework) - use python3 if 3.13 not available
    (apt-get install -y --no-install-recommends python3.13 python3.13-venv python3-pip \
    || apt-get install -y --no-install-recommends python3 python3-venv python3-pip); \
    # System dependencies for Cypress and Playwright (matching CI/CD)
    apt-get install -y --no-install-recommends \
    xvfb \
    libgtk2.0-0 \
    libgtk-3-0 \
    libgbm-dev \
    libnotify-dev \
    libnss3 \
    libxss1 \
    libasound2t64 \
    || apt-get install -y --no-install-recommends \
    xvfb \
    libgtk2.0-0 \
    libgtk-3-0 \
    libgbm-dev \
    libnotify-dev \
    libnss3 \
    libxss1 \
    libasound2; \
    # Additional dependencies
    rm -rf /var/lib/apt/lists/*

# Set timezone
ENV TZ=America/Chicago
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# Create app user (don't run as root)
# Use existing group 1000 or create if needed
RUN groupadd -g 1001 appuser || true && \
    useradd -r -u 1001 -g 1001 -m -d /home/appuser appuser || true

# Set working directory
WORKDIR /app

# Copy built artifacts from build stage
COPY --from=build /app/target ./target
COPY --from=build /app/src ./src
COPY --from=build /app/config ./config
COPY --from=build /app/data ./data
COPY --from=build /app/xml ./xml
COPY --from=build /app/pom.xml ./

# Copy Maven wrapper for test execution
COPY --from=build /app/.mvn ./.mvn
COPY --from=build /app/mvnw ./

# Copy Cypress and Playwright directories (needed for test execution)
# Note: These are mounted as volumes in docker-compose.yml, but we copy them here
# for cases where the container is run standalone
COPY cypress ./cypress
COPY playwright ./playwright
# Shared code the Cypress and Playwright specs import from the repo root
COPY lib ./lib
COPY helpers ./helpers
COPY tsconfig.base.json ./

# Installs run as root but tests run as appuser, so keep the Cypress binary and
# Playwright browsers outside /root
ENV CYPRESS_CACHE_FOLDER=/opt/cypress-cache
ENV PLAYWRIGHT_BROWSERS_PATH=/opt/ms-playwright

# Install Cypress dependencies (if package.json exists)
# npm 12 skips install scripts, so download the Cypress binary explicitly
WORKDIR /app/cypress
RUN if [ -f "package.json" ]; then \
        npm ci || echo "Cypress dependencies installation failed, will retry at runtime"; \
        npx cypress install || echo "Cypress binary installation failed, will retry at runtime"; \
        rm -rf /root/.npm /tmp/* || true; \
    else \
        echo "Cypress directory not found, skipping dependency installation"; \
    fi

# Install Playwright dependencies and browsers (if package.json exists)
# Optimized: Added cleanup to reduce layer size
WORKDIR /app/playwright
RUN if [ -f "package.json" ]; then \
        npm ci || echo "Playwright dependencies installation failed, will retry at runtime"; \
        npx playwright install --with-deps chromium || echo "Playwright browser installation failed, will retry at runtime"; \
        rm -rf /root/.npm /root/.cache /tmp/* || true; \
    else \
        echo "Playwright directory not found, skipping dependency installation"; \
    fi

# Install Robot Framework dependencies
# Optimized: Added cleanup to same layer
# Use --break-system-packages for Debian/Ubuntu systems with PEP 668 (externally-managed-environment)
RUN pip3 install --no-cache-dir --break-system-packages \
    robotframework \
    robotframework-seleniumlibrary \
    robotframework-requests 2>&1 || echo "Robot Framework dependencies installation failed, will retry at runtime" \
    && rm -rf /root/.cache/pip \
    && rm -rf /tmp/*

# Return to app directory
WORKDIR /app

# Create directories for test results
# ~/.m2 must exist and belong to appuser so the docker-compose maven-cache volume inherits that owner
RUN mkdir -p target/surefire-reports target/cucumber-reports target/robot-reports target/allure-results /home/appuser/.m2 && \
    chown -R appuser:appuser /app /opt/cypress-cache /opt/ms-playwright /home/appuser/.m2

# Switch to app user
USER appuser

# Environment variables for test execution (matching CI/CD)
ENV SELENIUM_REMOTE_URL=http://selenium-hub:4444/wd/hub
ENV BROWSER=chrome
ENV HEADLESS=false
ENV PARALLEL_THREADS=5
ENV BASE_URL=https://www.google.com
ENV ENVIRONMENT=docker
ENV CI=true
ENV NODE_ENV=test

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:4444/wd/hub/status || exit 1

# Default command: Run all tests
ENTRYPOINT ["./mvnw", "test"]

# Override with specific test if needed
# docker run --rm cjs-qa-tests -Dtest=Scenarios#Google
