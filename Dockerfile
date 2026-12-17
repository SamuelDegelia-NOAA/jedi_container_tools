# Local JEDI dev image: i-jedi's CI image + a user matching your WSL UID + Claude Code.
#   Fast path (default): prebuilt JEDI libs in /opt/jedi, rebuilt weekly from i-jedi develop.
#   Full path: --build-arg BASE=noaaepic/ubuntu26.04-gcc14-openmpi5.0.10:v2.2-jedi-bundle
ARG BASE=ghcr.io/noaa-emc/i-jedi:latest
FROM ${BASE}

ARG USERNAME=sam
ARG UID=1000
ARG GID=1000

USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
        git openssh-client curl ca-certificates ripgrep less vim procps \
    && rm -rf /var/lib/apt/lists/*

# GitHub CLI from GitHub's own apt repository
RUN curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
        -o /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
        > /etc/apt/sources.list.d/github-cli.list \
    && apt-get update && apt-get install -y --no-install-recommends gh \
    && rm -rf /var/lib/apt/lists/*

# Reuse or create a user whose UID/GID match yours in WSL, so files written
# into the bind-mounted source tree are owned by you on the WSL side.
RUN set -e; \
    getent group "${GID}" >/dev/null || groupadd -g "${GID}" "${USERNAME}"; \
    if getent passwd "${UID}" >/dev/null; then \
        old="$(getent passwd "${UID}" | cut -d: -f1)"; \
        [ "$old" = "${USERNAME}" ] || usermod -l "${USERNAME}" -d "/home/${USERNAME}" -m "$old"; \
    else \
        useradd -m -u "${UID}" -g "${GID}" -s /bin/bash "${USERNAME}"; \
    fi

# Load the spack JEDI environment in every login shell (interactive or not),
# so both "jedi-dev.sh" and "docker exec jedi-dev bash -lc '...'" get it.
RUN { \
      echo '# JEDI spack environment'; \
      echo '[ -f /etc/spack_container_rc.sh ] && . /etc/spack_container_rc.sh'; \
      echo 'type load_jedi_bundle_env >/dev/null 2>&1 && load_jedi_bundle_env'; \
      echo 'export OMPI_MCA_rmaps_base_oversubscribe=1'; \
      echo 'export PATH="$HOME/.local/bin:$PATH"'; \
    } > /etc/profile.d/zz-jedi-env.sh

USER ${USERNAME}
WORKDIR /home/${USERNAME}

# Claude Code (native installer; auto-updates into ~/.local/share/claude)
RUN curl -fsSL https://claude.ai/install.sh | bash
ENV PATH=/home/${USERNAME}/.local/bin:${PATH}

CMD ["/bin/bash", "-l"]
