#!/usr/bin/bash
# Called by grub-btrfs on its generated file, before it publishes grub-btrfs.cfg.
set -euo pipefail
check=/usr/bin/grub-script-check
if [[ $# != 1 || ${1##*/} != grub-btrfs.new || ! -f $1 || -L $1 ]]; then
    exec "$check" "$@"
fi
"$check" "$1"
tmp=$(mktemp "$1.minegrub.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT

# Keep all commands, IDs and boot paths byte-for-byte. Rename only quoted titles.
LC_ALL=C awk -F "\047" '
function trim(s) {
    sub(/^[[:space:]]+/, "", s)
    sub(/[[:space:]]+$/, "", s)
    return s
}
function kernel_title(title,    f,n,k,i,suffix,words,count,j,word,label) {
    n = split(trim(title), f, /[[:space:]]+&[[:space:]]+/)
    if (f[1] !~ /^vmlinuz-linux(-[[:alnum:]_.+]+)*$/) return title
    k = substr(f[1], 9)
    i = 2
    if (f[i] == "initramfs-" k ".img") i++
    else if (f[i] == "initramfs-" k "-fallback.img") {
        suffix = " (fallback)"
        i++
    }
    # Keep distinct microcode choices distinguishable.
    if (i <= n && f[i] ~ /^(intel|amd)-ucode[.]img$/) {
        suffix = suffix (f[i] ~ /^intel/ ? " (Intel)" : " (AMD)")
        i++
    }
    if (i <= n) return title
    label = "Boot with Linux"
    count = split(k, words, "-")
    for (j = 2; j <= count; j++) {
        word = words[j]
        if (word ~ /^(lts|rt|rc)$/) word = toupper(word)
        else word = toupper(substr(word,1,1)) substr(word,2)
        label = label " " word
    }
    return label suffix
}
{
    title = $2
    if ($1 ~ /^[[:space:]]*submenu[[:space:]]+$/ && NF == 3 &&
        $3 ~ /^[[:space:]]*[{][[:space:]]*echo[[:space:]]*[}][[:space:]]*$/ &&
        split(trim(title), col, /[|]/) == 4 && col[1] == "" && col[4] == "") {
        title = trim(col[3])
        if (title == "" || title == "N/A" || title ~ /^-/) title = trim(col[2])
    } else if ($1 ~ /^[[:space:]]*menuentry[[:space:]]+$/ && NF >= 3) {
        title = kernel_title(title)
    }
    if (title != "" && title != $2)
        $0 = $1 "\047" title substr($0, length($1) + length($2) + 2)
    print
}' "$1" > "$tmp"
if [[ -s $tmp ]] && "$check" "$tmp"; then
    chmod --reference="$1" "$tmp"
    mv -f -- "$tmp" "$1"
else
    echo "Minegrub: keeping original snapshot titles." >&2
fi
