# Pin the reviewed release; update together with docker-compose.yaml.
FROM codercom/code-server:4.144.0

USER root
# zsh is already supplied by the upstream image. No network bootstrap scripts.
RUN usermod -s /usr/bin/zsh coder
USER 1000:1000
WORKDIR /home/coder/project
# Fixed UID 1000: bypass the upstream fixuid/sudo entrypoint so privilege
# escalation can be disabled. Do not set DOCKER_USER with this image.
ENTRYPOINT ["dumb-init", "--", "/usr/bin/code-server"]
