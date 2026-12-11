#!/usr/bin/env bash
: <<'ANLEITUNG'
=======================================================================
  MANJARO UPDATE-SKRIPT  -  Anleitung
=======================================================================

WAS MACHT DAS SKRIPT?
  Es aktualisiert nacheinander:
    1. die System-Pakete (pacman)
    2. die AUR-Pakete (nur wenn "yay" installiert ist)
    3. die Flatpak-Programme (nur wenn "flatpak" installiert ist)

  Häufige Probleme versucht es selbst zu beheben:
    - Paketdatenbank ist gesperrt (z.B. nach einem Absturz)
    - veraltete Signatur-Schlüssel (Keyrings)
    - langsame oder veraltete Spiegelserver (Mirrors)
    - beschädigte Paketdatenbanken
    - zu wenig Speicherplatz durch alten Paket-Cache
    - fehlende PGP-Schlüssel und kaputte Build-Ordner bei AUR-Paketen
    - beschädigte Flatpak-Installation

  AUR-Pakete, die eine neuere Version eines Manjaro-Pakets brauchen
  (Manjaro ist oft etwas später dran als das AUR), werden übersprungen
  und beim nächsten Lauf erneut versucht. Wird ein Paket an 4 Tagen
  in Folge übersprungen, meldet das Skript es als Fehler. Pro Tag
  zählt nur der letzte Lauf, Tage ohne Lauf werden nicht mitgezählt.

  Kann ein Fehler nicht behoben werden, bleibt das Fenster offen und
  es erscheint ein FEHLERBERICHT, den man kopieren und weitergeben kann.

  Das Skript aktualisiert sich bei jedem Start selbst von GitHub:
  https://github.com/jinxblackzoo/manjaro_update_script
  Neue Versionen werden nur installiert, wenn sie vom Herausgeber
  digital signiert sind. Ausführliche Beschreibung: siehe README.md
  auf der GitHub-Seite.


Es gibt zwei Installationswege (beide nur einmal nötig):
  A) Selbst am eigenen Rechner im Terminal
  B) Für Admins: Einrichtung per SSH auf dem Rechner eines Nutzers


INSTALLATION A: SELBST AM EIGENEN RECHNER
-----------------------------------------
Schritt 1:
  Ein Terminal öffnen (Startmenü -> nach "Terminal" suchen).

Schritt 2:
  Einen festen Ordner für das Skript anlegen. Dazu den folgenden
  Befehl in das Terminal einfügen (Strg+Umschalt+V) und Enter
  drücken. Es entsteht der Ordner "Backup_Update" in "Dokumente"
  (auf englischen Systemen in "Documents").

mkdir -p "$(xdg-user-dir DOCUMENTS)/Backup_Update"

Schritt 3:
  Das Skript von GitHub in diesen Ordner herunterladen. Dort bleibt
  es als Sicherung liegen, z.B. für eine spätere Neuinstallation.

curl -fsSL https://raw.githubusercontent.com/jinxblackzoo/manjaro_update_script/main/manjaro-update.sh -o "$(xdg-user-dir DOCUMENTS)/Backup_Update/manjaro-update.sh"

Schritt 4:
  Den folgenden Befehl einfügen und Enter drücken. Danach wird das
  eigene Passwort abgefragt. Beim Tippen ist das Passwort unsichtbar
  - das ist normal.

sudo install -m 755 "$(xdg-user-dir DOCUMENTS)/Backup_Update/manjaro-update.sh" /usr/local/bin/manjaro-update

Schritt 5 (optional, Eintrag "System-Update" im Startmenü):
  Den kompletten Block von "mkdir" bis einschließlich "EOF" kopieren,
  im Terminal einfügen und Enter drücken.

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


INSTALLATION B: FÜR ADMINS PER SSH
----------------------------------
  Der Admin richtet das Skript von seinem eigenen Rechner aus auf dem
  Rechner eines Nutzers ein. Der Nutzer findet danach im Startmenü
  den Eintrag "System-Update" und muss selbst nichts installieren.

Voraussetzungen auf dem Rechner des Nutzers (Zielrechner):
  - Der SSH-Dienst läuft. Falls nicht, einmalig direkt am Zielrechner
    im Terminal ausführen:

sudo systemctl enable --now sshd

  - Der Admin hat dort ein Konto mit sudo-Rechten.
  - Jeder Nutzer, der das Skript starten soll, braucht ebenfalls
    sudo-Rechte (Gruppe "wheel"), siehe Schritt B4.

Schritt B1:
  Am Rechner des Admins ein Terminal öffnen.

Schritt B2:
  Den Zielrechner festlegen. In der folgenden Zeile "admin" durch den
  Admin-Kontonamen auf dem Zielrechner und "rechnername" durch dessen
  Namen oder IP-Adresse ersetzen, dann einfügen und Enter drücken.
  Die Angabe gilt nur, solange dieses Terminal offen ist.

ZIEL=admin@rechnername

