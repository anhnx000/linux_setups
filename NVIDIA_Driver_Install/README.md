# NVIDIA driver selection

The bundled script preserves the old `nvidia-driver-510` recipe. It is not a
recommendation to install 510 on a current Ubuntu release. The package may be
unavailable or transitional and can select a different driver branch. Check the
APT simulation before accepting any changes.

For a current machine, inspect its detected hardware and Ubuntu recommendation:

```bash
ubuntu-drivers devices
apt-cache policy nvidia-driver-510
```

Use the [Ubuntu driver guide](https://documentation.ubuntu.com/server/how-to/graphics/install-nvidia-drivers/)
to select a package supported by the GPU, kernel and Secure Boot configuration.
Do not disable Secure Boot just to make a driver load.

Only to reproduce a legacy setup:

```bash
bash NVIDIA_Driver_Install/NVIDIADriverInstall.sh --install-legacy-510
```

Running without that explicit argument prints help and makes no changes. The
script shows package policy and an APT simulation, then keeps APT's confirmation.
