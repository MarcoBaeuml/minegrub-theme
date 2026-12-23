#!/usr/bin/env bash
# Arch Linux with GRUB. No service or GRUB generator patches.
set -euo pipefail
umask 077
die() { echo "$*" >&2; exit 1; }
case ${1:-} in
    install|remove) action=$1 ;;
    *) die "Usage: sudo bash $0 install|remove" ;;
esac
(( EUID == 0 )) || die "Run with sudo."
src=$(cd -- "$(dirname -- "$0")" && pwd -P)/minegrub
defaults=/etc/default/grub
boot=/boot/grub
theme=$boot/themes/minegrub
cfg=$boot/grub.cfg
snap=$boot/grub-btrfs.cfg
titles=/etc/default/grub-btrfs/config
title_mark='# Minegrub: compact snapshot titles'
title_format='GRUB_BTRFS_TITLE_FORMAT=("date" "description")'
checker=/usr/local/lib/minegrub-snapshot-check
# Arch grub-btrfs prepends GRUB's /usr/bin/ to the checker name.
check_setting='GRUB_BTRFS_SCRIPT_CHECK=../local/lib/minegrub-snapshot-check'
if [[ -L $titles ]]; then die "Check symlink: $titles"; fi
for f in "$defaults" "$cfg"; do
    [[ -s $f && -f $f && ! -L $f ]] || die "Check $f first."
done
command -v grub-mkconfig >/dev/null
command -v grub-script-check >/dev/null

if [[ $action == install ]]; then
    [[ ! -e $theme && ! -L $theme ]] || die "Already exists: $theme"
    if grep -Eq '^# (BEGIN|END) minegrub|^[[:space:]]*(export +)?GRUB_TERMINAL(_OUTPUT)?=.*(serial|ofconsole)' "$defaults"; then
        die "Check existing Minegrub or console settings in $defaults."
    fi
    files=( "$src"/{theme.txt,background.png,logo.png,shortcut.png,globe.png,accessibility.png,Minecraft30.pf2,Monocraft22.pf2}
            "$src"/{item,selected_item}_{nw,n,ne,w,c,e,sw,s,se}.png
            "$src"/term_{nw,n,ne,w,e,sw,s,se}.png )
    for f in "${files[@]}"; do
        [[ -s $f && -f $f && ! -L $f ]] || die "Missing or invalid asset: $f"
    done
else
    [[ -d $theme && ! -L $theme ]] || die "No Minegrub directory."
    [[ $(grep -c '^# BEGIN minegrub$' "$defaults") == 1 && $(grep -c '^# END minegrub$' "$defaults") == 1 ]] || die "Missing or ambiguous Minegrub block."
fi

backup=$(mktemp -d /root/minegrub.XXXXXXXX)
echo "Backup: $backup"
cp -a -- "$defaults" "$cfg" "$backup/"
if [[ -f $snap ]]; then cp -- "$snap" "$backup/"; fi
if [[ -f $titles ]]; then cp -a -- "$titles" "$backup/config"; fi
next=$(mktemp "$boot/.minegrub.XXXXXXXX")
created=no
checker_created=no
archive_checker=no
cleanup() {
    if [[ -e $next ]]; then
        set +e
        echo "Cancelled. Restoring settings from $backup" >&2
        cp -a -- "$backup/grub" "$defaults"
        if [[ -f $backup/config ]]; then cp -a -- "$backup/config" "$titles"; fi
        if [[ -f $backup/grub-btrfs.cfg ]]; then cp -- "$backup/grub-btrfs.cfg" "$snap"; fi
        if [[ $checker_created == yes ]]; then rm -f -- "$checker"; fi
        if [[ $created == yes ]]; then mv -- "$theme" "$backup/unused-theme"; fi
        rm -f -- "$next" "$next.new"
    fi
}
trap cleanup EXIT
trap 'exit 1' INT TERM HUP

