# Minegrub für Arch Linux

Die statische Variante von [Minegrub](https://github.com/Lxtharia/minegrub-theme) behält das ursprüngliche Layout und die Pixelschrift bei. Für das dunklere Menü sind die RGB-Werte des Hintergrunds auf 50 %, die der Tasten auf 70 % und die von Logo und Symbolen auf 80 % des Originals gesetzt. Die Schrift ist hellgrau, die Auswahl hellgelb. Die Displayhelligkeit bleibt unverändert. Das Menü zeigt bis zu vier Zeilen und scrollt mit der Auswahl. Das Logo skaliert mit der Bildschirmgröße. Das Menü ist in beiden Zielauflösungen 1080 Pixel breit. Die Abstände sind auf 2880×1800 und 1920×1200 ausgelegt.

Die beiden mittleren Felder der unteren Leiste schließen mit den Menütasten ab. Alle Tasten sind 80 Pixel hoch. Die Originalschrift ist für 40 Pixel auf einem 4-Pixel-Raster neu gesetzt. Der Schatten ist um 4 Pixel versetzt. Die Symbole außen sind Dekoration. Mit **E** bearbeitest du den gewählten Starteintrag einmalig, mit **C** öffnest du die GRUB-Konsole. **Esc** führt zurück.

Der Installer blendet die automatisch erzeugten EFI-BootNext-Einträge mit `GRUB_DISABLE_BOOTNEXT=true` aus. Die UEFI-Bootreihenfolge bleibt erhalten. Das Untermenü für weitere Kernel und der Zugang zu den Firmware-Einstellungen bleiben verfügbar, wenn GRUB sie erzeugt.

## Timeshift

GRUB zeichnet einen Titel pro Zeile. Wenn das Snapshot-Menü eingebunden ist und `/etc/default/grub-btrfs/config` existiert, ergänzt das Skript dort die Einstellung `GRUB_BTRFS_TITLE_FORMAT=("date" "description")`. Damit zeigt grub-btrfs Datum, Uhrzeit und den Timeshift-Kommentar an. Der lange Pfad und die Typ-Spalte entfallen in der Anzeige. Die Bootpfade bleiben erhalten. Ohne Kommentar kann `N/A` erscheinen. Sehr lange Kommentare können in der Übersicht rechts abgeschnitten werden. Im Untermenü steht dem Namen die ganze Zeile zur Verfügung.

Im Untermenü steht der Timeshift-Name, bei fehlendem Kommentar das Datum. Die Startoptionen heißen z. B. „Boot with Linux“, „Boot with Linux Zen“ oder „Boot with Linux LTS“. Weitere Varianten wie `linux-hardened` werden aus dem Dateinamen abgeleitet. Fallback-Images sind gekennzeichnet. Unbekannte Dateikombinationen behalten ihre Originaltitel.

Für diese Beschriftungen installiert das Skript `snapshot-check.sh` als `/usr/local/lib/minegrub-snapshot-check`. Es nutzt `GRUB_BTRFS_SCRIPT_CHECK` von grub-btrfs unter Arch. Der Helfer prüft die erzeugte Datei vor und nach der Titeländerung mit `grub-script-check`. Bei einem Syntaxfehler der geänderten Version bleibt das geprüfte Original erhalten. Das Skript verändert keine Kernel- oder Snapshot-Pfade. Ein selbst konfiguriertes Prüfprogramm wird nicht überschrieben.

Nach Installation eines weiteren Kernels einmal `sudo grub-mkconfig -o /boot/grub/grub.cfg` ausführen. Die Umbenennung greift bei jeder Neuerzeugung des Snapshot-Menüs, auch über grub-btrfsd. Welche Kernel verfügbar sind, hängt von den erkannten Dateien im jeweiligen Snapshot bzw. auf einer separaten Boot-Partition ab.

Beim Entfernen nimmt das Skript seine Einstellungen zurück und archiviert den Helfer zusammen mit dem Theme. Vorhandene Einstellungen bleiben erhalten.

## Installation

Vorausgesetzt wird ein funktionierendes GRUB mit `/etc/default/grub` und `/boot/grub/grub.cfg`. Prüfe, dass die Boot-Partitionen wie beim normalen Systemstart eingehängt sind. Öffne den Ordner mit diesem Skript und führe den gewünschten Befehl aus.

```bash
sudo bash install_theme.sh install
```

Der Installer kopiert `minegrub/` nach `/boot/grub/themes/minegrub/`, ergänzt einen markierten Block in `/etc/default/grub` und erzeugt die GRUB-Konfiguration neu. Ein bereits vorhandener Theme-Ordner bleibt unangetastet. Das Menü verwendet 2880×1800, ersatzweise 1920×1200 oder den automatischen Modus. Bei fehlendem oder auf null gesetztem Timeout gelten fünf Sekunden. Es werden keine Dienste oder Pakete installiert.

## Entfernen

```bash
sudo bash install_theme.sh remove
```

Der Installer entfernt seinen Block und archiviert den Theme-Ordner. Vor beiden Vorgängen sichert er die bisherigen Einstellungen in einem neuen Verzeichnis unter `/root/minegrub.*`. Kontrolliere bei einer Fehlermeldung die Ausgabe vor dem Neustart.

## Herkunft

[Original und Mitwirkende](https://github.com/Lxtharia/minegrub-theme) · [MIT-Lizenz](LICENSE) · [Schrift für nicht kommerzielle Nutzung](https://www.fontspace.com/minecraft-font-f28180) · [Monocraft](https://github.com/IdreesInc/Monocraft) · [Vanilla Tweaks](https://vanillatweaks.net)
