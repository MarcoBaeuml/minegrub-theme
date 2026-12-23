# Minegrub für Arch Linux

Die statische Variante von [Minegrub](https://github.com/Lxtharia/minegrub-theme) verwendet den ursprünglichen Hintergrund, das Logo, die Schaltflächen und die Schriften. Das Menü zeigt bis zu fünf Zeilen und scrollt mit der Auswahl. Die breiteren Schaltflächen lassen mehr Platz für Timeshift-Titel. Sehr lange Namen können weiterhin abgeschnitten werden.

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
