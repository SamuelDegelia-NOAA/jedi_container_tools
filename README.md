# jedi_container_tools

Scripts for building and testing JEDI codes (i-jedi, jedi-bundle and others) on a NOAA GFE, using Windows Subsystem for Linux (WSL) and a Docker container with the full JEDI toolchain. The container is based on `ghcr.io/noaa-emc/i-jedi:latest`, which includes the spack-stack environment and prebuilt JEDI libraries that are updated weekly.

The full setup guide, from requesting WSL through building and testing i-jedi, is here:
[AI-assisted JEDI Development on NOAA GFE with WSL and Docker](https://docs.google.com/document/d/1iSGgeN0IOQqM7EPDcDX1jFDFUg0e9OJup6c1N2o46dc/edit?usp=sharing)

## Contents

| File | Run from | What it does |
| --- | --- | --- |
| `Dockerfile` | | Builds the `jedi-dev` image: the i-jedi image plus a user matching your WSL user, the GitHub CLI and a few common tools |
| `jedi-dev.sh` | WSL | Starts the `jedi-dev` container if needed and opens a shell in it. `--reset` recreates the container |
| `build_ijedi.sh` | Container | Full i-jedi bundle build into `./build` |
| `build_ijedi_load_container.sh` | WSL or container | Starts the container if needed and builds i-jedi inside it. `--fast` builds only i-jedi against the prebuilt libraries in `/opt/jedi`; `JOBS=n` sets make parallelism |
| `refresh_jedi_container.sh` | WSL | Pulls the latest weekly base image, rebuilds `jedi-dev` and replaces the container |

## Quick start

These steps assume WSL, Ubuntu and Docker Desktop are already set up as described in the guide.

```bash
cd ~
git clone https://github.com/SamuelDegelia-NOAA/jedi_container_tools.git
echo 'export PATH="$HOME/jedi_container_tools:$PATH"' >> ~/.bashrc
source ~/.bashrc
mkdir -p ~/jedi

cd ~/jedi_container_tools
docker build -t jedi-dev \
  --build-arg USERNAME=$(id -un) \
  --build-arg UID=$(id -u) \
  --build-arg GID=$(id -g) .

jedi-dev.sh
```

Keep your code under `~/jedi`. It is mounted at the same path inside the container, so edits and paths are the same on both sides.

## Options

These environment variables change the defaults:

| Variable | Used by | Default |
| --- | --- | --- |
| `JEDI_WORK` | `jedi-dev.sh` | `~/jedi`, the folder shared with the container |
| `JEDI_CONTAINER` | `jedi-dev.sh`, `build_ijedi_load_container.sh` | `jedi-dev`, the container name |
| `JEDI_IMAGE` | `jedi-dev.sh` | `jedi-dev:latest` |
| `JEDI_HOMEVOL` | `jedi-dev.sh` | `jedi-home`, the Docker volume for the container's home folder |
| `JEDI_DOCKER_ARGS` | `jedi-dev.sh` | none; extra `docker run` options, such as more `-v` mounts |
| `JEDI_DOCKER_DIR` | `refresh_jedi_container.sh` | the folder containing the script; set it to use your own copy of the Dockerfile |
| `JOBS` | `build_ijedi_load_container.sh` | `4` |

Changes to `JEDI_WORK`, `JEDI_HOMEVOL` or `JEDI_DOCKER_ARGS` take effect after `jedi-dev.sh --reset`.
