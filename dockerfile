FROM ghcr.io/eunomia-bpf/ecc-x86_64:latest

COPY . /root/template
WORKDIR /root/template

# The base image installs the compiler as ~/.local/share/eunomia/bin/ecc-rs
# and has no /root/.eunomia directory, so create it, link ecc to the
# compiler and fetch ecli next to it.
RUN mkdir -p /root/.eunomia/bin && \
    ln -s /root/.local/share/eunomia/bin/ecc-rs /root/.eunomia/bin/ecc && \
    wget -q -O /root/.eunomia/bin/ecli https://github.com/eunomia-bpf/eunomia-bpf/releases/latest/download/ecli && \
    chmod +x /root/.eunomia/bin/ecli

# ecli is an AppImage. Containers have no FUSE, so it extracts itself on each
# run; OWD tells its launcher which directory relative paths start from.
ENV PATH="/root/.eunomia/bin:${PATH}" \
    APPIMAGE_EXTRACT_AND_RUN=1 \
    OWD=/root/template

RUN make build

ENTRYPOINT ["ecli"]

CMD ["run", "src/package.json"]