if [[ $action == install ]]; then
    [[ -d $boot/themes ]] || install -d -m 755 "$boot/themes"
    mkdir -m 755 "$theme"
    created=yes
    install -m 644 -- "${files[@]}" "$theme/"
    if [[ -n $(tail -c 1 "$defaults") ]]; then echo >> "$defaults"; fi
    cat >> "$defaults" <<EOF
# BEGIN minegrub
if [ "\${GRUB_TERMINAL:-}" = console ]; then unset GRUB_TERMINAL; fi
GRUB_TERMINAL_OUTPUT=gfxterm
GRUB_THEME="$theme/theme.txt"
GRUB_GFXMODE="2880x1800,1920x1200,auto"
GRUB_DISABLE_BOOTNEXT=true
GRUB_TIMEOUT_STYLE=menu
if [ "\${GRUB_TIMEOUT:-0}" = 0 ]; then GRUB_TIMEOUT=5; fi
# END minegrub
EOF
else
    awk '/^# BEGIN minegrub$/ {skip=1}
         /^# END minegrub$/ {if (!skip) exit 1; skip=0; next}
         !skip {print}
         END {if (skip) exit 1}' "$backup/grub" > "$defaults"
fi

# Use grub-btrfs' own generator option. Keep the underlying paths unchanged.
if [[ -f $backup/config ]]; then
    if [[ $action == install ]] && grep -qF grub-btrfs.cfg "$cfg"; then
        if grep -Fxq "$title_mark" "$titles"; then die "Existing snapshot override."; fi
        if grep -Eq '^[[:space:]]*(export +)?GRUB_BTRFS_SCRIPT_CHECK=' "$titles" "$defaults"; then
            die "Custom grub-btrfs checker already configured."
        fi
        [[ ! -e $checker && ! -L $checker ]] || die "Already exists: $checker"
        [[ -s $src/../snapshot-check.sh && ! -L $src/../snapshot-check.sh ]] || die "Missing snapshot-check.sh"
        install -D -m 755 -- "$src/../snapshot-check.sh" "$checker"
        checker_created=yes
        if [[ -n $(tail -c 1 "$titles") ]]; then echo >> "$titles"; fi
        printf '%s\n' "$title_mark" "$title_format" "$check_setting" >> "$titles"
    elif [[ $action == remove ]] && grep -Fxq "$title_mark" "$backup/config"; then
        if grep -Fxq "$check_setting" "$backup/config"; then archive_checker=yes; fi
        awk -v mark="$title_mark" -v fmt="$title_format" -v check="$check_setting" '
            $0 == mark { if ((getline) != 1 || $0 != fmt) exit 1; next }
            $0 != check {print}
        ' "$backup/config" > "$titles" || die "Snapshot override was edited. Check $titles."
    fi
fi
grub-mkconfig -o "$next"
grub-script-check "$next"
grep -Eq '^[[:space:]]*menuentry .*Arch Linux' "$next" || die "Arch menu entry missing."
if grep -qF grub-btrfs.cfg "$cfg"; then
    grep -qF grub-btrfs.cfg "$next" && [[ -s $snap ]] || die "Snapshot menu missing."
    grub-script-check "$snap"
fi
if [[ $action == install ]]; then
    grep -Eq 'set theme=.*themes/minegrub/theme[.]txt' "$next" || die "Theme missing."
    grep -qF 'Minecraft30.pf2' "$next" || die "Minegrub font missing."
    grep -qF 'set gfxmode=2880x1800,1920x1200,auto' "$next" || die "Check GRUB_GFXMODE."
elif grep -Eq 'set theme=.*themes/minegrub/theme[.]txt' "$next"; then
    die "Another setting still points to this theme."
fi
mv -f -- "$next" "$cfg"
if [[ $action == remove ]]; then
    mv -- "$theme" "$backup/theme"
    if [[ $archive_checker == yes && -f $checker ]]; then mv -- "$checker" "$backup/"; fi
fi
echo "GRUB configuration updated."
