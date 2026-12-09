
#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <key-suffix> <user@server>"
    exit 1
fi

suffix="$1"
server="$2"
key_dir="$HOME/.ssh"
key_file="$key_dir/id_ed25519_$suffix"

if [[ -e "$key_file" || -e "$key_file.pub" ]]; then
    echo "Error: Key already exists: $key_file"
    exit 1
fi

mkdir -p "$key_dir"
chmod 700 "$key_dir"

echo "Generating key: $key_file"
ssh-keygen -t ed25519 -a 64 -f "$key_file" -C "$suffix"

echo "Installing public key on $server"
ssh-copy-id -i "$key_file.pub" "$server"

echo "Done!"
echo "Private key: $key_file"
echo "Public key:  $key_file.pub"
