#!/bin/bash

set -e

architecture=$(uname -m)
case "$architecture" in
    x86_64) kubectl_arch=amd64 ;;
    aarch64|arm64) kubectl_arch=arm64 ;;
    *)
        echo "Unsupported architecture: $architecture" >&2
        exit 1
        ;;
esac

kubectl_version=$(curl -fsSL https://dl.k8s.io/release/stable.txt)
curl -fsSLO "https://dl.k8s.io/release/${kubectl_version}/bin/linux/${kubectl_arch}/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
rm kubectl

kubectl version --client