Schritt B3:
  Den folgenden Befehl einfügen und Enter drücken. Er erledigt auf
  dem Zielrechner alles auf einmal:
  - lädt das Skript von GitHub in den Home-Ordner des Admin-Kontos
    (nicht nach /tmp, damit es dort niemand austauschen kann),
  - installiert es für alle Nutzer und löscht die Kopie wieder,
  - legt den Startmenü-Eintrag "System-Update" für alle Nutzer an.
  Abgefragt werden eventuell das SSH-Passwort und das sudo-Passwort
  des Admin-Kontos auf dem Zielrechner.

ssh -t "$ZIEL" "curl -fsSL https://raw.githubusercontent.com/jinxblackzoo/manjaro_update_script/main/manjaro-update.sh -o manjaro-update.sh && sudo install -m 755 manjaro-update.sh /usr/local/bin/manjaro-update && rm -f manjaro-update.sh && printf '%s\n' '[Desktop Entry]' 'Type=Application' 'Name=System-Update' 'Comment=Manjaro, AUR und Flatpak aktualisieren' 'Exec=manjaro-update' 'Icon=system-software-update' 'Terminal=true' 'Categories=System;' | sudo tee /usr/share/applications/manjaro-update.desktop >/dev/null && echo 'Installation erfolgreich.'"

Schritt B4:
  Prüfen, welche Nutzer sudo-Rechte haben. Angezeigt wird eine Zeile
  wie "wheel:x:998:anna,peter". Alle Namen hinter dem letzten
  Doppelpunkt können das Skript nutzen.

ssh "$ZIEL" "getent group wheel"

  Fehlt ein Nutzer, kann er so hinzugefügt werden. ACHTUNG: Damit
  bekommt der Nutzer volle Administrator-Rechte auf dem Rechner.
  "benutzername" durch den Kontonamen des Nutzers ersetzen. Der
  Nutzer muss sich danach einmal ab- und wieder anmelden.

NUTZER=benutzername
ssh -t "$ZIEL" "sudo gpasswd -a $NUTZER wheel"


BENUTZUNG
---------
  Im Terminal eingeben:

manjaro-update

  oder im Startmenü auf "System-Update" klicken (falls Schritt 5
  bzw. Installation B gemacht wurde). Passwort eingeben und warten.
  Am Ende erscheint eine Zusammenfassung. Mit Enter schließt sich
  das Fenster.

  Hinweis: Die Ausgaben der Paketprogramme erscheinen auf Englisch.
  Das ist Absicht, damit das Skript Fehlermeldungen erkennen kann.


WENN EIN FEHLER AUFTRITT
------------------------
  - Der Fehlerbericht ist fertig als Frage an eine KI formuliert
    (z.B. ChatGPT, Claude, Le Chat). Man muss nichts dazu erklären.
  - Den Text zwischen "FEHLERBERICHT ANFANG" und "FEHLERBERICHT ENDE"
    mit der Maus markieren, mit Strg+Umschalt+C kopieren und im
    KI-Chat mit Strg+V einfügen und abschicken.
  - Die vollständigen Protokolle liegen im Ordner
    ~/.cache/manjaro-update/ (die letzten 10 Läufe und zusätzlich der
    letzte Lauf jedes der letzten 10 Tage).
  - DATENSCHUTZ: Im Bericht werden der persönliche Ordnerpfad und der
    Rechnername automatisch ersetzt. Er enthält aber weiterhin
    Systemdaten und Paketnamen, die an den KI-Anbieter gesendet
    werden. Bitte vor dem Absenden kurz durchlesen. Das vollständige
    Protokoll ist NICHT anonymisiert.


SKRIPT AKTUALISIEREN
--------------------
  Nicht nötig: Das Skript prüft bei jedem Start, ob es auf GitHub
  eine neuere, gültig signierte Version gibt, installiert sie
  automatisch und startet sich damit neu. In der Zusammenfassung
  steht dann z.B. "Update-Skript aktualisiert: 1.0.0 -> 1.1.0".


DEINSTALLIEREN
--------------
  Installation A:

sudo rm /usr/local/bin/manjaro-update
rm -f ~/.local/share/applications/manjaro-update.desktop

  Installation B (Schritt B2 vorher ausführen):

ssh -t "$ZIEL" "sudo rm -f /usr/local/bin/manjaro-update /usr/share/applications/manjaro-update.desktop"

=======================================================================
ANLEITUNG

set -o pipefail

SCRIPT_VERSION="1.0.0"
UPDATE_REPO="jinxblackzoo/manjaro_update_script"
UPDATE_BRANCH="main"
UPDATE_FILE="manjaro-update.sh"
INSTALL_PATH=/usr/local/bin/manjaro-update
SIGN_NAMESPACE="manjaro-update"
SIGNER_KEY="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKqjNu6MEVUP7bhz8UwpY0wrbKa4G/qJo5M1mKYrq3UP"

LOG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/manjaro-update"
LOG_FILE=""
MAX_TRIES=3
KEEP_LOGS=10
DEFER_LIMIT=4
MIN_FREE_KB=$((2 * 1024 * 1024))
LOCK=/var/lib/pacman/db.lck
PKG_MANAGERS='pacman|yay|paru|pamac|pamac-manager|octopi'
PAC=(sudo env LC_ALL=C stdbuf -oL pacman)

