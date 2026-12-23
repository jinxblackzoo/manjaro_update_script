# Manjaro Update-Skript

Ein Update-Skript für Manjaro Linux, das auch Nutzern mit wenig Linux-Erfahrung ein sicheres Gefühl gibt: Es aktualisiert das System, behebt häufige Probleme selbst, bleibt bei Fehlern offen und liefert einen fertigen Update-Bericht, den man einfach in einen KI-Chat kopieren kann.

Das Skript aktualisiert sich selbst von diesem Repository. Neue Versionen werden nur installiert, wenn sie vom Herausgeber digital signiert sind.

---

## Inhalt

- [Was macht das Skript?](#was-macht-das-skript)
- [Installation A: selbst am eigenen Rechner](#installation-a-selbst-am-eigenen-rechner)
- [Installation B: für Admins per SSH](#installation-b-für-admins-per-ssh)
- [Benutzung](#benutzung)
- [Das Ergebnis verstehen](#das-ergebnis-verstehen)
- [Wenn ein Fehler auftritt](#wenn-ein-fehler-auftritt)
- [Wenn nach einem Update nichts mehr geht](#wenn-nach-einem-update-nichts-mehr-geht)
- [Automatische Aktualisierung und Sicherheit](#automatische-aktualisierung-und-sicherheit)
- [Datenschutz](#datenschutz)
- [Deinstallieren](#deinstallieren)
- [Für den Herausgeber: neue Version veröffentlichen](#für-den-herausgeber-neue-version-veröffentlichen)
- [Lizenz](#lizenz)

---

## Was macht das Skript?

Das Skript arbeitet in 8 Kapiteln, immer in dieser Reihenfolge. Das Skript selbst ist genauso aufgebaut: Jedes Kapitel hat dort eine eigene Überschrift, z.B. `# ===== 3. System-Update (Fälle 3.1-3.15) =====`.

Das Skript bricht bei einem Fehler nicht ab, sondern macht so viel wie möglich und sammelt alle Probleme für den Bericht am Ende.

Die Tabellen zeigen alle Fälle, die das Skript erkennt oder erkennen soll:

- **Art:** `automatisch` = das Skript behebt das Problem selbst, `Hinweis` = das Skript meldet das Problem mit Handlungsempfehlung, `Schutz` = das Skript hält das Update an, bevor Schaden entsteht
- **Status:** `eingebaut` = im Skript vorhanden, `teilweise` = teilweise vorhanden, `geplant` = noch nicht im Skript, `verworfen` = bedacht, aber bewusst nicht eingebaut (Begründung in der Tabelle)

### 1. Start

Protokoll anlegen, prüfen, dass das Skript nicht als root läuft, Internetverbindung und Administrator-Rechte prüfen, das Skript selbst aktualisieren (siehe [Automatische Aktualisierung und Sicherheit](#automatische-aktualisierung-und-sicherheit)).

### 2. Vorab-Prüfungen

Prüfen, ob gefahrlos aktualisiert werden kann.

| Fall | Situation | Lösung | Art | Status |
|---|---|---|---|---|
| **2.1** | Zu wenig Speicherplatz auf der Systempartition (auch während des Updates) | Alte Pakete aus dem Paket-Cache entfernen | automatisch | eingebaut |
| **2.2** | Akku fast leer: Bricht das Update mittendrin ab, kann das System beschädigt werden | Bei unter 30 % im Akkubetrieb (bei mehreren Akkus: wenn alle darunter liegen) warnen und bis zu 5 Minuten auf das Netzteil warten, sonst abbrechen. Hinweis, das Skript mit angeschlossenem Netzteil erneut zu starten | Schutz | eingebaut |
| **2.3** | `/boot` ist voll (eigene Boot-Partition): Der neue Kernel passt nicht drauf, der Rechner startet danach nicht mehr | Nicht eingebaut, weil der Fall auf Manjaro sehr selten ist: Der Installer legt keine eigene `/boot`-Partition an, Manjaro überschreibt pro Kernel-Serie die alten Dateien statt sie zu sammeln, alte Kernel ohne Unterstützung entfernt Fall 7.10, und `pacman` prüft den Platz für den Kernel selbst | Schutz | verworfen |
| **2.4** | Falsche Systemuhr: Signaturen gelten als „noch nicht gültig“, das Update scheitert | Ist die automatische Zeit-Synchronisation (NTP) aus, wird sie eingeschaltet. Läuft ein anderer Zeitdienst (`chrony`, `ntpd`), bleibt alles, wie es ist. Scheitert schon die Internet-Prüfung beim Start und liegt die Uhrzeit vor der letzten Paket-Installation, stellt das Skript die Uhr und prüft erneut. Klappt das nicht, meldet es die Uhr als Ursache statt „Keine Internetverbindung“, mit dem Hinweis, dass bei wiederholt falscher Uhr wahrscheinlich die Batterie auf der Hauptplatine (CMOS-Batterie) leer ist | automatisch | eingebaut |
| **2.5** | Gesperrte Pakete (`IgnorePkg` in `/etc/pacman.conf`) führen zu Teil-Updates | Hinweis, welche installierten Pakete vom Update ausgeschlossen sind, mit Handlungsempfehlung. Nichts wird automatisch geändert, weil die Sperrung bewusst gesetzt sein kann. Scheitert das System-Update an einer Abhängigkeit und kommt ein gesperrtes Paket in der Fehlermeldung vor, steht zusätzlich im Update-Bericht, dass die Sperrung das Update vermutlich blockiert | Hinweis | eingebaut |
| **2.6** | Kein Schnappschuss vor dem Update: Bei Problemen gibt es keinen Weg zurück | Bei Btrfs mit der Standard-Aufteilung von Manjaro werden Timeshift und `timeshift-autosnap-manjaro` nachinstalliert (Fall 4.5), bei GRUB auch `grub-btrfs` für die Schnappschüsse im Startmenü. Danach entsteht vor jedem Update automatisch ein Schnappschuss. Sonst erscheint ein Hinweis (siehe unten) | automatisch | eingebaut |

**Zu 2.6 (Schnappschuss):** Timeshift ist eine Zeitmaschine nur für das System, also für Programme, Einstellungen und Kernel. Persönliche Daten in `/home` sichert es nicht. Geht ein Update schief, kann man das System auf den Stand vor dem Update zurücksetzen. Gegen einen Festplattenausfall hilft es nicht, dafür braucht man eine echte Datensicherung auf einem anderen Laufwerk.

- **Btrfs** (Manjaro-Standard): Ein Schnappschuss dauert Sekunden und braucht anfangs fast keinen Platz. Fehlt Timeshift und liegt das System im Unterbereich `@`, installiert das Skript Timeshift und `timeshift-autosnap-manjaro`. Nutzt der Rechner GRUB und fehlt `grub-btrfs`, kommt es dazu. Das geschieht erst nach dem System-Update, deshalb entsteht der erste Schnappschuss beim nächsten Lauf. Alte Schnappschüsse löscht `timeshift-autosnap-manjaro` selbst (Standard: höchstens 3).
- **Btrfs mit anderer Aufteilung:** Hier funktioniert Timeshift nicht. Es erscheint ein Hinweis, Schnappschüsse mit Hilfe einzurichten.
- **Timeshift installiert, aber ohne `timeshift-autosnap-manjaro`:** Es erscheint ein Hinweis mit dem Befehl zur Installation. Das Paket wird nicht automatisch installiert, weil es vielleicht bewusst entfernt wurde.
- **ext4:** Timeshift müsste jede Systemdatei kopieren. Das dauert lange und braucht viel Platz. Deshalb wird nichts installiert, es erscheint nur ein Hinweis mit Anleitung.
- **Snapper vorhanden:** Das Skript tut nichts.

### 3. System-Update

Die System-Pakete mit `pacman -Syu` aktualisieren. Scheitert das Update, sucht das Skript nach einer Lösung und versucht es bis zu 3-mal.

**Allgemeine Probleme:**

| Fall | Situation | Lösung | Art | Status |
|---|---|---|---|---|
| **3.1** | Paketdatenbank gesperrt (z.B. nach einem Absturz) | Bis zu 60 Sekunden warten, dann eine verwaiste Sperrdatei entfernen. Benutzt noch ein Programm die Sperrdatei oder läuft ein anderes Paketprogramm: Hinweis, es zu schließen | automatisch | eingebaut |
| **3.2** | Veraltete Signatur-Schlüssel (Keyrings) | Keyrings aktualisieren, notfalls den Schlüsselbund neu einrichten | automatisch | eingebaut |
| **3.3** | Langsame oder veraltete Spiegelserver, Downloadfehler | Schnelle, aktuelle Spiegelserver suchen und die Paketdatenbanken neu laden | automatisch | eingebaut |
| **3.4** | Beschädigte Paketdatenbanken | Paketdatenbanken komplett neu laden | automatisch | eingebaut |

**Ein Paket blockiert das Update** (z.B. `installing audit (4.2.2-1) breaks dependency 'audit=4.2.1' required by lib32-audit`):

| Fall | Situation | Lösung | Art | Status |
|---|---|---|---|---|
| **3.5** | Das Paket ist noch in den Manjaro-Paketquellen, passt aber nicht zur neuen Version einer Abhängigkeit (die Manjaro-Server sind noch nicht synchron) | Spiegelserver aktualisieren und neu versuchen. Klappt es nicht: Hinweis, das Skript in ein paar Tagen erneut zu starten | automatisch | eingebaut |
| **3.6** | Das Paket wurde aus den Manjaro-Paketquellen entfernt und wird von nichts mehr gebraucht, auch nicht über eine Kette anderer Pakete | Die ganze Kette entfernen und das System-Update neu starten | automatisch | eingebaut |
| **3.7** | Das Paket wurde entfernt und wird noch gebraucht, aber die **neuen** Versionen der abhängigen Pakete brauchen es nicht mehr | Nur dieses Paket entfernen (mit Sicherungskopie aus dem Paket-Cache) und das System-Update neu starten | automatisch | eingebaut |
| **3.8** | Das Paket wurde von Manjaro ins AUR verschoben und wird noch gebraucht | Paket vorübergehend entfernen (mit Sicherungskopie) und das System-Update ausführen. In Kapitel 5 wird die passende neue Version mit `yay` aus dem AUR installiert. Scheitert der AUR-Bau: Update-Bericht mit Handlungsempfehlung | automatisch | eingebaut |
| **3.9** | Das Paket wurde entfernt, wird noch gebraucht und existiert auch nicht im AUR | Nichts löschen, Update-Bericht mit Handlungsempfehlung | Hinweis | eingebaut |
| **3.10** | Das Paket wurde vom Nutzer selbst installiert | Nichts löschen, Update-Bericht mit Handlungsempfehlung | Hinweis | eingebaut |
| **3.11** | Ein offizielles Paket wird durch ein anderes ersetzt (`Replace X with Y?`) | `pacman` erledigt das automatisch | automatisch | eingebaut |
| **3.12** | Paketkonflikt (`X and Y are in conflict. Remove Y?`): Mit `--noconfirm` antwortet `pacman` „Nein“, das Update scheitert | Wie bei 3.6/3.7: Wird Y von nichts mehr gebraucht und nur als Abhängigkeit installiert, automatisch entfernen. Sonst Update-Bericht. Bisher gibt es nur einen allgemeinen Hinweis im Update-Bericht | automatisch | teilweise |
| **3.13** | Dateikonflikt (`exists in filesystem`), z.B. durch `pip install` ohne Paketverwaltung | Update-Bericht mit verständlichem Hinweis, welche Datei betroffen ist und woher sie stammt. Kein automatisches Überschreiben, das ist zu riskant. Bisher gibt es nur einen allgemeinen Hinweis | Hinweis | teilweise |
| **3.14** | Ein Schritt nach der Installation scheitert (z.B. Initramfs erzeugen, NVIDIA-/DKMS-Module bauen), obwohl die Pakete schon installiert sind | Nach jedem System-Update die Ausgabe der Nacharbeiten durchsuchen, egal ob `pacman` Erfolg meldet. Betrifft der Fehler Initramfs, Kernel-Module (DKMS, NVIDIA), GRUB oder Microcode: rote Warnung „Rechner NOCH NICHT neu starten“, Fehler und Abschnitt im Update-Bericht. Der Neustart-Hinweis aus 7.6 und die Kernel-Schritte aus 7.5 und 7.10 entfallen dann. Andere fehlgeschlagene Nacharbeiten: nur ein gelber Hinweis. Er wird bei den nächsten Läufen wiederholt, bis der Schritt wieder fehlerfrei gelaufen ist | Hinweis | eingebaut |
| **3.15** | Der automatische Timeshift-Schnappschuss vor dem Update scheitert. Der Haken von `timeshift-autosnap` bricht dann das ganze Update ab | Update einmal ohne Schnappschuss wiederholen (`SKIP_AUTOSNAP=1`), beim System-Update und beim AUR-Update. Das wird als Fehler gemeldet und steht im Update-Bericht, damit Timeshift repariert wird | automatisch | eingebaut |

**Absicherung bei 3.6 bis 3.8:**

- Pakete werden nur entfernt, wenn sie nur als Abhängigkeit installiert wurden und nachweislich kein anderes Programm sie mehr braucht (auch nicht optional).
- Schlägt das System-Update nach 3.7 oder 3.8 trotzdem fehl, werden die entfernten Pakete aus der Sicherungskopie wiederhergestellt.
- Ohne Sicherungskopie im Paket-Cache entfernt das Skript bei 3.7 und 3.8 nichts, sondern gibt eine Handlungsempfehlung.
- Die Prüfung läuft pro Paket und Lauf nur einmal.
- Jedes automatisch entfernte Paket steht als gelber Hinweis (`[!]`) in der Zusammenfassung.

### 4. Werkzeuge

Nur nach erfolgreichem System-Update. Schlägt das System-Update fehl, werden keine Werkzeuge nachinstalliert, um Teil-Updates zu vermeiden. Scheitert eine Installation, erscheint ein gelber Hinweis und das Update läuft weiter.

| Fall | Situation | Lösung | Art | Status |
|---|---|---|---|---|
| **4.1** | `arch-audit` fehlt (für die Sicherheitsprüfung 7.4) | Aus den offiziellen Paketquellen installieren | automatisch | eingebaut |
| **4.2** | `yay` fehlt (für die AUR-Updates) | Zuerst aus den offiziellen Paketquellen installieren. Nur wenn es dort eindeutig nicht gefunden wird: `git` und `base-devel` installieren und `yay` ohne Root-Rechte in einem temporären Ordner aus dem AUR bauen. Der Bau führt ohne Rückfrage ein Skript aus der Community aus | automatisch | eingebaut |
| **4.3** | `pacman-contrib` fehlt (enthält `paccache` zum Aufräumen des Paket-Caches, Fall 7.8) | Aus den offiziellen Paketquellen installieren | automatisch | eingebaut |
| **4.4** | `smartmontools` fehlt (enthält `smartctl` für die Festplatten-Prüfung, Fall 7.17) | Aus den offiziellen Paketquellen installieren | automatisch | eingebaut |
| **4.5** | Timeshift fehlt auf einem Btrfs-System mit Unterbereich `@` (Fall 2.6), oder es fehlt `grub-btrfs` für die Schnappschüsse im Startmenü | `timeshift` und `timeshift-autosnap-manjaro` aus den offiziellen Paketquellen installieren. Nutzt der Rechner GRUB, zusätzlich `grub-btrfs`. Das Startmenü wird beim nächsten Schnappschuss automatisch ergänzt | automatisch | eingebaut |
| **4.6** | Werkzeug für die Zwischenablage fehlt (für den UPDATE-BERICHT) | Bei einer grafischen Sitzung aus den offiziellen Paketquellen installieren: `xclip` unter X11, `wl-clipboard` unter Wayland. Ohne grafische Oberfläche wird nichts installiert | automatisch | eingebaut |

### 5. AUR-Update

Nur nach erfolgreichem System-Update und wenn `yay` installiert ist. Zuerst werden die Pakete aus Fall 3.8 neu aus dem AUR installiert, dann alle AUR-Pakete aktualisiert. Schlägt das AUR fehl, sind die System-Updates trotzdem schon installiert.

| Fall | Situation | Lösung | Art | Status |
|---|---|---|---|---|
| **5.1** | Fehlende PGP-Schlüssel bei AUR-Paketen | Schlüssel von einem Schlüsselserver importieren | automatisch | eingebaut |
| **5.2** | Kaputte Build-Ordner bei AUR-Paketen | AUR-Pakete mit frischen Build-Ordnern neu bauen | automatisch | eingebaut |
| **5.3** | Ein AUR-Paket braucht eine neuere Version, als Manjaro gerade anbietet (z.B. neueres Rust, Go, CMake, Meson, Python, Node.js, GCC) | Dieses Paket überspringen, alle anderen trotzdem aktualisieren. Nach **4 Tagen in Folge** wird ein Fehler gemeldet (pro Tag zählt nur der letzte Lauf, Tage ohne Lauf zählen nicht). Vorher prüft das Skript, zu welchem Paket das zu alte Werkzeug gehört: Wird Rust über `rustup` verwaltet, aktualisiert es Rust mit `rustup update stable` (ohne Administrator-Rechte) und baut neu. Gehört das Werkzeug zu keinem Paket (selbst installiert, z.B. Node.js über `nvm`), erscheint der Hinweis, dass Warten auf Manjaro nicht hilft | automatisch | eingebaut |

### 6. Flatpak und Snap

| Fall | Situation | Lösung | Art | Status |
|---|---|---|---|---|
| **6.1** | Beschädigte Flatpak-Installation | Flatpak-Installation reparieren | automatisch | eingebaut |
| **6.2** | Ein Flatpak-Programm baut auf einer veralteten Grundlage auf, die keine Sicherheitsupdates mehr bekommt (end-of-life) | Hinweis mit den Namen der betroffenen Programme. Ändern kann das nur der Hersteller | Hinweis | eingebaut |
| **6.3** | Ungenutzte Flatpak-Bausteine belegen Platz, z.B. nach dem Umstieg eines Programms auf eine neuere Grundlage | Nach erfolgreichem Flatpak-Update `flatpak uninstall --unused` ausführen. Programme und persönliche Daten bleiben erhalten. Braucht ein Programm einen Baustein später wieder, lädt Flatpak ihn neu. Geschützte (gepinnte) Bausteine rührt das Skript nie an. Nutzt sie nachweislich kein Programm mehr, erinnert der UPDATE-BERICHT einmal daran | automatisch | eingebaut |
| **6.4** | Snap-Pakete werden nicht aktualisiert | Ist `snap` installiert, `sudo snap refresh` ausführen. Scheitert das und läuft der Dienst `snapd` nicht, wird er einmal gestartet. Er wird nicht dauerhaft eingeschaltet, kann aber bis zum nächsten Neustart weiterlaufen. Scheitert das, Update-Bericht mit Hinweis | automatisch | eingebaut |

### 7. Nachkontrolle

Hier wird **nichts automatisch gelöscht**, außer beim Paket-Cache (7.8), bei alten Kerneln ohne Sicherheitsupdates (7.10) und bei der überflüssigen Datei `mirrorlist.pacnew` (7.7). Geplant ist es auch für alte Systemprotokolle (7.13) und Caches von Programmierwerkzeugen (7.16). Persönliche Daten wie der Papierkorb oder Programmdaten werden nie gelöscht.

| Fall | Situation | Lösung | Art | Status |
|---|---|---|---|---|
| **7.1** | Verwaiste Pakete: Sie wurden nur als Abhängigkeit installiert und werden von keinem Programm mehr gebraucht (oft Bauwerkzeuge alter AUR-Installationen) | Liste mit Gesamtgröße anzeigen und erklären, wie man nicht genutzte Pakete entfernt. Kein automatisches Löschen, weil man manche davon direkt nutzen kann (z.B. Java, Go oder `rustup`). Belegen sie zusammen mehr als 2 GB, kommen sie in den UPDATE-BERICHT (siehe unten) | Hinweis | eingebaut |
| **7.2** | Ein Fremdpaket existiert weder in den Manjaro-Paketquellen noch im AUR und bekommt nie wieder Updates | Hinweis „bekommt keine Updates mehr“ mit Handlungsempfehlung. Gibt sich das Paket als ein Paket aus, das es in den Paketquellen gibt (z.B. `linux-firmware-meta` → `linux-firmware`), nennt der Hinweis diesen Nachfolger und den Befehl zum Wechsel. Zum Entfernen wird `pacman -R` empfohlen, nicht `-Rs`, weil `-Rs` bei Sammelpaketen wichtige Pakete wie Firmware mitentfernen kann | Hinweis | eingebaut |
| **7.3** | Ein AUR-Paket hat keinen Betreuer mehr oder ist seit mindestens 90 Tagen als veraltet markiert | Hinweis „im AUR nicht mehr gepflegt“ mit Handlungsempfehlung | Hinweis | eingebaut |
| **7.4** | Ein installiertes Paket hat eine bekannte hohe (`High`) oder kritische (`Critical`) Sicherheitslücke | Hinweis mit Handlungsempfehlung (siehe unten) | Hinweis | eingebaut |
| **7.5** | Der installierte Kernel wird von Manjaro nicht mehr unterstützt: keine Sicherheitsupdates mehr, Treiber gehen irgendwann kaputt | Hinweisblock mit Foto-Anweisung und Notfallschritten. Der neueste LTS-Kernel wird nur installiert, wenn der Nutzer genau `KERNEL UPDATE` eintippt (siehe unten) | Hinweis | eingebaut |
| **7.6** | Neustart nötig (neuer Kernel, `systemd`, `glibc`): Bis zum Neustart können Geräte wie USB oder WLAN ausfallen | Hinweis „Bitte neu starten“ mit Grund, wenn die Treiberdateien des laufenden Kernels fehlen (Kernel wurde aktualisiert) oder in diesem Lauf `systemd`, `glibc`, Firmware (`linux-firmware`), Prozessor-Microcode (`intel-ucode`, `amd-ucode`) oder ein NVIDIA-Treiber aktualisiert wurde. Kein automatischer Neustart. Hat Fall 7.5 schon zum Neustart geraten, erscheint kein zweiter Hinweis | Hinweis | eingebaut |
| **7.7** | `.pacnew`-Dateien: Neue Konfigurationsdateien (z.B. `/etc/pacman.conf.pacnew`) wurden nicht übernommen, was später zu Fehlern führen kann | Hinweis mit Liste und eigener, fertiger Frage an eine KI (UPDATE-BERICHT, siehe unten). Kein automatisches Zusammenführen, das ist zu riskant. Nur `/etc/pacman.d/mirrorlist.pacnew` wird automatisch gelöscht | Hinweis | eingebaut |
| **7.8** | Der Paket-Cache wächst unbegrenzt (oft mehrere GB) | Nur nach erfolgreichem System-Update aufräumen (siehe unten). Der frei gewordene Platz steht in der Zusammenfassung | automatisch | eingebaut |
| **7.9** | Firmware-Updates (BIOS, SSD, Dock) über `fwupd` | Nur Hinweis, dass Updates verfügbar sind. Firmware automatisch einzuspielen ist zu riskant | Hinweis | geplant |
| **7.10** | Nach einem Kernel-Wechsel (7.5) bleibt der alte Kernel ohne Sicherheitsupdates installiert. Er belegt Platz auf `/boot` und steht weiter im Startmenü | Automatisch mit `mhwd-kernel -r` entfernen (siehe unten) | automatisch | eingebaut |
| **7.11** | Der Speicherplatz auf der Systempartition wird knapp. Läuft sie voll, scheitern Updates und Programme | Weniger als 10 % und weniger als 20 GB frei: gelber Hinweis. Weniger als 5 % und weniger als 5 GB frei, oder unter 2 GB: Fehler (oranger Balken). Nur dann misst das Skript die üblichen Platzfresser (z.B. Papierkorb, Downloads, Flatpak) und nennt ihre Größe, nie Dateinamen. Liegt `/home` auf einer anderen Partition, rät es nicht zum Leeren des Papierkorbs, weil das dort nichts bringt. Es löscht nichts | Hinweis | eingebaut |
| **7.12** | Ein Hintergrunddienst des Systems ist abgestürzt (`systemctl --failed`) | Hinweis mit Namen der Dienste. Details kommen in den Update-Bericht für die KI | Hinweis | geplant |
| **7.13** | Die Systemprotokolle (Journal) belegen viel Platz | Protokolle, die älter als 4 Wochen sind, löschen. Vorher prüfen, ob Manjaro sie nicht schon selbst begrenzt | automatisch | geplant |
| **7.14** | Die regelmäßige SSD-Pflege (TRIM, `fstrim.timer`) ist ausgeschaltet. Die SSD wird mit der Zeit langsamer | Einschalten | automatisch | geplant |
| **7.15** | Alte Btrfs-Schnappschüsse belegen unbemerkt viel Platz | Hinweis, wenn sie sehr viel Platz belegen. Nichts automatisch löschen | Hinweis | geplant |
| **7.16** | Caches von Programmierwerkzeugen (`pip`, `npm`, `cargo`, `go`) wachsen auf viele GB | Aufräumen mit den Befehlen der jeweiligen Werkzeuge. Betrifft nur Rechner, auf denen programmiert wird | automatisch | geplant |
| **7.17** | Eine Festplatte meldet über ihre Selbstdiagnose (SMART), dass sie bald ausfällt. Ohne Warnung droht Datenverlust | Gespeicherten Zustand jeder Festplatte abfragen (kein langer Test, siehe unten). Bei Problemen deutliche Warnung „Sofort Daten sichern!“ und Update-Bericht | Hinweis | eingebaut |

**Zu 7.1 (nicht mehr gebrauchte Pakete):** Das Skript löscht diese Pakete nie selbst. Belegen sie zusammen mehr als 2 GB, kommen sie in den UPDATE-BERICHT. Bei einem erfolgreichen Update erscheint er dafür nur einmal, danach steht nur noch „schon gemeldet“ in der Zusammenfassung. Darin steht für jedes Paket die Größe, die Beschreibung und eine Gruppe: „bringt Befehle mit“ (wird vielleicht direkt benutzt) oder „Bibliothek oder Daten“. Fragt man die KI danach, soll sie die Pakete in „kann weg“ und „besser behalten“ einteilen, bei Werkzeugen erst nachfragen, ob man sie nutzt, und einen Befehl zum Entfernen (ohne `-s`) sowie einen zum Zurückholen geben.

**Zu 7.2 und 7.3:** Für diese Prüfung fragt das Skript die Namen der Fremdpakete beim AUR ab. Ist das AUR nicht erreichbar, wird die Prüfung mit einem Hinweis übersprungen.

**Zu 7.4 (Sicherheitsprüfung):** Ist `arch-audit` installiert, prüft das Skript die installierten Pakete anhand der Sicherheitsdaten von Arch Linux. Die Prüfung läuft auch dann, wenn das System-Update fehlgeschlagen ist. Die Handlungsempfehlung hängt vom System-Update ab:

- **System-Update fehlgeschlagen:** Zuerst den Fehler beim System-Update mithilfe des Update-Berichts beheben und das Skript dann erneut starten, damit verfügbare Sicherheitsupdates installiert werden.
- **System-Update erfolgreich:** Die genannten Programme vorerst nur bei Bedarf nutzen und das Skript in ein paar Tagen erneut starten. Manjaro testet die Korrektur möglicherweise noch, oder die Entwickler arbeiten noch daran.

Ohne hohe oder kritische Befunde steht in der Zusammenfassung `[OK]`. Die Daten von Arch Linux ersetzen keine vollständige Sicherheitsprüfung für Manjaro.

**Zu 7.5 (Kernel nicht mehr unterstützt):** Ein Kernel gilt als nicht mehr unterstützt (end-of-life), wenn er nicht mehr in der Liste von `mhwd-kernel -l` steht. Solange er unterstützt wird, schlägt das Skript keinen Wechsel vor, auch wenn es einen neueren Kernel gibt. Geprüft werden nur Manjaro-Kernel. Kernel aus dem AUR (z.B. `linux-zen`) und Echtzeit-Kernel (`-rt`, für Spezialanwendungen wie Tonstudios) werden übersprungen. Der Ablauf:

- **Ziel-Kernel:** Das Skript fragt bei kernel.org ab, welche Kernel-Serien LTS (Langzeit-Unterstützung) sind, und wählt den neuesten LTS-Kernel, den Manjaro anbietet. LTS-Serien, die kernel.org selbst als beendet markiert, zählen nicht.
- **Schon installiert:** Ist der Ziel-Kernel bereits installiert, läuft aber noch nicht, erscheint nur der Hinweis, den Rechner neu zu starten. Das Startmenü startet automatisch den neuesten Kernel.
- **Hinweisblock:** Er erklärt das Risiko, bittet darum, den Block mit dem Handy zu fotografieren, und beschreibt den Notfall: im Startmenü (GRUB) unter „Advanced options for Manjaro“ den alten Kernel starten und den neuen mit `sudo mhwd-kernel -r` wieder entfernen.
- **Bestätigung:** Nur wenn der Nutzer genau `KERNEL UPDATE` eintippt, wird der Kernel mit `sudo mhwd-kernel -i` installiert. Bei jeder anderen Eingabe bleibt alles, wie es ist, und die Zusammenfassung enthält einen Hinweis.
- **Danach nur noch neu starten:** Die Rückfragen von `pacman` beantwortet das Skript automatisch mit der Voreinstellung. Ist das System nicht aktuell, bricht `mhwd-kernel` dadurch sicher ab. Ob der Kernel wirklich installiert wurde, prüft das Skript selbst, weil `mhwd-kernel` auch bei Fehlern Erfolg meldet.
- **Keine Installationsfrage**, wenn das System-Update fehlgeschlagen ist oder kernel.org nicht erreichbar ist. Dann erscheint nur ein Hinweis mit Handlungsempfehlung.

**Zu 7.7 (`.pacnew`-Dateien):** Bringt ein Paket eine neue Einstellungsdatei mit, die Datei auf dem Rechner wurde aber vorher verändert, überschreibt `pacman` sie nicht. Die neue Fassung liegt dann daneben, z.B. als `/etc/pacman.conf.pacnew`. Meistens ist das harmlos, manchmal fehlt dadurch eine wichtige Änderung. Das Skript sucht in `/etc` nach solchen Dateien:

- **`/etc/pacman.d/mirrorlist.pacnew`** wird automatisch gelöscht. Die Liste der Spiegelserver verwaltet Manjaro selbst mit `pacman-mirrors`. Eine `.pacnew`-Datei ist nie aktiv, das Löschen ändert am System nichts.
- **Alle anderen** stehen in der Zusammenfassung. Zusätzlich erscheint am Ende ein **UPDATE-BERICHT**, auch wenn das Update fehlerfrei war. Das geschieht nur einmal, solange keine neue Fassung dazukommt. Der Bericht enthält die Unterschiede zwischen alter und neuer Fassung (ohne Kommentare, höchstens 150 Zeilen je Datei). Ganz am Ende fragt das Skript, ob der Bericht in die Zwischenablage kopiert werden soll – dann reicht im KI-Chat ein Einfügen mit Strg+V (Fall 4.6).
- **Benutzerkonten-Dateien** (`/etc/passwd`, `/etc/shadow`, `/etc/group`, `/etc/gshadow`) Dateien, die nur der Administrator lesen darf, und `.pacsave`-Dateien stehen nur mit Namen im Bericht, nie mit Inhalt.
- **Datenschutz:** Vor dem Bericht steht eine rote Warnung. Einstellungsdateien können private Daten enthalten. Bitte den Text vor dem Absenden vollständig lesen und Passwörter, Schlüssel und private Namen löschen.

**Zu 7.8 (Paket-Cache):** `pacman` und `yay` heben jede heruntergeladene oder gebaute Paketversion auf. Ohne Aufräumen wächst das auf viele GB an. Das Skript räumt nur nach erfolgreichem System-Update auf, weil die Wiederherstellung bei 3.7/3.8 sonst die Sicherungskopien braucht:

- **`pacman`-Cache:** Von jedem installierten Paket bleiben die aktuelle und eine ältere Version erhalten. Mit der älteren kann man im Notfall zurückwechseln. Pakete, die nicht mehr installiert sind, werden aus dem Cache gelöscht. Ist `paccache` nicht verfügbar, bleibt nur die aktuelle Version erhalten (`pacman -Sc`).
- **`yay`-Cache** (`~/.cache/yay`): Ordner von AUR-Paketen, die nicht mehr installiert sind, werden gelöscht. Bei installierten AUR-Paketen bleibt nur das neueste gebaute Paket. Außerdem werden die heruntergeladenen Archive alter Versionen gelöscht (z.B. `programm-1.0.tar.gz`, wenn schon Version 2.0 installiert ist). Was die aktuelle Version braucht, steht in der Paketbeschreibung `.SRCINFO`. Die Bauanleitung, die Archive der aktuellen Version und das installierte Programm bleiben immer erhalten. Ordner ohne Git-Verwaltung lässt das Skript ganz in Ruhe.

**Zu 7.10 (alten Kernel entfernen):** Läuft ein unterstützter Manjaro-Kernel und war das System-Update erfolgreich, entfernt das Skript alle installierten Manjaro-Kernel, die nicht mehr unterstützt werden, zusammen mit ihren Zusatzmodulen. Der laufende Kernel und andere noch unterstützte Kernel bleiben immer erhalten. Da der laufende Kernel gerade erfolgreich gestartet ist, wird der alte nicht mehr als Notfall-Kernel gebraucht. Scheitert das Entfernen, erscheint ein Hinweis mit dem Befehl zum Entfernen von Hand.

**Zu 7.17 (Festplatten-Gesundheit):** Jede Festplatte und SSD überwacht sich dauerhaft selbst (SMART) und speichert ein Urteil: gesund oder „fällt bald aus“. Das Skript fragt nur dieses Urteil ab. Das dauert unter einer Sekunde, es läuft kein Test und es wird nichts auf die Platte geschrieben. Die Prüfung läuft erst in der Nachkontrolle, weil das nötige Werkzeug (Fall 4.4) erst nach dem System-Update installiert wird.

- **Gesund:** keine Meldung.
- **Defekt droht:** rote Warnung „SOFORT alle wichtigen Daten sichern!“, Fehler in der Zusammenfassung und die SMART-Details im Update-Bericht. Seriennummer und Gerätekennungen werden daraus entfernt.
- **Nicht abfragbar** (z.B. Platte im Ruhezustand, sie wird nicht geweckt): graue Notiz.
- **Übersprungen:** USB-Geräte (unterstützen SMART meist nicht) und Laufwerke im Arbeitsspeicher (`zram`).

### 8. Abschluss

Zusammenfassung anzeigen und, wenn nötig, einen Update-Bericht ausgeben (siehe [Das Ergebnis verstehen](#das-ergebnis-verstehen) und [Wenn ein Fehler auftritt](#wenn-ein-fehler-auftritt)).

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
| **pink**: `UPDATE ERFOLGREICH` | Alles lief durch. Steht darunter ein gelber Hinweis, bitte die `[!]`-Zeilen lesen. |
| **orange**: `UPDATE MIT FEHLERN` | Das System ist aktuell, aber etwas anderes hat nicht geklappt, z.B. ein AUR-Paket oder Flatpak. Auch eine Festplatte mit drohendem Defekt zählt dazu. Darüber steht der Update-Bericht. |
| **rot**: `UPDATE FEHLGESCHLAGEN` | Das System-Update ist gescheitert, wurde abgebrochen, oder ein Neustart wäre gefährlich. Darüber steht der Update-Bericht. Ist die Ursache klar (z.B. kein Internet, falsches Passwort, leerer Akku), steht dort nur die Lösung. |

**Update-Bericht ohne Fehler:** Er erscheint bei einem erfolgreichen Update nur, wenn etwas Neues zu erledigen ist: eine neue `.pacnew`- oder `.pacsave`-Datei, ein vergessener geschützter Flatpak-Baustein (6.3), nicht mehr gebrauchte Pakete belegen erstmals mehr als 2 GB, oder der Speicherplatz wird knapp (7.11). Danach steht nur noch „schon gemeldet“ in der Zusammenfassung. Das Skript merkt sich das in `~/.cache/manjaro-update/gemeldet`. Um den Bericht noch einmal zu sehen, diese Merkliste löschen und das Skript erneut starten:

```
rm ~/.cache/manjaro-update/gemeldet
```

Die Zeilen der Zusammenfassung:

| Zeichen | Bedeutung |
|---|---|
| `[OK]` (grün) | Schritt erfolgreich |
| `[!]` (gelb) | Hinweis, z.B. automatisch entferntes Paket, nicht mehr benötigte oder nicht mehr gepflegte Pakete, Sicherheitsbefund oder fehlgeschlagene Prüfung mit `arch-audit`, fehlgeschlagene Werkzeuginstallation, zurückgestelltes AUR-Paket, Flatpak ohne Sicherheitsupdates, Kernel ohne Sicherheitsupdates oder `.pacnew`-Dateien |
| `[FEHLER]` (rot) | Schritt fehlgeschlagen |
| `[--]` (grau) | übersprungen oder nicht installiert |

---

## Wenn ein Fehler auftritt

Der Update-Bericht ist bereits als Frage an eine KI formuliert (z.B. ChatGPT, Claude, Le Chat). Man muss nichts dazu erklären:

1. Den Bericht kurz durchlesen (siehe [Datenschutz](#datenschutz)).
2. Am Ende fragt das Skript, ob der Update-Bericht in die Zwischenablage kopiert werden soll. Mit Enter bestätigen.
3. Im KI-Chat mit Strg+V einfügen und abschicken.

Erscheint die Frage nicht (z.B. ohne grafische Oberfläche): Den Text zwischen `UPDATE-BERICHT ANFANG` und `UPDATE-BERICHT ENDE` mit der Maus markieren und mit Strg+Umschalt+C kopieren.

Was dringend ist und ob ein Neustart nötig ist, legt das Skript selbst fest. Die KI soll das nur in einfache Worte übersetzen, nicht raten und nicht unnötig beunruhigen. Technische Einzelheiten stehen für Nachfragen ebenfalls im Bericht. Trotzdem können KI-Antworten falsch sein. Im Zweifel nichts ändern und nachfragen.

Die vollständigen Protokolle liegen in `~/.cache/manjaro-update/`. Aufbewahrt werden die letzten 10 Läufe und zusätzlich der letzte Lauf jedes der letzten 10 Tage.

---

## Wenn nach einem Update nichts mehr geht

Voraussetzung sind Schnappschüsse mit Timeshift (Fall 2.6). Ein Schnappschuss setzt nur das **System** zurück (Programme, Einstellungen in `/etc`, Kernel). Persönliche Dateien in `/home` bleiben, wie sie sind. Danach ist ein Neustart nötig.

**Tipp:** Einmal in Ruhe ausprobieren, solange alles funktioniert: Rechner neu starten, Startmenü öffnen (siehe Fall 2), den Eintrag „Manjaro Linux snapshots“ ansehen, nichts auswählen und mit dem normalen Eintrag weiterstarten. Dann weiß man im Notfall, wie es aussieht.

**Fall 1 – der Rechner startet noch bis zum Desktop:** Das Programm Timeshift öffnen, den Schnappschuss vor dem Problem auswählen („{timeshift-autosnap} {created before upgrade}“ mit Datum), auf „Wiederherstellen“ klicken und neu starten. Im Terminal:

```bash
sudo timeshift --list
```

Zeigt alle Schnappschüsse mit Namen, z.B. `2026-12-22_03-25-58`.

```bash
sudo timeshift --restore --snapshot '2026-12-22_03-25-58'
```

Setzt das System auf diesen Schnappschuss zurück (Namen aus der Liste einsetzen, Rückfrage bestätigen, danach neu starten).

**Fall 2 – der Rechner startet nicht mehr richtig:**

1. Rechner einschalten und sofort mehrmals **ESC** drücken (bei manchen Rechnern **Shift** gedrückt halten). Manjaro versteckt das Startmenü normalerweise, so wird es sichtbar.
2. „Manjaro Linux snapshots“ wählen und darin den Schnappschuss vor dem Problem. Der Rechner startet jetzt vorübergehend im alten Zustand. Dafür muss `grub-btrfs` installiert sein.
3. Dort wie in Fall 1 genau diesen Schnappschuss mit Timeshift wiederherstellen. Erst dann ist er dauerhaft.

Erscheint statt des Desktops nur ein schwarzer Bildschirm: **Strg+Alt+F2** drücken, mit Benutzername und Passwort anmelden und die Terminal-Befehle aus Fall 1 verwenden.

**Fall 3 – gar nichts geht mehr:** Von einem Manjaro-USB-Stick starten, Timeshift öffnen (falls es fehlt: `sudo pacman -S timeshift`), die Festplatte auswählen und den Schnappschuss wiederherstellen.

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

- Im UPDATE-BERICHT werden der persönliche Ordnerpfad (`/home/name` → `~`), der Benutzername, der Rechnername und Geräte-Kennungen (UUID, z.B. aus der GRUB-Einstellung) automatisch ersetzt. Allgemeine Namen wie `manjaro` oder `admin` und Namen, die auch ein installiertes Paket trägt, bleiben stehen, weil sonst Paketnamen und Befehle im Bericht unbrauchbar würden. Liegt der Bericht nach der Rückfrage in der Zwischenablage, kann ihn theoretisch jedes laufende Programm lesen, bis etwas anderes kopiert wird.
- Der Bericht enthält weiterhin Systemdaten (Manjaro-Version, Kernel, Desktop, Programmversionen) und Paketnamen. Diese werden an den KI-Anbieter gesendet. Bitte vor dem Absenden kurz durchlesen.
- Die Protokolle in `~/.cache/manjaro-update/` sind **nicht** anonymisiert.
- Der UPDATE-BERICHT kann zusätzlich die Namen, Größen und (öffentlichen) Beschreibungen nicht mehr gebrauchter Pakete enthalten (Fall 7.1).
- Der Teil zu Einstellungsdateien im UPDATE-BERICHT (Fall 7.7) enthält Ausschnitte aus Einstellungsdateien in `/etc`. Er wird ebenfalls anonymisiert, und Werte hinter Wörtern wie `password`, `secret`, `token` oder `PrivateKey` sowie private Schlüsselblöcke werden entfernt. Er kann trotzdem private Daten enthalten. Bitte vor dem Absenden vollständig lesen. Er erscheint auf dem Bildschirm, kommt nur nach Zustimmung in die Zwischenablage und wird bewusst **nicht** ins Protokoll geschrieben, weil er private Einstellungen enthalten kann. Dateien, die nur der Administrator lesen darf, erscheinen nur mit Namen.
- Meldet eine Festplatte einen drohenden Defekt (Fall 7.17), stehen ihre SMART-Details im Update-Bericht. Seriennummer und Gerätekennungen (WWN, EUI-64, NGUID) werden vorher entfernt.
- Das Skript selbst sendet keine Daten. Es ruft nur die Paketquellen, das AUR, Flathub, GitHub (api.github.com und raw.githubusercontent.com für die Selbstaktualisierung), kernel.org (Liste der Kernel-Versionen, Fall 7.5), bei Rust über `rustup` static.rust-lang.org (nur wenn ein AUR-Paket ein neueres Rust braucht, Fall 5.3), bei fehlenden PGP-Schlüsseln keyserver.ubuntu.com und keys.openpgp.org (Fall 5.1), ist `snap` installiert die Snap-Verwaltung von Canonical (snapcraft.io, Fall 6.4) sowie zur Internetprüfung manjaro.org, archlinux.org und flathub.org auf. Ist die automatische Zeit-Synchronisation eingeschaltet (Fall 2.4), fragt das System zusätzlich einen Zeitserver nach der Uhrzeit. Diese Dienste sehen dabei, wie bei jedem Abruf, die IP-Adresse des Rechners.
- Für die Prüfung der Fremdpakete (Fälle 3.8, 7.2 und 7.3) sendet das Skript die Namen der installierten Pakete, die nicht aus den Manjaro-Paketquellen stammen, an das AUR (`aur.archlinux.org`). `yay` macht das bei jedem AUR-Update ebenfalls.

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
- **Privaten Schlüssel nie hochladen.** In das Repository gehören nur `manjaro-update.sh`, `manjaro-update.sh.sig`, `README.md`, `LICENSE` und `.gitignore`.

---

## Lizenz

MIT-Lizenz, siehe [LICENSE](LICENSE).
