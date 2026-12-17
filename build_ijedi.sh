#!/bin/bash
# Build i-jedi inside the jedi-dev container (open it with jdock or jedi-dev.sh first).
# Copy this script into the top of an i-jedi clone; the build goes in ./build.
#   ./build_ijedi.sh          full bundle build, like on Ursa
#   ./build_ijedi.sh --fast   build only i-jedi against the prebuilt JEDI libraries in /opt/jedi
#   JOBS=8 ./build_ijedi.sh   make parallelism (default 4)
# Use a fresh build folder (rm -rf build) when switching between full and --fast builds.
set -eu

if ! command -v ecbuild >/dev/null 2>&1; then
  echo "Error: ecbuild not found. Run this inside the jedi-dev container (jdock or jedi-dev.sh)." >&2
  exit 1
fi

JOBS="${JOBS:-4}"
MODE_FLAGS=(-DBUILD_JEDI=ON)
if [ "${1:-}" = "--fast" ]; then
  MODE_FLAGS=(-DBUILD_JEDI=OFF -DCMAKE_PREFIX_PATH=/opt/jedi)
fi

cd "$(dirname "$0")"

# Build
mkdir -p build; cd build
ecbuild \
   -DMPIEXEC_EXECUTABLE="$(command -v mpirun)" \
   -DMPIEXEC_NUMPROC_FLAG="-np" \
   -DMPI_ARGS="--map-by :OVERSUBSCRIBE" \
   -DBUNDLE_SKIP_ATLAS=ON \
   "${MODE_FLAGS[@]}" \
   ../bundle
make update
make -j"$JOBS"
