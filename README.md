# Manjaro Update-Skript

Ein Update-Skript für Manjaro Linux, das auch Nutzern mit wenig Linux-Erfahrung ein sicheres Gefühl gibt: Es aktualisiert das System, behebt häufige Probleme selbst, bleibt bei Fehlern offen und liefert einen fertigen Fehlerbericht, den man einfach in einen KI-Chat kopieren kann.

Das Skript aktualisiert sich selbst von diesem Repository. Neue Versionen werden nur installiert, wenn sie vom Herausgeber digital signiert sind.

---

## Inhalt

- [Was macht das Skript?](#was-macht-das-skript)
- [Installation A: selbst am eigenen Rechner](#installation-a-selbst-am-eigenen-rechner)
- [Installation B: für Admins per SSH](#installation-b-für-admins-per-ssh)
- [Benutzung](#benutzung)
- [Das Ergebnis verstehen](#das-ergebnis-verstehen)
- [Wenn ein Fehler auftritt](#wenn-ein-fehler-auftritt)
- [Automatische Aktualisierung und Sicherheit](#automatische-aktualisierung-und-sicherheit)
- [Datenschutz](#datenschutz)
- [Deinstallieren](#deinstallieren)
- [Für den Herausgeber: neue Version veröffentlichen](#für-den-herausgeber-neue-version-veröffentlichen)
- [Lizenz](#lizenz)

---

## Was macht das Skript?

Es aktualisiert nacheinander:

1. die System-Pakete (`pacman`)
2. die AUR-Pakete (nur wenn `yay` installiert ist)
3. die Flatpak-Programme (nur wenn `flatpak` installiert ist)

Schlägt das AUR fehl, sind die System-Updates trotzdem schon installiert.

**Häufige Probleme, die das Skript selbst behebt:**

- gesperrte Paketdatenbank (z.B. nach einem Absturz)
- veraltete Signatur-Schlüssel (Keyrings)
- langsame oder veraltete Spiegelserver (Mirrors)
- beschädigte Paketdatenbanken
- zu wenig Speicherplatz durch alten Paket-Cache
- fehlende PGP-Schlüssel und kaputte Build-Ordner bei AUR-Paketen
- beschädigte Flatpak-Installation

**Wenn Manjaro hinterherhinkt:** Manjaro übernimmt Pakete etwas später als Arch Linux. Das AUR richtet sich nach Arch. Braucht ein AUR-Paket eine neuere Version, als Manjaro gerade anbietet (z.B. neueres Rust, Go, CMake, Meson, Python, Node.js, GCC oder eine andere Abhängigkeit), wird es übersprungen. Alle anderen Pakete werden trotzdem aktualisiert. Wird dasselbe Paket an **4 Tagen in Folge** übersprungen, meldet das Skript einen Fehler. Pro Tag zählt nur der letzte Lauf, Tage ohne Lauf werden nicht mitgezählt.

**Sicherheitswarnungen:** Bekommen Flatpak-Laufzeitumgebungen keine Sicherheitsupdates mehr (end-of-life), erscheint ein Hinweis in der Zusammenfassung.

---

## Installation A: selbst am eigenen Rechner

Nur einmal nötig. Jeden Befehl einzeln in das Terminal einfügen (Strg+Umschalt+V) und Enter drücken.

**Schritt 1:** Ein Terminal öffnen (Startmenü → nach „Terminal“ suchen).

**Schritt 2:** Einen festen Ordner für das Skript anlegen. Es entsteht der Ordner `Backup_Update` in `Dokumente` (auf englischen Systemen in `Documents`).

```
mkdir -p "$(xdg-user-dir DOCUMENTS)/Backup_Update"
```

**Schritt 3:** Das Skript von GitHub in diesen Ordner herunterladen. Dort bleibt es als Sicherung liegen.

```
curl -fsSL https://raw.githubusercontent.com/jinxblackzoo/manjaro_update_script/main/manjaro-update.sh -o "$(xdg-user-dir DOCUMENTS)/Backup_Update/manjaro-update.sh"
```

**Schritt 4:** Das Skript installieren. Danach wird das eigene Passwort abgefragt. Beim Tippen ist es unsichtbar, das ist normal.

```
sudo install -m 755 "$(xdg-user-dir DOCUMENTS)/Backup_Update/manjaro-update.sh" /usr/local/bin/manjaro-update
```

**Schritt 5 (optional):** Eintrag „System-Update“ im Startmenü anlegen. Den kompletten Block kopieren und einfügen.

```
mkdir -p ~/.local/share/applications
cat > ~/.local/share/applications/manjaro-update.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=System-Update
Comment=Manjaro, AUR und Flatpak aktualisieren
Exec=manjaro-update
Icon=system-software-update
Terminal=true
Categories=System;
EOF
```

---

## Installation B: für Admins per SSH

Der Admin richtet das Skript von seinem eigenen Rechner aus auf dem Rechner eines Nutzers ein. Der Nutzer findet danach im Startmenü den Eintrag „System-Update“ und muss selbst nichts installieren.

**Voraussetzungen auf dem Rechner des Nutzers (Zielrechner):**

- Der SSH-Dienst läuft. Falls nicht, einmalig direkt am Zielrechner ausführen:
  ```
  sudo systemctl enable --now sshd
  ```
- Der Admin hat dort ein Konto mit sudo-Rechten.
- Jeder Nutzer, der das Skript starten soll, braucht ebenfalls sudo-Rechte (Gruppe `wheel`), siehe Schritt B4.

**Schritt B1:** Am Rechner des Admins ein Terminal öffnen.

**Schritt B2:** Den Zielrechner festlegen. `admin` durch den Admin-Kontonamen auf dem Zielrechner und `rechnername` durch dessen Namen oder IP-Adresse ersetzen. Die Angabe gilt, solange dieses Terminal offen ist.

```
ZIEL=admin@rechnername
```

**Schritt B3:** Dieser Befehl erledigt auf dem Zielrechner alles auf einmal: Er lädt das Skript von GitHub in den Home-Ordner des Admin-Kontos (nicht nach `/tmp`, damit es dort niemand austauschen kann), installiert es für alle Nutzer, löscht die Kopie wieder und legt den Startmenü-Eintrag für alle Nutzer an.

```
ssh -t "$ZIEL" "curl -fsSL https://raw.githubusercontent.com/jinxblackzoo/manjaro_update_script/main/manjaro-update.sh -o manjaro-update.sh && sudo install -m 755 manjaro-update.sh /usr/local/bin/manjaro-update && rm -f manjaro-update.sh && printf '%s\n' '[Desktop Entry]' 'Type=Application' 'Name=System-Update' 'Comment=Manjaro, AUR und Flatpak aktualisieren' 'Exec=manjaro-update' 'Icon=system-software-update' 'Terminal=true' 'Categories=System;' | sudo tee /usr/share/applications/manjaro-update.desktop >/dev/null && echo 'Installation erfolgreich.'"
```

**Schritt B4:** Prüfen, welche Nutzer sudo-Rechte haben. Angezeigt wird eine Zeile wie `wheel:x:998:anna,peter`. Alle Namen hinter dem letzten Doppelpunkt können das Skript nutzen.

```
ssh "$ZIEL" "getent group wheel"
```

Fehlt ein Nutzer, kann er hinzugefügt werden. `benutzername` durch den Kontonamen ersetzen. Der Nutzer muss sich danach einmal ab- und wieder anmelden.

> **Achtung:** Die Gruppe `wheel` gibt dem Nutzer **volle Administrator-Rechte** auf dem Rechner.

```
NUTZER=benutzername
ssh -t "$ZIEL" "sudo gpasswd -a $NUTZER wheel"
```

**Empfehlung zur SSH-Sicherheit:** Anmeldung per SSH-Schlüssel statt Passwort verwenden und den SSH-Dienst nur im eigenen Netz oder per VPN erreichbar machen.

---

## Benutzung

Im Startmenü auf **System-Update** klicken oder im Terminal eingeben:

```
manjaro-update
```

Passwort (oder Fingerabdruck) eingeben und warten. Am Ende erscheint eine Zusammenfassung. Mit Enter schließt sich das Fenster.

Die Ausgaben der Paketprogramme erscheinen absichtlich auf Englisch, damit das Skript Fehlermeldungen zuverlässig erkennen kann.

---

## Das Ergebnis verstehen

Am Ende steht ein farbiger Balken:

| Balken | Bedeutung |
|---|---|
| **pink**: `UPDATE ERFOLGREICH ABGESCHLOSSEN` | Alles in Ordnung. Steht darunter ein gelber Hinweis, bitte die `[!]`-Zeilen lesen. |
| **rot**: `UPDATE MIT FEHLERN BEENDET` | Etwas konnte nicht automatisch behoben werden. Darüber steht der Fehlerbericht. |

Die Zeilen der Zusammenfassung:

| Zeichen | Bedeutung |
|---|---|
| `[OK]` (grün) | Schritt erfolgreich |
| `[!]` (gelb) | Hinweis, z.B. zurückgestelltes AUR-Paket oder Flatpak ohne Sicherheitsupdates |
| `[FEHLER]` (rot) | Schritt fehlgeschlagen |
| `[--]` (grau) | übersprungen oder nicht installiert |

---

## Wenn ein Fehler auftritt

Der Fehlerbericht ist bereits als Frage an eine KI formuliert (z.B. ChatGPT, Claude, Le Chat). Man muss nichts dazu erklären:

1. Den Text zwischen `FEHLERBERICHT ANFANG` und `FEHLERBERICHT ENDE` mit der Maus markieren.
2. Mit Strg+Umschalt+C kopieren.
3. Im KI-Chat mit Strg+V einfügen und abschicken.

Die KI wird darin gebeten, die Ursache einfach zu erklären, zu sagen, ob man handeln muss oder abwarten kann, Befehle einzeln zum Kopieren zu liefern und vor riskanten Schritten zu warnen.

Die vollständigen Protokolle liegen in `~/.cache/manjaro-update/`. Aufbewahrt werden die letzten 10 Läufe und zusätzlich der letzte Lauf jedes der letzten 10 Tage.

---

## Automatische Aktualisierung und Sicherheit

Bei jedem Start prüft das Skript, ob in diesem Repository eine neuere Version liegt:

1. Es fragt bei GitHub den neuesten Stand (Commit) ab und lädt `manjaro-update.sh` genau aus diesem Stand. Es vergleicht dann die Versionsnummer.
2. Ist die Version neuer, lädt es die Signatur `manjaro-update.sh.sig` aus demselben Stand und prüft sie mit dem im Skript hinterlegten öffentlichen Schlüssel des Herausgebers. Weil beide Dateien aus demselben Commit kommen, passen Skript und Signatur immer zusammen.
3. Nur bei gültiger Signatur wird die neue Version installiert und das Skript startet sich damit neu. In der Zusammenfassung steht dann z.B. `Update-Skript aktualisiert: 1.0.0 -> 1.1.0`.

Was passiert, wenn …

| Situation | Verhalten |
|---|---|
| GitHub nicht erreichbar | Das Update läuft mit der installierten Version, gelber Hinweis. |
| Signatur fehlt oder ist ungültig | Die neue Version wird **nicht** installiert, das Update läuft mit der bisherigen Version, roter Fehler mit Hinweis. |
| Version auf GitHub ist älter oder gleich | Nichts passiert, ältere Versionen werden nie installiert. |
| Skript läuft nicht aus `/usr/local/bin/manjaro-update` | Keine Selbstaktualisierung, z.B. beim Testen einer Kopie. |

**Warum die Signatur wichtig ist:** Das Skript läuft mit Administrator-Rechten. Ohne Signatur könnte jeder, der dieses Repository verändern kann (z.B. nach einer Übernahme des GitHub-Kontos), Schadcode auf alle Nutzer-Rechner verteilen. Mit Signatur braucht ein Angreifer zusätzlich den privaten Schlüssel des Herausgebers, der nicht bei GitHub liegt.

---

## Datenschutz

- Im Fehlerbericht werden der persönliche Ordnerpfad (`/home/name` → `~`) und der Rechnername automatisch ersetzt.
- Der Bericht enthält weiterhin Systemdaten (Manjaro-Version, Kernel, Desktop, Programmversionen) und Paketnamen. Diese werden an den KI-Anbieter gesendet. Bitte vor dem Absenden kurz durchlesen.
- Die Protokolle in `~/.cache/manjaro-update/` sind **nicht** anonymisiert.
- Das Skript selbst sendet keine Daten. Es ruft nur die Paketquellen, das AUR, Flathub, GitHub (api.github.com und raw.githubusercontent.com für die Selbstaktualisierung) sowie zur Internetprüfung manjaro.org, archlinux.org und flathub.org auf. Diese Dienste sehen dabei, wie bei jedem Abruf, die IP-Adresse des Rechners.

---

## Deinstallieren

**Installation A:**

```
sudo rm /usr/local/bin/manjaro-update
rm -f ~/.local/share/applications/manjaro-update.desktop
```

**Installation B** (vorher Schritt B2 ausführen):

```
ssh -t "$ZIEL" "sudo rm -f /usr/local/bin/manjaro-update /usr/share/applications/manjaro-update.desktop"
```

---

## Für den Herausgeber: neue Version veröffentlichen

Dieser Abschnitt ist nur für den Herausgeber des Skripts gedacht. Signiert wird mit dem SSH-Schlüssel `~/.ssh/id_ed25519`, dessen öffentlicher Teil im Skript als `SIGNER_KEY` hinterlegt ist.

**1. Änderungen machen** in `manjaro-update.sh` und die Versionsnummer erhöhen, z.B. von `1.0.0` auf `1.1.0`:

```
SCRIPT_VERSION="1.1.0"
```

Ohne höhere Versionsnummer aktualisiert sich kein Nutzer-Rechner.

**2. In den Repository-Ordner wechseln und die Syntax prüfen:**

```
cd ~/Dokumente/GitHub/manjaro_update_script
bash -n manjaro-update.sh && echo "Syntax OK"
```

**3. Signieren.** Die alte Signatur wird gelöscht, dann wird neu signiert. Hat der Schlüssel ein Passwort, wird es abgefragt. Nach dem Signieren darf `manjaro-update.sh` nicht mehr verändert werden, sonst ist die Signatur ungültig.

```
rm -f manjaro-update.sh.sig
ssh-keygen -Y sign -f ~/.ssh/id_ed25519 -n manjaro-update manjaro-update.sh
```

**4. Signatur zur Kontrolle prüfen.** Es muss `Good "manjaro-update" signature` erscheinen.

```
ssh-keygen -Y verify -f <(printf 'manjaro-update namespaces="manjaro-update" %s\n' "$(cut -d' ' -f1,2 ~/.ssh/id_ed25519.pub)") -I manjaro-update -n manjaro-update -s manjaro-update.sh.sig < manjaro-update.sh
```

**5. Hochladen:**

```
git add manjaro-update.sh manjaro-update.sh.sig README.md
git commit -m "Version 1.1.0"
git push
```

Alle Nutzer-Rechner holen sich die neue Version beim nächsten Start automatisch. Nur der Download-Link für Neuinstallationen (Installation A/B) kann bis zu etwa 5 Minuten lang noch die vorherige Version liefern.

**Wichtig:**

- **Schlüssel sichern:** Geht der private Schlüssel `~/.ssh/id_ed25519` verloren, können keine neuen Versionen mehr veröffentlicht werden. Die Nutzer müssten das Skript dann einmal von Hand neu installieren. Ein sicheres Backup, z.B. verschlüsselt auf einem USB-Stick, ist dringend empfohlen.
- **Schlüssel wechseln:** Eine Version veröffentlichen, die den neuen öffentlichen Schlüssel als `SIGNER_KEY` enthält, aber **noch mit dem alten Schlüssel** signiert ist. Erst die Versionen danach werden mit dem neuen Schlüssel signiert.
- **Privaten Schlüssel nie hochladen.** In das Repository gehören nur `manjaro-update.sh`, `manjaro-update.sh.sig`, `README.md` und `LICENSE`.

---

## Lizenz

MIT-Lizenz, siehe [LICENSE](LICENSE).
