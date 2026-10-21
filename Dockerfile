FROM duplicati/duplicati:2.4.0.1-stable
ARG DEBIAN_FRONTEND=noninteractive

RUN if ! command -v rclone > /dev/null 2>&1; then \
      apt-get update && apt-get install -y --no-install-recommends \
        curl \
        unzip \
        man-db \
      && curl https://rclone.org/install.sh | bash \
      && rm -rf /var/lib/apt/lists/*; \
    fi
