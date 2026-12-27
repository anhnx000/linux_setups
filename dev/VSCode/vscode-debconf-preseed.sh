#!/usr/bin/env bash
# Pre-answer the debconf questions asked by the VS Code .deb (package "code") during upgrades,
# so Software Updater / unattended upgrades do not hang waiting for input in the background.
# Answers: keep the existing Microsoft apt repo, leave the optional Copilot command disabled.
set -Eeuo pipefail

printf '%s\n' \
  'code code/add-microsoft-repo boolean true' \
  'code code/add-copilot-command boolean false' | sudo debconf-set-selections
sudo debconf-show code
