# Minegrub · GalaxyBook Edition

Ein statisches GRUB-Theme für Arch Linux mit grub-btrfs und Timeshift. Das Design nutzt die Schaltflächen aus [Minegrub-Fork](https://github.com/MarcoBaeuml/minegrub-theme/tree/ae26db925f6d3b053f462c782ac3a1df77a59a25) in einer eigenen Farbpalette, ein neues Logo, eine eigene Pixelschrift und eine Abendlandschaft.

![Gestaltungsentwurf des Hauptmenüs](docs/menu.jpg)

## Vor dem Zurücksetzen

Speichere den Ordner oder das ZIP auf einem externen Datenträger, wenn du auch Home zurücksetzt. Sichere persönliche Dateien separat. Bei separatem /boot kann ein Timeshift-Rollback von / und /home die Bootdateien auslassen. Prüfe nach dem Rollback zuerst, ob Arch und das Snapshot-Menü normal starten.

Alle Befehle in dieser Anleitung laufen im entpackten Ordner neben `galaxybook.sh`. Du kannst das Theme vor der Installation anpassen. Es wird nichts nachgeladen.

## Vorschau

Die Abbildungen hier sind gerenderte Beispiele. Die tatsächlichen Menütitel kommen von deinem Rechner. Für eine interaktive Vorschau unter Arch x86_64 brauchst du Python 3, GRUB, QEMU mit GTK und OVMF.

```bash
python3 preview.py
```

Der Aufruf liest die Menütexte aus `/boot/grub/grub.cfg` und `/boot/grub/grub-btrfs.cfg`, wenn nötig per sudo cat. Er erstellt eine temporäre EFI-Datei. Die VM erhält nur das schreibgeschützte Vorschauverzeichnis und kein Netzwerk. Enter öffnet ein Untermenü, Esc führt zurück. Der Countdown ist in der VM aus. Die VM startet weder Arch noch Snapshots. Dynamische GRUB-Befehle können in der Vorschau fehlen.

Teste auch die zweite Auflösung mit `python3 preview.py --mode 1920x1200`. Welche Modi das tatsächliche UEFI liefert, siehst du im echten GRUB mit der Taste C und dem Befehl `videoinfo`. Mit Esc kommst du zurück. Bei sehr kleinen Auflösungen oder langen Titeln kann Text abgeschnitten werden.

![Beispiel mit einer Auswahl von Snapshot-Titeln](docs/snapshots.jpg)

## In GRUB aktivieren

Vorausgesetzt sind ein funktionierendes Arch-GRUB mit den obigen Dateien und eingehängten Boot-Partitionen. Halte für Bootloader-Änderungen ein startfähiges Rettungsmedium bereit. Prüfe zuerst mit `findmnt -T /boot/grub`, welches Dateisystem die GRUB-Dateien enthält. Lies das Skript vor dem Start mit `less galaxybook.sh`.

```bash
sudo bash galaxybook.sh install
```

GRUB versucht 2880×1800, dann 1920×1200 und danach die automatische Auswahl. Für größere Schrift auf dem Panel kannst du beim ersten Installieren stattdessen `sudo bash galaxybook.sh install 1920x1200` verwenden. Die 120 Hz des Desktops sind keine GRUB-Einstellung.

Das Skript führt die folgenden Schritte aus.

1. Es sichert die GRUB-Vorgaben und beide Konfigurationsdateien in einem neuen privaten Ordner unter `/root/minegrub-backup.*`.
2. Es installiert ausschließlich die 24 Dateien aus `minegrub/` unter `/boot/grub/themes/minegrub-galaxybook/`. Existiert das Ziel schon, bricht es ab.
3. Es ergänzt einen markierten Block in `/etc/default/grub`. Er setzt die grafische Ausgabe, das Theme, die Modi und das sichtbare Menü. Bei fehlendem oder auf 0 gesetztem Timeout gelten fünf Sekunden. Der Block hebt die gemeinsame Terminalvorgabe auf. Spezielle Konsolen bitte vorab prüfen.
4. Es erzeugt eine vorläufige Konfiguration mit `grub-mkconfig`, prüft mit `grub-script-check` und sucht nach Arch, Snapshot-Verweis, Auflösung, Theme und Schriften. Erst danach ersetzt es die aktive `grub.cfg`. Das vorhandene grub-btrfs kann sein Menü dabei neu erzeugen.

Es gibt keinen Hintergrunddienst und keine Änderung an LUKS-Schlüsseln, UEFI-Booteinträgen oder GRUB-Generatoren. Zum Starten brauchst du weder Git noch QEMU noch Python. Wenn ein Fehler auftritt, lies die Ausgabe und kontrolliere das angegebene Backup vor einem Neustart. Die Prüfungen können die tatsächliche Darstellung der Firmware nicht garantieren.

## Ändern und entfernen

In `minegrub/theme.txt` stehen Positionen, Schriftfarben und Abstände. Verschiebe oder ändere das Logo über den ersten Bildblock. Der Menübereich ist prozentual festgelegt und scrollt mit der Auswahl. Die Anzahl der Einträge muss nicht eingetragen werden. Die Schaltflächen bestehen aus je neun PNG-Kacheln. Verwende als Hintergrund ein nicht progressives RGB-JPEG namens `background.jpg`.

```bash
sudo bash galaxybook.sh remove
```

Dies entfernt den markierten Block, erzeugt die Konfiguration erneut und verschiebt das installierte Theme in den Sicherungsordner. Zum Aktualisieren erst entfernen, dann die geänderte Fassung installieren. Bei einem nicht startenden System benötigst du das Rettungsmedium und Zugriff auf deine eingehängte Arch-Installation.

## Herkunft

Grundlage ist [Minegrub von Lxtharia](https://github.com/Lxtharia/minegrub-theme), siehe [MIT-Lizenz](../LICENSE). Die Edition enthält nur die benötigten Bestandteile, die angepassten Schaltflächen und den neu gestalteten Menüaufbau. Der Hintergrund wurde mit einem Bildgenerator erstellt. Die Schriften Alpine und das Logo sind eigens für diese Edition gestaltet.
