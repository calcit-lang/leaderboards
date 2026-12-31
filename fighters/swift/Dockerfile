# The official image. Its standard library comes compiled, so there is nothing to do ahead of time.
FROM swift:trixie AS swiftc-dev

# The Swift runtime is linked into the program, so it runs on a plain Debian.
FROM debian:trixie-slim AS swiftc-app
