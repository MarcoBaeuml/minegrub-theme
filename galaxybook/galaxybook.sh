#!/usr/bin/env bash
# Arch Linux, GRUB und grub-btrfs. Nur der markierte Block wird verwaltet.
set -euo pipefail
umask 077
action=${1:-help}
case "$action" in
    install|remove) ;;
    *) echo "Aufruf: sudo bash $0 install [2880x1800|1920x1200] oder sudo bash $0 remove"; exit 2 ;;
esac
[[ $EUID == 0 ]] || { echo "Bitte mit sudo ausführen." >&2; exit 1; }
case "${2:-2880x1800}" in
    2880x1800) modes=2880x1800,1920x1200,auto ;;
    1920x1200) modes=1920x1200,auto ;;
    *) echo "Ungültige Auflösung." >&2; exit 2 ;;
esac
src=$(cd -- "$(dirname -- "$0")" && pwd -P)/minegrub
defaults=/etc/default/grub
boot=/boot/grub
cfg=$boot/grub.cfg
theme=$boot/themes/minegrub-galaxybook
begin='# BEGIN minegrub-galaxybook'
end='# END minegrub-galaxybook'
stop() { echo "$*" >&2; exit 1; }
for file in "$defaults" "$cfg" "$boot/grub-btrfs.cfg"; do
    [[ -s "$file" && -f "$file" && ! -L "$file" ]] || stop "Datei fehlt, ist leer oder verlinkt: $file"
done
command -v grub-mkconfig >/dev/null
command -v grub-script-check >/dev/null
grep -qF 'grub-btrfs.cfg' "$cfg" || stop 'Snapshot-Einbindung fehlt bereits. Abbruch.'
if [[ $action == install ]]; then
    [[ ! -e "$theme" && ! -L "$theme" ]] || stop "Ordner existiert schon: $theme"
    if grep -qF 'minegrub-galaxybook' "$defaults"; then stop 'Konfiguration existiert schon.'; fi
    if grep -Eq '^[[:space:]]*(export[[:space:]]+)?GRUB_TERMINAL(_OUTPUT)?=.*(serial|ofconsole)' "$defaults"; then
        stop 'Spezielle Konsole eingerichtet. Bitte manuell prüfen.'
    fi
    [[ -d "$src" && ! -L "$src" ]] || stop 'Theme-Ordner fehlt.'
elif [[ $action == remove ]]; then
    [[ $(grep -Fxc "$begin" "$defaults") == 1 && $(grep -Fxc "$end" "$defaults") == 1 ]] || stop 'Kein eindeutiger Minegrub-Block vorhanden.'
    [[ -d "$theme" && ! -L "$theme" ]] || stop 'Theme-Verzeichnis fehlt oder ist verlinkt.'
else
    stop 'Unbekannte Aktion.'
fi
backup=$(mktemp -d /root/minegrub-backup.XXXXXXXX)
echo "Sicherung: $backup"
cp -a -- "$defaults" "$cfg" "$boot/grub-btrfs.cfg" "$backup/"
staged=$(mktemp "$boot/.minegrub.XXXXXXXX")
committed=no
created=no
cleanup() {
    set +e
    if [[ $committed == no ]]; then
        echo "Abbruch. Alte Einstellungen werden zurückkopiert." >&2
        cp -a -- "$backup/grub" "$defaults"
        cp -- "$backup/grub-btrfs.cfg" "$boot/grub-btrfs.cfg"
        if [[ $created == yes ]]; then mv -- "$theme" "$backup/unused-theme"; fi
    fi
    rm -f -- "$staged" "$staged.new"
}
trap cleanup EXIT
trap 'exit 1' INT TERM HUP
if [[ $action == install ]]; then
    [[ -d "$boot/themes" ]] || install -d -m 755 "$boot/themes"
    mkdir -m 755 "$theme"
    created=yes
    for f in "$src"/{theme.txt,background.jpg,logo.png,footer.png,alpine21.pf2,alpine35.pf2} "$src"/{item,selected_item}_{nw,n,ne,w,c,e,sw,s,se}.png; do
        [[ -s "$f" && -f "$f" && ! -L "$f" ]] || stop 'Ungültige Theme-Datei.'
        install -m 644 -- "$f" "$theme/"
    done
    cat >> "$defaults" <<EOF

$begin
unset GRUB_TERMINAL
GRUB_TERMINAL_OUTPUT=gfxterm
GRUB_THEME="$theme/theme.txt"
GRUB_GFXMODE="$modes"
GRUB_TIMEOUT_STYLE=menu
if [ "\${GRUB_TIMEOUT:-0}" = 0 ]; then GRUB_TIMEOUT=5; fi
$end
EOF
else
    awk '
        /^# BEGIN minegrub-galaxybook$/ { if (prev != "") print prev; skip=1; prev=""; next }
        /^# END minegrub-galaxybook$/ { if (!skip) exit 2; skip=0; have=0; next }
        !skip { if (have) print prev; prev=$0; have=1 }
        END { if (skip) exit 2; if (have) print prev }
    ' "$backup/grub" > "$defaults"
fi
grub-mkconfig -o "$staged"
grub-script-check "$staged"
grep -Eq '^[[:space:]]*menuentry .*Arch Linux' "$staged" || stop 'Arch-Eintrag fehlt.'
grep -qF 'grub-btrfs.cfg' "$staged" || stop 'Verweis auf Snapshots fehlt.'
[[ -s "$boot/grub-btrfs.cfg" ]] || stop 'Snapshot-Menü leer.'
grub-script-check "$boot/grub-btrfs.cfg"
if [[ $action == install ]]; then
    grep -Eq 'set theme=.*minegrub-galaxybook/theme[.]txt' "$staged" || stop 'GRUB hat das Theme nicht eingebunden.'
    for font in alpine21 alpine35; do
        grep -qF "$font.pf2" "$staged" || stop "GRUB lädt $font nicht."
    done
    grep -qF "set gfxmode=$modes" "$staged" || stop 'GRUB hat die Auflösung nicht übernommen.'
else
    if grep -qF 'minegrub-galaxybook/theme.txt' "$staged"; then stop 'Theme wird noch verwendet.'; fi
fi
mv -f -- "$staged" "$cfg"
committed=yes
if [[ $action == remove ]]; then mv -- "$theme" "$backup/previous-theme"; fi
echo 'Fertig. GRUB-Konfiguration geprüft und übernommen.'
