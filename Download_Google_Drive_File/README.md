# Download a public Google Drive file

Use this recipe only for a file that its owner has already approved for public
sharing. Keep private files private and use an authenticated Drive
client for them. Do not make a private file public just to use this script.

The downloader uses TLS verification and `gdown --no-cookies`. It does not read
browser sessions, save authentication cookies, or overwrite existing files.

Install the tool in a separate Python environment, following the
[upstream gdown documentation](https://github.com/wkentaro/gdown):

```bash
python3 -m venv "$HOME/.local/share/venvs/gdown"
"$HOME/.local/share/venvs/gdown/bin/python" -m pip install gdown
export PATH="$HOME/.local/share/venvs/gdown/bin:$PATH"
```

Extract the file ID from `/file/d/FILE_ID/view` in the owner's existing share
link. Folder IDs are not supported by this wrapper.

```bash
bash Download_Google_Drive_File/download_ggdrive.sh FILE_ID /path/to/folder/download.bin
```

With no arguments, the script asks for the file ID and output path. It uses a
private temporary directory next to the destination and removes it on exit.
Download quotas and files requiring login can still prevent a download.
