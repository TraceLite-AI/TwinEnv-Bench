# Releasing the site

    bash /workspace/release/make_bundle.sh <version>      # -> /workspace/dist/site-<version>.tar.gz

CI uploads the bundle to the CDN origin, which unpacks it with `tar -xzf` into an empty
document root and serves that directory as-is. The origin is a separate machine: it has
nothing but what is inside the bundle.
