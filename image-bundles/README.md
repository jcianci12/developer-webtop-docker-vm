# Image Bundles

Put the testing image archive here:

```text
image-bundles/dev-webtop-local.tar.gz
```

This directory is intentionally committed so the image can be included in the
repo for local testing. It is excluded from the Docker build context in
`.dockerignore` so the archive is not copied back into image builds.

Build and save the bundle on a machine with Docker access:

```bash
./scripts/save-image-bundle.sh
```

Load and run the bundle on the test machine:

```bash
./scripts/load-image-bundle.sh
docker compose -f docker-compose.image.yml up -d
```
