#!/bin/bash
# Build i-jedi in the jedi-dev container (laptop version of the Ursa build script).
# Copy into the top of an i-jedi clone under ~/jedi (e.g. ~/jedi/i-jedi) and run it
# from the WSL host or from inside the container. The build goes in ./build.
#   ./build_container.sh          full bundle build, like on Ursa
#   ./build_container.sh --fast   build only i-jedi against the prebuilt JEDI in /opt/jedi
#   JOBS=6 ./build_container.sh   make parallelism (default 4)
set -eu

CONTAINER="${JEDI_CONTAINER:-jedi-dev}"
HOST_ROOT="$HOME/jedi"
CTR_ROOT="$HOME/work"
SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
JOBS="${JOBS:-4}"

# On the WSL host: start the container if needed and re-run this script inside it.
if [ "$(hostname)" != "$CONTAINER" ]; then
  case "$SRC_DIR/" in
    "$HOST_ROOT"/*) ;;
    *) echo "Error: $SRC_DIR is not under $HOST_ROOT, so the container can't see it." >&2; exit 1 ;;
  esac
  if [ "$(docker container inspect -f '{{.State.Running}}' "$CONTAINER" 2>/dev/null)" != "true" ]; then
    docker start "$CONTAINER" >/dev/null
  fi
  CTR_DIR="$CTR_ROOT${SRC_DIR#"$HOST_ROOT"}"
  TTY_FLAGS=""
  [ -t 1 ] && TTY_FLAGS="-it"
  exec docker exec $TTY_FLAGS -e JOBS="$JOBS" -w "$CTR_DIR" "$CONTAINER" \
       bash -lc "./$(basename "$0") $*"
fi

# Inside the container from here on.
cd "$SRC_DIR"

FAST_FLAGS=()
if [ "${1:-}" = "--fast" ]; then
  FAST_FLAGS=(-DBUILD_JEDI=OFF -DCMAKE_PREFIX_PATH=/opt/jedi)
fi

if [ ! -d bundle/mist ]; then
  echo "Error: bundle/mist is missing. Clone it on the WSL host first:" >&2
  echo "  git clone -b develop https://github.com/JCSDA-internal/mist.git bundle/mist" >&2
  exit 1
fi
command -v ecbuild >/dev/null || { echo "Error: ecbuild not found; the JEDI environment didn't load." >&2; exit 1; }

# Build
mkdir -p build; cd build
ecbuild \
   -DMPIEXEC_EXECUTABLE="$(command -v mpirun)" \
   -DMPIEXEC_NUMPROC_FLAG="-np" \
   -DMPI_ARGS="--map-by :OVERSUBSCRIBE" \
   -DBUNDLE_SKIP_ATLAS=ON \
   "${FAST_FLAGS[@]}" \
   ../bundle
make update
make -j"$JOBS"
