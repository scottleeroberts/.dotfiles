#!/usr/bin/env bash
set -euo pipefail

rex_version=1.0.1
rex_build=fd6318a2a8b1aeb29f554dc25d55aaaa8febbdb0
rune_version=0.20.1
navigator_revision=2dd190c71765c7b42f0aee97433b5c2b70634ec6
navigator_sha=5ebf2bb40db8a79512ab263365220d0f8138fa2a5df423a93a15398cd3cc0987

case "$(uname -m)" in
  x86_64)
    rex_arch=amd64
    rune_arch=x86_64
    rex_sha=5edbd023e837b88cc376b547ac0c8408091930ba61cb941e5b429da1e22a19ac
    rune_sha=b14d12d3108a91b522196b1d25e35f7b490a5a9b09d474a23407602fd70979d1
    ;;
  aarch64)
    rex_arch=arm64
    rune_arch=aarch64
    rex_sha=8668f9a895c444e18c6df83094e290cdb920c5ae7cbc92eb4d3e12fc10d05cea
    rune_sha=fa14c8b12ef4b249a7ff0d5bc67c878800621e8d2cfb46d83111375fc437e04b
    ;;
  *)
    printf 'Rex Rune requires an x86-64 or ARM64 Linux system.\n' >&2
    exit 1
    ;;
esac

libc=$(getconf GNU_LIBC_VERSION 2>/dev/null || true)
if [[ $libc != 'glibc '* ]] ||
   [[ $(printf '%s\n' 2.39 "${libc#glibc }" | sort -V | head -n 1) != 2.39 ]]; then
  printf 'Rex Rune requires glibc 2.39 or newer. Found: %s\n' "${libc:-unknown}" >&2
  exit 1
fi

data_home=${XDG_DATA_HOME:-"$HOME/.local/share"}
bin_dir=$HOME/.local/bin
install_dir=$data_home/dotfiles/rex
rex_binary=$install_dir/rex-$rex_version
rune_binary=$install_dir/rex-rune-$rune_version
navigator_dir=$install_dir/rex-navigator-$navigator_revision
navigator_link=$data_home/rex-navigator.nvim

mkdir -p -- "$bin_dir" "$install_dir" "$HOME/.terminfo"
exec 9>"$install_dir/install.lock"
flock 9

for dest in "$bin_dir/rex" "$bin_dir/rex-rune" "$navigator_link"; do
  if [[ -L $dest && $(readlink -- "$dest") == "$install_dir/"* ]]; then
    continue
  fi
  if [[ -e $dest || -L $dest ]]; then
    printf 'Existing installation at %s. Move it aside before running this installer.\n' "$dest" >&2
    exit 1
  fi
done

stage=$(mktemp -d "$install_dir/.install.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT

fetch() {
  local url=$1 sha=$2 file=$3
  curl --proto '=https' --fail --silent --show-error --location \
    --retry 2 --connect-timeout 10 --max-time 120 --output "$file" "$url"
  printf '%s  %s\n' "$sha" "$file" | sha256sum --check -
}

if [[ ! -x $rex_binary ]]; then
  fetch "https://dl.superlogical.com/releases/rex/stable/$rex_build/rex-linux-$rex_arch.tar.gz" \
    "$rex_sha" "$stage/rex.tar.gz"
  tar -xOzf "$stage/rex.tar.gz" rex >"$stage/rex"
  chmod 755 "$stage/rex"
  mv -T -- "$stage/rex" "$rex_binary"
fi

if [[ ! -x $rune_binary ]]; then
  rune_archive="rex-rune-$rune_version-$rune_arch-linux-gnu"
  fetch "https://github.com/shuv1337/rex-rune/releases/download/v$rune_version/$rune_archive.tar.gz" \
    "$rune_sha" "$stage/rune.tar.gz"
  tar -xOzf "$stage/rune.tar.gz" "$rune_archive/bin/rex-rune" >"$stage/rex-rune"
  chmod 755 "$stage/rex-rune"
  mv -T -- "$stage/rex-rune" "$rune_binary"
fi

if [[ ! -d $navigator_dir ]]; then
  fetch "https://api.github.com/repos/kaar/rex-navigator.nvim/tarball/$navigator_revision" \
    "$navigator_sha" "$stage/navigator.tar.gz"
  mkdir "$stage/navigator"
  tar -xzf "$stage/navigator.tar.gz" -C "$stage/navigator" --strip-components=1 \
    --no-same-owner --no-same-permissions
  mv -T -- "$stage/navigator" "$navigator_dir"
fi

"$rex_binary" terminfo show >"$stage/xterm-rex.terminfo"
tic -x -o "$HOME/.terminfo" "$stage/xterm-rex.terminfo"
ln -sfnT -- "$rex_binary" "$bin_dir/rex"
ln -sfnT -- "$rune_binary" "$bin_dir/rex-rune"
ln -sfnT -- "$navigator_dir" "$navigator_link"
printf 'Rex %s and Rex Rune %s installed in %s\n' "$rex_version" "$rune_version" "$bin_dir"