FAILED=0
SUDO_PID=""
LAST_OUT=""
ERR_REPORT=""
AUR_CLEAN="None"
AUR_IGNORE=""
DEFERRED=0
declare -A AUR_DEFER=()
declare -A AUR_DEFER_OUT=()
declare -a SUMMARY=()
declare -A FIX_DONE=()

if [[ -t 1 ]]; then
    C_BLUE=$'\e[1;34m' C_GREEN=$'\e[1;32m' C_YELLOW=$'\e[1;33m' C_RED=$'\e[1;31m' C_OFF=$'\e[0m'
    C_DIM=$'\e[2m' C_BG_OK=$'\e[1;97;45m' C_BG_FAIL=$'\e[1;97;41m'
else
    C_BLUE="" C_GREEN="" C_YELLOW="" C_RED="" C_OFF=""
    C_DIM="" C_BG_OK="" C_BG_FAIL=""
fi

_out() {
    local color=$1 tag=$2
    shift 2
    printf '%s%s%s %s\n' "$color" "$tag" "$C_OFF" "$*"
    [[ -n $LOG_FILE ]] && printf '%s %s\n' "$tag" "$*" >>"$LOG_FILE"
    return 0
}
info() { _out "$C_BLUE" "==>" "$*"; }
ok()   { _out "$C_GREEN" "[OK]" "$*"; }
warn() { _out "$C_YELLOW" "[!]" "$*"; }
err()  { _out "$C_RED" "[FEHLER]" "$*"; }

die() {
    err "$*"
    printf '%s\n' "$*" >>"$ERR_REPORT"
    FAILED=1
    exit 1
}

system_info() {
    local os
    os=$(. /etc/os-release 2>/dev/null && echo "${PRETTY_NAME:-unbekannt}")
    echo "System:   ${os:-unbekannt}"
    command -v pacman-mirrors >/dev/null && echo "Branch:   $(pacman-mirrors -G 2>/dev/null)"
    echo "Kernel:   $(uname -r)"
    echo "Desktop:  ${XDG_CURRENT_DESKTOP:-unbekannt}"
    echo "pacman:   $(pacman -V 2>/dev/null | grep -oE 'Pacman v[0-9.]+' | head -n 1)"
    command -v yay >/dev/null && echo "yay:      $(yay --version 2>/dev/null | head -n 1)"
    command -v flatpak >/dev/null && echo "flatpak:  $(flatpak --version 2>/dev/null)"
    echo "Datum:    $(date '+%Y-%m-%d %H:%M')"
}

anonymize() {
    local host
    host=$(cat /etc/hostname 2>/dev/null)
    if [[ -n $host ]]; then
        sed -e 's/\x1b\[[0-9;]*[A-Za-z]//g' -e "s|$HOME|~|g" -e "s|\b$host\b|<rechnername>|g"
    else
        sed -e 's/\x1b\[[0-9;]*[A-Za-z]//g' -e "s|$HOME|~|g"
    fi
}

