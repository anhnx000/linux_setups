# Anaconda on Linux

Get the installer for the machine's architecture from the
[official Linux guide](https://www.anaconda.com/docs/getting-started/anaconda/install/linux-install).
For commercial use,
check the applicable Anaconda terms before selecting channels or deploying
the distribution. Do not use `sudo` to install a personal environment.

## Verify before running

Download the installer as a file. Obtain the expected SHA-256 from the
[official archive](https://repo.anaconda.com/archive/) or another trusted source. Check that the version and architecture match:

```bash
sha256sum /path/to/Anaconda3-VERSION-Linux-ARCH.sh
```

Compare the full digest with that trusted record before continuing. Inspect the
installer and run it interactively, without piping a download into a shell:

```bash
bash /path/to/Anaconda3-VERSION-Linux-ARCH.sh
```

Read the license and prompts. Choose a user-owned prefix. Shell initialization
changes startup files; back them up and review the changes before accepting.
The installer can be left uninitialized and activated explicitly when needed:

```bash
source "$HOME/anaconda3/bin/activate"
conda init bash
# Use `conda init zsh` instead when Zsh is the intended shell.
conda config --set auto_activate_base false
```

Adjust the prefix if a different install directory was selected. Use
`conda init --reverse bash` (or `zsh`) to reverse initialization after reviewing
its proposed changes. Do not paste a hard-coded `/opt/anaconda3` initialization
block into another user's shell configuration.

## Project environments

Choose Python and packages according to the project requirements. This example
uses a separate environment rather than modifying the base environment:

```bash
conda create -n project-env python=3.12
conda activate project-env
conda info --envs
```

While the project environment is active, export explicitly requested
dependencies without a local installation prefix:

```bash
conda env export --from-history | sed '/^prefix: /d' > environment.yml
```

Review the file for local paths, private channel URLs and credentials before
sharing it. `--from-history` is useful for portability but is not a full lockfile;
use a project lockfile with pinned channels for exact reproducibility.

When an environment is no longer needed, save its requirements and project files
before removing it:

```bash
conda deactivate
conda env remove -n project-env
```

Review cache cleanup before accepting it:

```bash
conda clean --all --dry-run
```
