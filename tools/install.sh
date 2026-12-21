#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
fetch() {
  curl -fsSL --retry 4 "$1" -o "$2"
  echo "$3  $2" | sha256sum -c -
}

mkdir -p "$JAVA_HOME" /opt/flatcar
install -d -o runner -g runner "$ANDROID_HOME"
fetch https://github.com/adoptium/temurin17-binaries/releases/download/jdk-17.0.21.1%2B2/OpenJDK17U-jdk_x64_linux_hotspot_17.0.21.1_2.tar.gz jdk.tgz \
  0b0ac5eab6db6abaec68c9913bcddb31321e5da411c45073d520d9c125e6f7b4
tar xzf jdk.tgz --strip-components=1 -C "$JAVA_HOME"
fetch https://nodejs.org/dist/v26.15.1/node-v26.15.1-linux-x64.tar.xz node.tar.xz \
  382e7f8a496c242fcfa2063d23d7904cb5b0629a6cb059e26548f047511e41ae
tar xJf node.tar.xz --strip-components=1 -C /usr/local
fetch https://github.com/cli/cli/releases/download/v2.108.0/gh_2.108.0_linux_amd64.tar.gz gh.tgz \
  09e70fd99387e52be0194131aafbac111d3404970ccc0a936f77654bba5f691e
tar xzf gh.tgz --strip-components=2 -C /usr/local/bin gh_2.108.0_linux_amd64/bin/gh
fetch https://dl.k8s.io/release/v1.34.0/bin/linux/amd64/kubectl kubectl \
  cfda68cba5848bc3b6c6135ae2f20ba2c78de20059f68789c090166d6abc3e2c
install kubectl /usr/local/bin/
fetch https://github.com/yannh/kubeconform/releases/download/v0.8.0/kubeconform-linux-amd64.tar.gz kubeconform.tgz \
  9bc2bffbf71f261128533edaf912153948b7ff238f9a531ae6d34466ec287883
tar xzf kubeconform.tgz -C /usr/local/bin kubeconform
fetch https://github.com/astral-sh/uv/releases/download/0.14.0/uv-x86_64-unknown-linux-gnu.tar.gz uv.tgz \
  5ef099434875a9c9178db4c6d058b829f9b0619aaf9258ee38dec848acc216b9
tar xzf uv.tgz --strip-components=1 -C /usr/local/bin uv-x86_64-unknown-linux-gnu/uv
uv venv --python /usr/bin/python3 /opt/validation
uv pip install --no-cache --python /opt/validation/bin/python PyYAML==6.0.3 'PyJWT[crypto]==2.15.1'
curl -fsSL --retry 4 https://stable.release.flatcar-linux.net/amd64-usr/4757.2.6/flatcar_production_qemu_image.img -o "$FLATCAR_IMAGE"
echo "6c5b90e19f3afffa9f55b469e9ed9afc2f4fe8d70e243e8eb3ec0a5825da9e4087eb234f1ad118765868ccda153e710fbe09b6f2383b8c64a60598666de3469f  $FLATCAR_IMAGE" | sha512sum -c -
