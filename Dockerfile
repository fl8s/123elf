FROM i386/ubuntu:bionic AS builder

ENV DEBIAN_FRONTEND=noninteractive


RUN apt-get update && \
    apt-get install -y \
    build-essential \
    gcc-multilib \
    libncurses-dev \
    wget \
    tar \
    cpio \
    unzip \
    gzip

WORKDIR /build

COPY binutils.sh ./
RUN ./binutils.sh

# Download the Lotus 1-2-3 UNIX images
RUN wget -O 123unix.zip "https://archive.org/compress/123-unix/formats=ISO%20IMAGE&file=/123-unix.zip" && \
    unzip -o 123unix.zip && \
    mv 123-unix/*.IMG .

COPY extract.sh ./
RUN CPIO=/usr/bin/cpio TAR=/usr/bin/tar ./extract.sh

COPY . .

# Build the application
RUN make

# Create the final runner image
FROM i386/ubuntu:bionic


RUN apt-get update && \
    apt-get install -y libncurses5 libtinfo5 && \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /build/123 /usr/local/bin/123
COPY --from=builder /build/share/lotus /usr/local/share/lotus
COPY --from=builder /build/share/man/man1/123.1 /usr/local/share/man/man1/123.1

# Default working directory in the container
WORKDIR /mnt

ENTRYPOINT ["/usr/local/bin/123"]
