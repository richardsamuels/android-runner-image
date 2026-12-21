FROM ghcr.io/actions/actions-runner:2.339.1@sha256:c42d2486c3e48af611257202bf1616cceaa916d5b56d5a1c84a5a138d206e84f
USER root
SHELL ["/bin/bash", "-eo", "pipefail", "-c"]
RUN test "$(dpkg --print-architecture)" = amd64 && \
    apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates curl git jq openssh-client python3 python3-venv unzip xz-utils zip zstd \
      binutils build-essential docker.io docker-buildx qemu-system-x86 qemu-utils seabios \
      libpulse0 libxkbfile1 libx11-6 libxext6 libxrender1 libxtst6 libxi6 libxrandr2 \
      libxcomposite1 libxcursor1 libxdamage1 libxfixes3 libxkbcommon0 libxkbcommon-x11-0 \
      libxss1 libgl1 libegl1 libnss3 libasound2t64 libfontconfig1 libsm6 libxcb-cursor0 \
      libxcb-icccm4 libxcb-keysyms1 libxcb-shape0 libxcb-xinerama0 libxcb-randr0 \
      libxcb-xfixes0 libdbus-1-3 libvulkan1 libpng16-16t64 libusb-1.0-0 libtinfo6 libncurses6 && \
    rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/opt/jdk ANDROID_HOME=/opt/android-sdk ANDROID_SDK_ROOT=/opt/android-sdk \
    GRADLE_USER_HOME=/home/runner/.gradle FLATCAR_IMAGE=/opt/flatcar/flatcar.img
ENV PATH="/opt/jdk/bin:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/platform-tools:/opt/android-sdk/emulator:/opt/android-sdk/build-tools/36.0.0:/opt/validation/bin:${PATH}"
RUN --mount=type=bind,source=tools/install.sh,target=/install.sh bash /install.sh
USER runner
WORKDIR /home/runner
RUN --mount=type=bind,source=tools/android.sh,target=/android.sh bash /android.sh
RUN --mount=type=bind,source=tools/gradle.sh,target=/gradle.sh --mount=type=bind,source=tools/gradle-wrapper.properties,target=/gradle-wrapper.properties bash /gradle.sh
RUN --network=none --mount=type=bind,source=tools/check.sh,target=/check.sh bash /check.sh