ai_report() {
    local line
    cat <<'EOF'
Hallo! Ich bin kein Linux-Experte und brauche Hilfe bei einem Fehler beim Aktualisieren meines Manjaro-Linux-Rechners.

Das Update lief über ein Skript, das nacheinander die System-Pakete (pacman), die AUR-Pakete (yay) und die Flatpak-Programme aktualisiert. Typische Probleme (gesperrte Paketdatenbank, Signatur-Schlüssel, Spiegelserver, Speicherplatz) versucht es selbst zu beheben. Die Fehler unten konnte es nicht selbst lösen. Die Ausgaben der Paketprogramme sind absichtlich auf Englisch.

Bitte hilf mir so:
1. Erkläre in einfachen Worten, was die Ursache ist und ob mein System dadurch gefährdet ist.
2. Sag mir klar, ob ich etwas tun muss oder ob ich einfach abwarten kann (z.B. bis Manjaro ein Paket aktualisiert).
3. Falls ich etwas tun muss: Gib mir die Befehle einzeln zum Kopieren ins Terminal, ohne Kommentarzeichen (#), und erkläre kurz, was jeder Befehl macht.
4. Warne mich deutlich vor Schritten, die riskant sind oder Daten löschen können.
5. Beachte: Manjaro bekommt Pakete später als Arch Linux und das AUR. Empfiehl keine Teil-Updates (z.B. "pacman -Sy paketname"), außer es ist wirklich nötig.

=== Systeminformationen ===
EOF
    system_info
    if ((${#SUMMARY[@]})); then
        echo
        echo "=== Ergebnis der Update-Schritte ==="
        for line in "${SUMMARY[@]}"; do
            echo "$line"
        done
    fi
    echo
    echo "=== Fehlerdetails ==="
    [[ -s $ERR_REPORT ]] && cat "$ERR_REPORT"
}

banner() {
    local color=$1 text=$2 width=64 left right
    left=$(((width - ${#text}) / 2))
    right=$((width - ${#text} - left))
    printf '%s%*s%s\n' "$color" "$width" "" "$C_OFF"
    printf '%s%*s%s%*s%s\n' "$color" "$left" "" "$text" "$right" "" "$C_OFF"
    printf '%s%*s%s\n' "$color" "$width" "" "$C_OFF"
    [[ -n $LOG_FILE ]] && printf '===== %s =====\n' "$text" >>"$LOG_FILE"
    return 0
}

stop_keepalive() {
    [[ -n $SUDO_PID ]] || return 0
    local kids
    kids=$(pgrep -P "$SUDO_PID")
    kill "$SUDO_PID" 2>/dev/null
    [[ -n $kids ]] && kill $kids 2>/dev/null
    SUDO_PID=""
    return 0
}

finish() {
    local rc=$? line color="" hints=0
    stop_keepalive
    echo
    if ((${#SUMMARY[@]})); then
        info "Zusammenfassung:"
        for line in "${SUMMARY[@]}"; do
            case $line in
                "[OK]"*) color=$C_GREEN ;;
                "[FEHLER]"*) color=$C_RED ;;
                "[!]"*) color=$C_YELLOW hints=1 ;;
                "[--]"*) color=$C_DIM ;;
            esac
            printf '    %s%s%s\n' "$color" "$line" "$C_OFF"
            [[ -n $LOG_FILE ]] && printf '    %s\n' "$line" >>"$LOG_FILE"
        done
        echo
    fi
    if ((FAILED || rc != 0)); then
        printf '%s\n' "${C_RED}===== FEHLERBERICHT ANFANG - alles bis zur ENDE-Zeile markieren, kopieren und in einen KI-Chat einfügen =====${C_OFF}"
        ai_report | anonymize | tee -a "${LOG_FILE:-/dev/null}"
        printf '%s\n' "${C_RED}===== FEHLERBERICHT ENDE =====${C_OFF}"
        echo
        warn "Kopieren: Text mit der Maus markieren, dann Strg+Umschalt+C."
        warn "Datenschutz: Persönlicher Ordnerpfad und Rechnername wurden im Bericht ersetzt. Bitte trotzdem kurz durchlesen."
        [[ -n $LOG_FILE ]] && warn "Vollständiges Protokoll: $LOG_FILE"
        echo
        banner "$C_BG_FAIL" "UPDATE MIT FEHLERN BEENDET - siehe FEHLERBERICHT oben"
    else
        echo "    Protokoll: $LOG_FILE"
        echo
        banner "$C_BG_OK" "UPDATE ERFOLGREICH ABGESCHLOSSEN"
        ((hints)) && printf '%s%s%s\n' "$C_YELLOW" "  Bitte die gelben Hinweise mit [!] in der Zusammenfassung beachten." "$C_OFF"
    fi
    rm -f "$LAST_OUT" "$ERR_REPORT"
    if [[ -t 0 ]]; then
        echo
        read -r -p "Drücke [Enter], um das Fenster zu schließen ..." _
    fi
}

run_logged() {
    LC_ALL=C "$@" 2>&1 | tee "$LAST_OUT"
    local rc=${PIPESTATUS[0]}
    cat "$LAST_OUT" >>"$LOG_FILE"
    return "$rc"
}

run_fix() {
    LC_ALL=C "$@" 2>&1 | tee -a "$LOG_FILE"
    return "${PIPESTATUS[0]}"
}

has() { grep -qiE "$1" "$LAST_OUT" 2>/dev/null; }

once() {
    [[ -n ${FIX_DONE[$1]:-} ]] && return 1
    FIX_DONE[$1]=1
}

check_internet() {
    local url
    for url in https://manjaro.org https://archlinux.org https://flathub.org; do
        curl -fsS -o /dev/null --max-time 10 "$url" 2>/dev/null && return 0
    done
    return 1
}

fix_lock() {
    [[ -e $LOCK ]] || return 0
    if pgrep -x "$PKG_MANAGERS" >/dev/null; then
        err "Ein anderes Paketprogramm läuft noch (z.B. Pamac / 'Software hinzufügen/entfernen')."
        err "Bitte dieses Programm schließen und das Skript erneut starten."
        {
            echo "Paketdatenbank gesperrt, folgendes Paketprogramm läuft noch:"
            pgrep -ax "$PKG_MANAGERS"
        } >"$LAST_OUT"
        return 1
    fi
    warn "Entferne verwaiste Sperrdatei $LOCK (kein Paketprogramm aktiv) ..."
    run_fix sudo rm -f "$LOCK"
}

wait_for_lock() {
    [[ -e $LOCK ]] || return 0
    warn "Die Paketdatenbank ist gesperrt - warte bis zu 60 Sekunden ..."
    local i
    for ((i = 0; i < 12; i++)); do
        sleep 5
        [[ -e $LOCK ]] || { ok "Sperre wurde aufgehoben."; return 0; }
    done
    fix_lock
}

fix_space() {
    info "Wenig Speicherplatz - entferne alte Pakete aus dem Paket-Cache ..."
    if command -v paccache >/dev/null; then
        run_fix sudo paccache -rk1 && run_fix sudo paccache -ruk0
    else
        run_fix "${PAC[@]}" -Sc --noconfirm
    fi
}

fix_keyring() {
    info "Aktualisiere die Signatur-Schlüssel (Keyrings) ..."
    if run_fix "${PAC[@]}" -Sy --noconfirm --needed archlinux-keyring manjaro-keyring; then
        run_fix sudo pacman-key --populate archlinux manjaro
        return
    fi
    warn "Initialisiere den Schlüsselbund neu ..."
    run_fix sudo pacman-key --init &&
        run_fix sudo pacman-key --populate archlinux manjaro &&
        run_fix "${PAC[@]}" -Sy --noconfirm archlinux-keyring manjaro-keyring
}

fix_mirrors() {
    if ! check_internet; then
        err "Keine Internetverbindung - bitte Netzwerk prüfen."
        return 1
    fi
    if command -v pacman-mirrors >/dev/null; then
        info "Suche aktuelle und schnelle Spiegelserver (kann etwas dauern) ..."
        run_fix sudo pacman-mirrors --fasttrack 5 || return 1
    fi
    run_fix "${PAC[@]}" -Syy
}

fix_db() {
    info "Lade die Paketdatenbanken komplett neu ..."
    run_fix "${PAC[@]}" -Syy
}

fix_repo() {
    if has 'unable to lock database|could not lock database' && once lock; then
        wait_for_lock
        return
    fi
    if has 'not enough free disk space|no space left on device' && once space; then
        fix_space
        return
    fi
    if has 'signature from .* is (unknown trust|invalid|marginal trust)|is unknown trust|invalid or corrupted package \(pgp signature\)|key .* could not be (looked up|imported)|required key missing from keyring|keyring is not writable' && once keyring; then
        fix_keyring
        return
    fi
    if has 'unrecognized archive format|could not open database|database .* is not valid' && once db; then
        fix_db
        return
    fi
    if has 'failed retrieving file|failed to synchronize|download library error|could not resolve host|failed to retrieve some files|operation too slow|returned error: 404' && once mirrors; then
        fix_mirrors
        return
    fi
    return 1
}

defer_pkg() {
    [[ ",$AUR_IGNORE," == *",$1,"* ]] && return 1
    AUR_IGNORE+="${AUR_IGNORE:+,}$1"
    AUR_DEFER[$1]=$2
    AUR_DEFER_OUT[$1]=$(grep -v '^[[:space:]]*$' "$LAST_OUT" | tail -n 60)
    warn "Zurückgestellt: $1 ($2, als Manjaro gerade anbietet)"
    return 0
}

log_day() {
    local name=${1##*/}
    echo "${name:7:10}"
}

list_logs() {
    local log
    for log in "$LOG_DIR"/update-*.log; do
        [[ -f $log ]] && echo "$log"
    done | sort -r
}

defer_streak() {
    local n=1 log day today counted=""
    today=$(log_day "$LOG_FILE")
    while IFS= read -r log; do
        day=$(log_day "$log")
        [[ $day == "$today" || $day == "$counted" ]] && continue
        grep -qF "==> AUR-Pakete (yay)" "$log" || continue
        counted=$day
        grep -qF "Zurückgestellt: $1 (" "$log" || break
        ((n++))
    done < <(list_logs)
    echo "$n"
}

rotate_logs() {
    local log day last="" i=0 days=0 newest
    while IFS= read -r log; do
        day=$(log_day "$log")
        ((i++))
        newest=0
        if [[ $day != "$last" ]]; then
            last=$day
            ((days++))
            newest=1
        fi
        ((i < KEEP_LOGS || (newest && days <= KEEP_LOGS))) || rm -f -- "$log"
    done < <(list_logs)
}

failed_while() {
    local failed
    failed=$(grep -oE '^[^ ]+ - exit status [0-9]+' "$LAST_OUT" | awk '{print $1}' | sort -u)
    awk -v pat="$1" '/==> Making package: /{pkg=$4} tolower($0) ~ pat {if (pkg != "") print pkg}' "$LAST_OUT" | sort -u |
        if [[ -n $failed ]]; then grep -Fxf <(printf '%s\n' "$failed"); else cat; fi
}

defer_matching() {
    local k found=1
    for k in $(failed_while "$1"); do
        defer_pkg "$k" "$2" && found=0
    done
    return "$found"
}

fix_aur() {
    local keys k rc=0 new=0
    for k in $(grep -oiE '\(required by: [^)]+\)' "$LAST_OUT" | sed -E 's/.*required by: ([^)]+)\)/\1/I' | tr ', ' '\n\n' | sed '/^$/d' | sort -u); do
        defer_pkg "$k" "braucht eine neuere Abhängigkeit" && new=1
    done
    defer_matching 'requires rustc|rustc .* is not supported' "braucht ein neueres Rust" && new=1
    defer_matching 'requires go >= ?[0-9]|go[.]mod requires go' "braucht ein neueres Go" && new=1
    defer_matching 'cmake [0-9.]+ or higher is required' "braucht ein neueres CMake" && new=1
    defer_matching 'meson version is .* but project requires' "braucht ein neueres Meson" && new=1
    defer_matching 'requires a different python|python [0-9.]+ or (newer|higher|later) is required|requires python ?>= ?[0-9]' "braucht ein neueres Python" && new=1
    defer_matching 'engine "node" is incompatible|requires node(js)? ?>= ?[0-9]|node(js)? [0-9.]+ or (newer|higher|later) is required' "braucht ein neueres Node.js" && new=1
    defer_matching 'gcc (version )?[0-9.]+ or (newer|higher|later) is required|requires gcc ?>= ?[0-9]' "braucht einen neueren GCC-Compiler" && new=1
    defer_matching 'or (newer|higher|later) is required|is too old|minimum required version' "braucht ein neueres Programm oder eine neuere Bibliothek" && new=1
    if ((new)); then
        warn "Diese Pakete werden diesmal übersprungen, die übrigen AUR-Pakete werden aktualisiert."
        DEFERRED=1
        return 0
    fi
    keys=$(grep -oiE 'unknown public key [0-9a-f]+' "$LAST_OUT" | awk '{print $4}' | sort -u)
    if [[ -n $keys ]] && once aurkeys; then
        for k in $keys; do
            info "Importiere fehlenden PGP-Schlüssel $k für ein AUR-Paket ..."
            run_fix gpg --keyserver hkps://keyserver.ubuntu.com --recv-keys "$k" ||
                run_fix gpg --keyserver hkps://keys.openpgp.org --recv-keys "$k" || rc=1
        done
        return "$rc"
    fi
    if has 'failure occurred in (prepare|build|package|check)\(\)|error making|failed to build' && once aurclean; then
        warn "Baue die AUR-Pakete mit frischen Build-Ordnern neu ..."
        AUR_CLEAN="All"
        return 0
    fi
    fix_repo
}

fix_flatpak() {
    if has 'could not resolve|timeout|while fetching|network' && ! check_internet; then
        err "Keine Internetverbindung - bitte Netzwerk prüfen."
        return 1
    fi
    once flatpak || return 1
    info "Repariere die Flatpak-Installation ..."
    run_fix flatpak repair --user
    run_fix sudo flatpak repair
}

explain_error() {
    has 'exists in filesystem' &&
        echo "Hinweis: Dateikonflikt - eine Datei gehört bereits zu einem anderen Paket oder wurde von Hand angelegt. Wird bewusst NICHT automatisch überschrieben, weil das Systemdateien beschädigen kann."
    has 'are in conflict|conflicting dependencies|conflicting files' &&
        echo "Hinweis: Paketkonflikt - bitte 'sudo pacman -Syu' von Hand ausführen und die Rückfragen beantworten."
    has 'could not satisfy dependencies|unable to satisfy dependency|breaks dependency' &&
        echo "Hinweis: Abhängigkeitsproblem - oft verursacht durch ein veraltetes AUR-Paket. Eigene AUR-Pakete anzeigen mit: pacman -Qm"
    has 'failure occurred in|error making|failed to build' &&
        echo "Hinweis: Ein AUR-Paket ließ sich nicht bauen. Die Kommentare zum Paket auf https://aur.archlinux.org helfen oft weiter."
    has 'requires rustc|rustc .* is not supported' &&
        echo "Hinweis: Das Paket braucht einen neueren Rust-Compiler (rustc), als Manjaro gerade anbietet. Das erledigt sich meist von selbst, sobald Manjaro das Paket 'rust' aktualisiert."
    has 'lock database|paketdatenbank gesperrt' &&
        echo "Hinweis: Die Paketdatenbank ist gesperrt. Alle Paketprogramme schließen und das Skript erneut starten."
    has 'failed retrieving file|could not resolve host|failed to synchronize|no internet' &&
        echo "Hinweis: Netzwerk- oder Spiegelserverproblem - Internetverbindung prüfen und später erneut versuchen."
    has 'signature from .* is (unknown trust|invalid|marginal trust)|is unknown trust|invalid or corrupted package \(pgp signature\)|unknown public key|required key missing from keyring|keyring is not writable' &&
        echo "Hinweis: Problem mit Signatur-Schlüsseln."
    has 'no space left|not enough free disk space' &&
        echo "Hinweis: Zu wenig Speicherplatz auf der Festplatte."
    return 0
}

run_step() {
    local name=$1 cmd=$2 fix=$3 try rc=1
    echo
    info "$name"
    for ((try = 1; try <= MAX_TRIES; try++)); do
        ((try > 1)) && info "$name - Versuch $try von $MAX_TRIES"
        "$cmd"
        rc=$?
        if ((rc == 0)); then
            ok "$name abgeschlossen."
            SUMMARY+=("[OK]      $name")
            return 0
        fi
        warn "$name ist fehlgeschlagen (Exit-Code $rc). Suche nach einer automatischen Lösung ..."
        "$fix" || break
        if ((DEFERRED)); then
            DEFERRED=0
            ((try--))
        fi
    done
    err "$name konnte nicht automatisch repariert werden."
    SUMMARY+=("[FEHLER]  $name")
    FAILED=1
    {
        echo
        echo "--- Schritt: $name (Exit-Code $rc) ---"
        explain_error
        echo "Letzte Ausgabe:"
        grep -v '^[[:space:]]*$' "$LAST_OUT" | tail -n 60
    } >>"$ERR_REPORT"
    return 1
}

cmd_repo() {
    wait_for_lock || return 1
    run_logged "${PAC[@]}" -Syu --noconfirm
}

cmd_aur() {
    wait_for_lock || return 1
    local ignore=()
    [[ -n $AUR_IGNORE ]] && ignore=(--ignore "$AUR_IGNORE")
    run_logged yay -Sua --noconfirm --answerclean "$AUR_CLEAN" --answerdiff None --answeredit None --removemake "${ignore[@]}"
}

cmd_flatpak() {
    run_logged flatpak update -y --noninteractive
}

is_newer() {
    [[ $1 != "$2" && $(printf '%s\n' "$1" "$2" | sort -V | tail -n 1) == "$1" ]]
}

verify_signature() {
    local file=$1 sig=$2 signers rc
    signers=$(mktemp)
    printf '%s namespaces="%s" %s\n' "$SIGN_NAMESPACE" "$SIGN_NAMESPACE" "$SIGNER_KEY" >"$signers"
    ssh-keygen -Y verify -f "$signers" -I "$SIGN_NAMESPACE" -n "$SIGN_NAMESPACE" -s "$sig" <"$file" >/dev/null 2>&1
    rc=$?
    rm -f "$signers"
    return "$rc"
}

update_base_url() {
    local sha
    sha=$(curl -fsSL --proto '=https' --max-time 15 -H 'Accept: application/vnd.github.sha' \
        "https://api.github.com/repos/$UPDATE_REPO/commits/$UPDATE_BRANCH" 2>/dev/null)
    [[ $sha =~ ^[0-9a-f]{40}$ ]] || sha=$UPDATE_BRANCH
    echo "https://raw.githubusercontent.com/$UPDATE_REPO/$sha"
}

self_update() {
    local dir new remote base
    if [[ $(realpath "$0" 2>/dev/null) != "$INSTALL_PATH" ]]; then
        info "Selbst-Update übersprungen (Skript läuft nicht aus $INSTALL_PATH)."
        return 0
    fi
    info "Prüfe auf GitHub, ob es eine neue Version des Update-Skripts gibt ..."
    dir=$(mktemp -d)
    new="$dir/$UPDATE_FILE"
    base=$(update_base_url)
    if ! curl -fsSL --proto '=https' --max-time 30 -o "$new" "$base/$UPDATE_FILE" 2>/dev/null; then
        warn "Keine Version auf GitHub abrufbar - es wird die installierte Version $SCRIPT_VERSION verwendet."
        SUMMARY+=("[!]       Skript-Update: GitHub nicht erreichbar oder Datei fehlt, Version $SCRIPT_VERSION verwendet")
        rm -rf "$dir"
        return 0
    fi
    remote=$(sed -n 's/^SCRIPT_VERSION="\([^"]*\)".*/\1/p' "$new" | head -n 1)
    if [[ -z $remote ]] || ! is_newer "$remote" "$SCRIPT_VERSION"; then
        ok "Das Update-Skript ist aktuell (Version $SCRIPT_VERSION)."
        rm -rf "$dir"
        return 0
    fi
    info "Neue Version $remote gefunden (installiert: $SCRIPT_VERSION). Prüfe die Signatur ..."
    if ! curl -fsSL --proto '=https' --max-time 30 -o "$new.sig" "$base/$UPDATE_FILE.sig" 2>/dev/null || ! verify_signature "$new" "$new.sig"; then
        err "Die Version $remote auf GitHub hat KEINE gültige Signatur und wird aus Sicherheitsgründen NICHT installiert."
        SUMMARY+=("[FEHLER]  Skript-Update: Version $remote auf GitHub ohne gültige Signatur - nicht installiert")
        FAILED=1
        {
            echo
            echo "--- Skript-Update ---"
            echo "Hinweis: Auf GitHub liegt die Version $remote des Update-Skripts, aber ihre digitale Signatur fehlt oder ist ungültig. Sie wurde aus Sicherheitsgründen NICHT installiert, das Update lief mit der bisherigen Version $SCRIPT_VERSION. Bitte den Herausgeber des Skripts informieren."
        } >>"$ERR_REPORT"
        rm -rf "$dir"
        return 0
    fi
    if ! bash -n "$new" || ! sudo install -m 755 "$new" "$INSTALL_PATH"; then
        warn "Die neue Version $remote konnte nicht installiert werden - es wird Version $SCRIPT_VERSION verwendet."
        SUMMARY+=("[!]       Skript-Update auf $remote fehlgeschlagen, Version $SCRIPT_VERSION verwendet")
        rm -rf "$dir"
        return 0
    fi
    rm -rf "$dir"
    ok "Update-Skript auf Version $remote aktualisiert - starte mit der neuen Version neu ..."
    stop_keepalive
    trap - EXIT INT TERM
    rm -f "$LAST_OUT" "$ERR_REPORT" "$LOG_FILE"
    MANJARO_UPDATE_FROM="$SCRIPT_VERSION" exec "$INSTALL_PATH" "$@"
}

main() {
    mkdir -p "$LOG_DIR" 2>/dev/null || LOG_DIR=$(mktemp -d)
    rotate_logs
    LOG_FILE="$LOG_DIR/update-$(date +%Y-%m-%d_%H-%M-%S).log"
    LAST_OUT=$(mktemp "$LOG_DIR/.out.XXXXXX")
    ERR_REPORT=$(mktemp "$LOG_DIR/.report.XXXXXX")

    trap finish EXIT
    trap 'echo; err "Vom Benutzer abgebrochen (Strg+C)."; FAILED=1; exit 130' INT TERM

    info "Manjaro Update-Skript $SCRIPT_VERSION gestartet: $(date '+%d.%m.%Y %H:%M')"
    if [[ -n ${MANJARO_UPDATE_FROM:-} ]]; then
        SUMMARY+=("[OK]      Update-Skript aktualisiert: $MANJARO_UPDATE_FROM -> $SCRIPT_VERSION")
        unset MANJARO_UPDATE_FROM
    fi

    ((EUID == 0)) && die "Bitte das Skript NICHT mit sudo oder als root starten, sondern einfach: manjaro-update"
    command -v pacman >/dev/null || die "pacman wurde nicht gefunden - ist das wirklich ein Manjaro-System?"

    info "Prüfe die Internetverbindung ..."
    check_internet || die "Keine Internetverbindung (no internet) - bitte Netzwerk prüfen und erneut starten."

    info "Für die Updates werden Administrator-Rechte benötigt."
    sudo -v || die "sudo-Anmeldung fehlgeschlagen (falsches Passwort?)."
    (while kill -0 "$$" 2>/dev/null; do
        sudo -n -v 2>/dev/null
        sleep 50
    done) &
    SUDO_PID=$!

    self_update "$@"

    local free_kb
    free_kb=$(df --output=avail -k / 2>/dev/null | tail -n 1 | tr -d ' ')
    if [[ $free_kb =~ ^[0-9]+$ ]] && ((free_kb < MIN_FREE_KB)); then
        warn "Nur noch $((free_kb / 1024)) MB frei auf der Systempartition."
        fix_space
    fi

    local repo_ok=1
    run_step "System-Pakete (pacman)" cmd_repo fix_repo || repo_ok=0

    if ! command -v yay >/dev/null; then
        SUMMARY+=("[--]      AUR-Pakete (yay ist nicht installiert)")
    elif ((repo_ok)); then
        if ! run_step "AUR-Pakete (yay)" cmd_aur fix_aur; then
            local aur_failed
            aur_failed=$(grep -oE '^[^ ]+ - exit status [0-9]+' "$LAST_OUT" | awk '{print $1}' | sort -u | paste -sd ' ')
            [[ -n $aur_failed ]] && SUMMARY+=("          Nicht gebaut: $aur_failed - alle anderen AUR-Pakete wurden aktualisiert")
        fi
        local pkg streak
        for pkg in ${AUR_IGNORE//,/ }; do
            streak=$(defer_streak "$pkg")
            if ((streak < DEFER_LIMIT)); then
                SUMMARY+=("[!]       Zurückgestellt bis Manjaro nachzieht: $pkg (${AUR_DEFER[$pkg]}) - $streak. Tag in Folge")
                continue
            fi
            SUMMARY+=("[FEHLER]  $pkg: seit $streak Tagen in Folge zurückgestellt (${AUR_DEFER[$pkg]})")
            FAILED=1
            {
                echo
                echo "--- AUR-Paket $pkg: an $streak Update-Tagen in Folge zurückgestellt ---"
                echo "Hinweis: Das Skript überspringt dieses Paket seit $streak Tagen mit Update-Lauf, weil es ${AUR_DEFER[$pkg]#braucht } braucht, als Manjaro anbietet. Bitte prüfen, ob Manjaro wirklich nur hinterherhinkt oder ob ein anderes Problem vorliegt."
                echo "Letzte Ausgabe:"
                printf '%s\n' "${AUR_DEFER_OUT[$pkg]}"
            } >>"$ERR_REPORT"
        done
    else
        SUMMARY+=("[--]      AUR-Pakete (übersprungen, weil das System-Update fehlschlug)")
    fi

    if command -v flatpak >/dev/null; then
        run_step "Flatpak-Programme" cmd_flatpak fix_flatpak
        local eol
        eol=$(awk 'tolower($0) ~ /end-of-life/ {
                for (i = 1; i <= NF; i++) { f = $i; gsub(/[,:]$/, "", f)
                    if (f ~ /^[A-Za-z0-9_-]+(\.[A-Za-z0-9_-]+)+$/ && f ~ /[A-Za-z]/ && f !~ /\.Locale$/) { print f; break } } }' "$LAST_OUT" |
            sort -u | paste -sd ',' | sed 's/,/, /g')
        if [[ -n $eol ]]; then
            SUMMARY+=("[!]       Flatpak: keine Sicherheitsupdates mehr für: $eol")
            SUMMARY+=("          Betroffene Apps anzeigen: flatpak list --app --columns=application,runtime")
        fi
    else
        SUMMARY+=("[--]      Flatpak (ist nicht installiert)")
    fi

    exit "$FAILED"
}

main "$@"
