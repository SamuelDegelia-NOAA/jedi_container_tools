#!/usr/bin/env bash
# Open a shell in the long-running JEDI dev container (starts it if needed).
# Run it in as many WSL terminals as you like; each gets its own shell.
#   jedi-dev.sh          -> shell in ~/work
#   jedi-dev.sh --reset  -> remove the container (keeps your source and the home volume)
set -euo pipefail

IMAGE="${JEDI_IMAGE:-jedi-dev:latest}"
NAME="${JEDI_CONTAINER:-jedi-dev}"
WORK="${JEDI_WORK:-$HOME/jedi}"          # source + builds, on the WSL filesystem
HOMEVOL="${JEDI_HOMEVOL:-jedi-home}"     # persists Claude login, history, dotfiles
CUSER="$(id -un)"

if [[ "${1:-}" == "--reset" ]]; then
  docker rm -f "$NAME" >/dev/null 2>&1 || true
  echo "Removed container $NAME (volume $HOMEVOL kept; 'docker volume rm $HOMEVOL' to wipe it)."
  exit 0
fi

mkdir -p "$WORK"

if ! docker container inspect "$NAME" >/dev/null 2>&1; then
  docker run -d --name "$NAME" --hostname "$NAME" \
    --user "$(id -u):$(id -g)" \
    -v "$HOMEVOL:/home/$CUSER" \
    -v "$WORK:/home/$CUSER/work" \
    --shm-size=2g \
    "$IMAGE" sleep infinity >/dev/null
fi

if [[ "$(docker container inspect -f '{{.State.Running}}' "$NAME")" != "true" ]]; then
  docker start "$NAME" >/dev/null
fi

exec docker exec -it -w "/home/$CUSER/work" "$NAME" bash -l
