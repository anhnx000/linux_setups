# IBus Bamboo on Ubuntu

This recipe adds the third-party `bamboo-engine/ibus-bamboo` PPA. Confirm that
it publishes packages for your Ubuntu release
before running it. The script does not restart your input method mid-session or
replace your existing keyboard/input-source list.

```bash
bash desktop/ibusBamboo_Install/ibusBambooInstall.sh --install
```

Save your work, log out and back in, then select Bamboo in the desktop's input
source settings. If the PPA has no package for your release, stop rather than
using a repository for another Ubuntu release.

Source: [BambooEngine installation instructions](https://github.com/BambooEngine/ibus-bamboo#hướng-dẫn-cài-đặt).
