#!/usr/bin/env python3
"""Lokale Vorschau für Arch Linux. Liest Menütexte und startet eine isolierte VM."""
import argparse
from pathlib import Path
import os
import re
import shlex
import shutil
import subprocess as sp
import tempfile

BASE = Path("/boot/grub")
FIRMWARE = Path("/usr/share/edk2/x64/OVMF.4m.fd")


def read_cfg(name):
    path = BASE / name
    try:
        return path.read_text(errors="replace")
    except PermissionError:
        print(f"Leserechte für {path} erforderlich. Nur cat wird mit sudo ausgeführt.", flush=True)
        return sp.check_output(["sudo", "cat", "--", str(path)], text=True, errors="replace")


def quoted(value):
    return "'" + value.replace("'", "'\\''").replace("\n", " ") + "'"


def parse_menu(cfg, snapshots=None):
    """Statische Einträge und Untermenüs aus den üblichen grub-mkconfig-Dateien."""
    result = []
    stack = [result]
    depth = 0
    levels = []
    for line in cfg.splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if snapshots and re.match(r"(?:configfile|source)\s+.*grub-btrfs\.cfg", line):
            stack[-1].extend(snapshots)
            continue
        if line.startswith("}"):
            depth = max(0, depth - 1)
            if levels and depth < levels[-1]:
                levels.pop()
                stack.pop()
            continue
        if re.match(r"(?:menuentry|submenu)\s+", line):
            try:
                fields = shlex.split(line, comments=True)
            except ValueError:
                continue
            if len(fields) < 2:
                continue
            item = (fields[0], fields[1], re.findall(r"--class[= ]+['\"]?([\w.-]+)", line), [])
            stack[-1].append(item)
            if "{" in line and not line.endswith("}"):
                depth += 1
                levels.append(depth)
                stack.append(item[3])
        elif line.endswith("{"):
            depth += 1
    return result


def emit(menu):
    for kind, title, classes, children in menu:
        args = "".join(" --class " + c for c in classes)
        yield f"{kind} {quoted(title)}{args} {{"
        if children:
            yield from emit(children)
        else:
            yield "  echo 'Nur Vorschau - kein Start von Betriebssystemen.'"
            yield "  sleep 1"
        yield "}"


def preview(args):
    cfg = read_cfg("grub.cfg")
    try:
        snaps = parse_menu(read_cfg("grub-btrfs.cfg"))
    except FileNotFoundError:
        snaps = []
    menu = parse_menu(cfg, snaps)
    if not menu:
        raise SystemExit("Keine statischen Menüeinträge in grub.cfg gefunden.")
    if snaps and not any(s is snaps[0] for _, _, _, items in menu for s in items):
        print("Snapshot-Menü separat ergänzt, da die Standard-Einbindung fehlt.")
        menu.append(("submenu", "Btrfs snapshots (Vorschau)", [], snaps))
    print(f"Hauptmenü: {len(menu)} Einträge. Snapshot-Menü: {len(snaps)} Einträge.")
    w, h = args.mode.split("x")
    mode = modes(args.mode)
    commands = ["set timeout=-1", "set default=0", "insmod all_video",
                "insmod gfxterm", "insmod gfxmenu", "insmod png", "insmod jpeg",
                "insmod tga", "loadfont (memdisk)/boot/grub/fonts/unicode.pf2",
                "set gfxmode=" + quoted(mode), "terminal_output gfxterm"]
    assets = []
    for file in sorted(args.theme.iterdir()):
        if file.is_symlink() or not file.is_file() or file.suffix not in (".pf2", ".png", ".jpg", ".txt"):
            continue
        target = "preview/" + file.name
        assets.append(target + "=" + str(file.resolve()))
        if file.suffix.lower() == ".pf2":
            commands.append("loadfont " + quoted("(memdisk)/" + target))
    commands += ["set theme=(memdisk)/preview/theme.txt", "export theme"]
    commands += list(emit(menu))
    for cmd in ("grub-script-check", "grub-mkstandalone", "qemu-system-x86_64"):
        if not shutil.which(cmd):
            raise SystemExit(f"{cmd} fehlt. Arch-Pakete: grub, qemu-desktop, edk2-ovmf.")
    if not FIRMWARE.is_file():
        raise SystemExit(f"UEFI-Firmware fehlt: {FIRMWARE} (Paket edk2-ovmf)")
    with tempfile.TemporaryDirectory(prefix="grub-preview-") as tmp:
        root = Path(tmp)
        fat = root / "esp"
        efi = fat / "EFI/BOOT/BOOTX64.EFI"
        efi.parent.mkdir(parents=True)
        generated = root / "preview.cfg"
        generated.write_text("\n".join(commands) + "\n")
        sp.run(["grub-script-check", str(generated)], check=True)
        sp.run(["grub-mkstandalone", "-O", "x86_64-efi", "--locales=", "--themes=",
                "--fonts=unicode", "-o", str(efi), "boot/grub/grub.cfg=" + str(generated),
                *assets], check=True)
        print("Starte Vorschau. Pfeiltasten und Enter zum Öffnen, Esc für zurück.", flush=True)
        sp.run(["qemu-system-x86_64", "-name", "GRUB Vorschau", "-machine", "q35",
                "-m", "768", "-bios", str(FIRMWARE), "-vga", "none",
                "-device", f"VGA,vgamem_mb=32,edid=on,xres={w},yres={h}", "-nic", "none",
                "-drive", f"if=virtio,format=raw,readonly=on,file=fat:{fat}",
                "-display", "gtk,zoom-to-fit=on", "-no-reboot"], check=True)


def modes(first):
    return "2880x1800,1920x1200,auto" if first == "2880x1800" else "1920x1200,auto"



if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mode", choices=["2880x1800", "1920x1200"], default="2880x1800")
    args = parser.parse_args()
    args.theme = Path(__file__).resolve().parent / "minegrub"
    if os.geteuid() == 0:
        parser.error("Bitte ohne sudo starten.")
    try:
        preview(args)
    except (OSError, sp.CalledProcessError) as err:
        raise SystemExit(str(err))
