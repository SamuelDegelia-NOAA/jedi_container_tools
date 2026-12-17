#!/bin/bash
# Build i-jedi from inside the jedi-dev container (run from the top of the clone).

# Build
mkdir -p build; cd build
ecbuild \
   -DMPIEXEC_EXECUTABLE="$(command -v mpirun)" \
   -DMPIEXEC_NUMPROC_FLAG="-np" \
   -DMPI_ARGS="--map-by :OVERSUBSCRIBE" \
   -DBUNDLE_SKIP_ATLAS=ON \
   ../bundle
make update
make -j4
