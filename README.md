# Minegrub für Arch Linux

Die statische Variante von [Minegrub](https://github.com/Lxtharia/minegrub-theme) verwendet den ursprünglichen Hintergrund, das Logo, die Schaltflächen und die Schriften. Das Menü zeigt bis zu vier Zeilen und scrollt mit der Auswahl. Logo und Tastenleiste skalieren mit der Bildschirmgröße. Die Abstände sind auf 2880×1800 und 1920×1200 ausgelegt.

Die beiden mittleren Felder der unteren Leiste schließen mit den Menütasten ab. Die Symbole außen sind Dekoration. Mit **E** bearbeitest du den gewählten Starteintrag einmalig, mit **C** öffnest du die GRUB-Konsole. **Esc** führt zurück.

Der Installer blendet die automatisch erzeugten EFI-BootNext-Einträge mit `GRUB_DISABLE_BOOTNEXT=true` aus. Die UEFI-Bootreihenfolge bleibt erhalten. Das Untermenü für weitere Kernel und der Zugang zu den Firmware-Einstellungen bleiben verfügbar, wenn GRUB sie erzeugt.

## Timeshift

GRUB zeichnet einen Titel pro Zeile. Wenn das Snapshot-Menü eingebunden ist und `/etc/default/grub-btrfs/config` existiert, ergänzt das Skript dort die Einstellung `GRUB_BTRFS_TITLE_FORMAT=("date" "description")`. Damit zeigt grub-btrfs Datum, Uhrzeit und den Timeshift-Kommentar an. Der lange Pfad und die Typ-Spalte entfallen in der Anzeige. Die Bootpfade bleiben erhalten. Ohne Kommentar kann `N/A` erscheinen. Sehr lange Kommentare können abgeschnitten werden.

Beim Entfernen löscht das Skript seinen markierten Eintrag wieder. Die vorherigen Einstellungen bleiben in der Datei erhalten.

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
