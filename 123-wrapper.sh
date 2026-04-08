#!/bin/bash

IMAGE_NAME="lotus123-linux"
TAG="latest"

# Check if docker is available
if ! command -v docker &> /dev/null; then
    echo "Docker is required to run Lotus 1-2-3 on this platform."
    echo "Please install Docker and ensure it's in your PATH."
    exit 1
fi

# Check if the image exists
if ! docker image inspect "${IMAGE_NAME}:${TAG}" &> /dev/null; then
    echo "Lotus 1-2-3 Docker image not found. Building it now..."
    # Determine the directory where this script is located
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"

    if [ ! -f "${SCRIPT_DIR}/Dockerfile" ]; then
        echo "Error: Dockerfile not found in ${SCRIPT_DIR}"
        exit 1
    fi

    docker build -t "${IMAGE_NAME}:${TAG}" "${SCRIPT_DIR}"
    if [ $? -ne 0 ]; then
        echo "Failed to build the Docker image."
        exit 1
    fi
fi

# Run the container with the current working directory mounted
exec docker run --rm -it \
    -v "$(pwd)":/mnt \
    -w /mnt \
    "${IMAGE_NAME}:${TAG}" "$@"
