#!/usr/bin/env bash
: <<'ANLEITUNG'
=======================================================================
  MANJARO UPDATE-SKRIPT  -  Anleitung
=======================================================================

WAS MACHT DAS SKRIPT?
  Es arbeitet in 8 Kapiteln (im Skript jeweils mit "# =====" markiert):
    1. Start:            Internet und Administrator-Rechte prüfen,
                         Skript selbst aktualisieren
    2. Vorab-Prüfungen:  z.B. genug Speicherplatz
    3. System-Update:    pacman, mit automatischer Reparatur
                         (z.B. gesperrte Datenbank, Keyrings, Spiegel-
                         server, aus Manjaro entfernte oder ins AUR
                         verschobene Pakete, die das Update blockieren)
    4. Werkzeuge:        fehlendes arch-audit, pacman-contrib,
                         smartmontools und yay nachinstallieren, je nach
                         Rechner auch Timeshift (Schnappschüsse) und
                         xclip oder wl-clipboard (Zwischenablage)
    5. AUR-Update:       yay, mit automatischer Reparatur
    6. Flatpak und Snap: Programme aktualisieren, Flatpak reparieren
    7. Nachkontrolle:    Hinweise zu nicht mehr benötigten oder nicht
                         mehr gepflegten Paketen und Sicherheitslücken
    8. Abschluss:        Zusammenfassung und, wenn nötig, ein
                         Update-Bericht für einen KI-Chat

  Alle Fälle mit Lösung stehen nach Kapiteln sortiert in der README.md.

  Kann ein Fehler nicht behoben werden, bleibt das Fenster offen und
  es erscheint ein UPDATE-BERICHT, den man kopieren und weitergeben kann.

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
  - Der Update-Bericht ist fertig als Frage an eine KI formuliert
    (z.B. ChatGPT, Claude, Le Chat). Man muss nichts dazu erklären.
  - Am Ende fragt das Skript, ob der Bericht in die Zwischenablage
    kopiert werden soll. Enter drücken, dann im KI-Chat mit Strg+V
    einfügen und abschicken.
  - Erscheint die Frage nicht: Den Text zwischen "UPDATE-BERICHT
    ANFANG" und "UPDATE-BERICHT ENDE" mit der Maus markieren und mit
    Strg+Umschalt+C kopieren.
  - Auch ohne Fehler kann der Bericht einmal erscheinen, wenn es
    etwas Neues zu erledigen gibt, z.B. bei Einstellungsdateien.
  - Die vollständigen Protokolle liegen im Ordner
    ~/.cache/manjaro-update/ (die letzten 10 Läufe und zusätzlich der
    letzte Lauf jedes der letzten 10 Tage).
  - DATENSCHUTZ: Im Bericht werden der persönliche Ordnerpfad, der
    Benutzername, der Rechnername und Geräte-Kennungen (UUID)
    automatisch ersetzt. Er enthält aber weiterhin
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

# ===== Einstellungen =====

set -o pipefail

SCRIPT_VERSION="1.1.0"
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
STALE_DAYS=90
MIN_FREE_KB=$((2 * 1024 * 1024))
DISK_HINT_PCT=10
DISK_HINT_KB=$((20 * 1024 * 1024))
DISK_URGENT_PCT=5
DISK_URGENT_KB=$((5 * 1024 * 1024))
MIN_BATTERY=30
BATTERY_WAIT=300
POWER_SUPPLY_DIR=${POWER_SUPPLY_DIR:-/sys/class/power_supply}
PACMAN_LOG=${PACMAN_LOG:-/var/log/pacman.log}
PACMAN_CONF=${PACMAN_CONF:-/etc/pacman.conf}
MODULES_DIR=${MODULES_DIR:-/usr/lib/modules}
LOCK=/var/lib/pacman/db.lck
PKG_MANAGERS='pacman|yay|paru|pamac|pamac-manager|octopi'
PAC=(sudo env LC_ALL=C stdbuf -oL pacman)

FAILED=0
REPO_OK=1
SUDO_PID=""
LAST_OUT=""
ERR_REPORT=""
PACNEW_REPORT=""
ORPHAN_REPORT=""
ORPHAN_MIN_BYTES=$((2 * 1024 * 1024 * 1024))
PACLOG_START=""
REBOOT_HINTED=0
HOOKS_FAILED=0
ABORTED=""
CLOCK_FIXED=${MANJARO_UPDATE_CLOCK:-0}
DONE=0
MAINT_NEW=0
declare -a MAINT_NOW=()
REBOOT_WHY=""
declare -a FACTS=()
declare -a ORPHANS=()
SNAP_INSTALL=0
SNAP_GRUB=0
SNAP_SKIP=0
AUR_CLEAN="None"
AUR_IGNORE=""
DEFERRED=0
declare -A AUR_DEFER=()
declare -A AUR_DEFER_OUT=()
declare -A AUR_SELF=()
declare -a SUMMARY=()
declare -A FIX_DONE=()
declare -a DEP_HINTS=()
declare -a IGNORED_PKGS=()
declare -a RESTORE_PKGS=()
declare -a AUR_REINSTALL=()
declare -A AUR_VER=()
declare -A AUR_OOD=()
declare -A AUR_ORPHAN=()

if [[ -t 1 ]]; then
    C_BLUE=$'\e[1;34m' C_GREEN=$'\e[1;32m' C_YELLOW=$'\e[1;33m' C_RED=$'\e[1;31m' C_OFF=$'\e[0m'
    C_DIM=$'\e[2m' C_BG_OK=$'\e[1;97;45m' C_BG_WARN=$'\e[1;30;48;5;208m' C_BG_FAIL=$'\e[1;97;41m'
else
    C_BLUE="" C_GREEN="" C_YELLOW="" C_RED="" C_OFF=""
    C_DIM="" C_BG_OK="" C_BG_WARN="" C_BG_FAIL=""
fi
# ===== Ausgabe und allgemeine Hilfsfunktionen =====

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
    ABORTED=$*
    FAILED=1
    exit 1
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

timed() {
    local name=$1 start=$SECONDS
    shift
    "$@"
    [[ -n $LOG_FILE ]] && printf 'Dauer %s: %d s\n' "$name" $((SECONDS - start)) >>"$LOG_FILE"
    return 0
}

once() {
    [[ -n ${FIX_DONE[$1]:-} ]] && return 1
    FIX_DONE[$1]=1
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

plural() { if (($1 == 1)); then echo "$2"; else echo "$3"; fi; }

fact() {
    FACTS+=("- Thema: $1"$'\n'"  Bedeutung: $2"$'\n'"  Was tun: $3")
}

# Name im Startmenü, leer bei Paketen ohne sichtbaren Eintrag
app_name() {
    local f
    while IFS= read -r f; do
        grep -qiE '^NoDisplay=true' "$f" 2>/dev/null && continue
        sed -n 's/^Name=//p' "$f" 2>/dev/null | head -n 1
        return
    done < <(pacman -Qlq -- "$1" 2>/dev/null | grep -E '^/usr/share/applications/.+\.desktop$')
}

is_new() {
    MAINT_NOW+=("$1")
    grep -qxF -- "$1" "$LOG_DIR/gemeldet" 2>/dev/null && return 1
    MAINT_NEW=1
}

pkg_field() {
    LC_ALL=C pacman "$1" -- "$2" 2>/dev/null | sed -n "s/^$3 *: //p"
}

dep_names() {
    local d
    for d in $1; do
        [[ $d == None ]] || echo "${d%%[<>=]*}"
    done
}

aur_lookup() {
    local json line name i p
    local -a args
    for ((i = 1; i <= $#; i += 50)); do
        args=()
        for p in "${@:i:50}"; do
            args+=(--data-urlencode "arg[]=$p")
        done
        json=$(curl -fsS --proto '=https' --max-time 20 -G https://aur.archlinux.org/rpc/v5/info "${args[@]}" 2>/dev/null) || return 1
        [[ $json == *'"results":['* ]] || return 1
        while IFS= read -r line; do
            [[ $line =~ \"Name\":\"([^\"]+)\" ]] || continue
            name=${BASH_REMATCH[1]}
            [[ $line =~ \"Version\":\"([^\"]+)\" ]] && AUR_VER[$name]=${BASH_REMATCH[1]}
            [[ $line =~ \"OutOfDate\":([0-9]+) ]] && AUR_OOD[$name]=${BASH_REMATCH[1]}
            [[ $line == *'"Maintainer":null'* ]] && AUR_ORPHAN[$name]=1
        done < <(sed 's/},{/}\n{/g' <<<"$json")
    done
    return 0
}

# ===== 1. Start =====

check_internet() {
    local url
    for url in https://manjaro.org https://archlinux.org https://flathub.org; do
        curl -fsS -o /dev/null --max-time 10 "$url" 2>/dev/null && return 0
    done
    return 1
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
    MANJARO_UPDATE_CLOCK="$CLOCK_FIXED" MANJARO_UPDATE_FROM="$SCRIPT_VERSION" exec "$INSTALL_PATH" "$@"
}

clock_hint() {
    SUMMARY+=("[!]       Die Uhr ging falsch und wurde über das Internet gestellt")
    SUMMARY+=("          Handlungsempfehlung: Geht die Uhr nach dem Einschalten öfter falsch, ist wahrscheinlich die Batterie auf der Hauptplatine (CMOS-Batterie) leer. Ein Computer-Fachgeschäft kann sie tauschen.")
}

phase_start() {
    mkdir -p "$LOG_DIR" 2>/dev/null || LOG_DIR=$(mktemp -d)
    rotate_logs
    LOG_FILE="$LOG_DIR/update-$(date +%Y-%m-%d_%H-%M-%S).log"
    LAST_OUT=$(mktemp "$LOG_DIR/.out.XXXXXX")
    ERR_REPORT=$(mktemp "$LOG_DIR/.report.XXXXXX")

    trap finish EXIT
    trap 'echo; err "Das Update wurde abgebrochen."; ABORTED="Das Update wurde abgebrochen (z.B. mit Strg+C). Bitte das Skript erneut starten, damit das System vollständig aktualisiert wird."; FAILED=1; exit 130' INT TERM

    info "Manjaro Update-Skript $SCRIPT_VERSION gestartet: $(date '+%d.%m.%Y %H:%M')"
    if [[ -n ${MANJARO_UPDATE_FROM:-} ]]; then
        SUMMARY+=("[OK]      Update-Skript aktualisiert: $MANJARO_UPDATE_FROM -> $SCRIPT_VERSION")
        unset MANJARO_UPDATE_FROM
    fi
    [[ $CLOCK_FIXED == 1 ]] && clock_hint
    unset MANJARO_UPDATE_CLOCK

    ((EUID == 0)) && die "Bitte das Skript NICHT mit sudo oder als root starten, sondern einfach: manjaro-update"
    command -v pacman >/dev/null || die "pacman wurde nicht gefunden - ist das wirklich ein Manjaro-System?"

    info "Prüfe die Internetverbindung ..."
    if ! check_internet; then
        clock_behind || die "Keine Internetverbindung (no internet) - bitte Netzwerk prüfen und erneut starten."
        warn "Die Uhr deines Rechners geht falsch (sie steht auf $(date '+%d.%m.%Y %H:%M')). Dadurch scheitern sichere Internetverbindungen."
        fix_clock && check_internet || die "Die Uhr deines Rechners geht falsch und konnte nicht automatisch gestellt werden. Bitte Datum und Uhrzeit in den Systemeinstellungen prüfen und das Skript erneut starten. Geht die Uhr nach dem Einschalten öfter falsch, ist wahrscheinlich die Batterie auf der Hauptplatine (CMOS-Batterie) leer."
        ok "Die Uhr wurde über das Internet gestellt."
        CLOCK_FIXED=1
        clock_hint
    fi

    info "Für die Updates werden Administrator-Rechte benötigt."
    sudo -v || die "sudo-Anmeldung fehlgeschlagen (falsches Passwort?)."
    (while kill -0 "$$" 2>/dev/null; do
        sudo -n -v 2>/dev/null
        sleep 50
    done) &
    SUDO_PID=$!

    self_update "$@"
}

# ===== 2. Vorab-Prüfungen (Fälle 2.1-2.6) =====

on_battery() {
    local bat
    for bat in "$POWER_SUPPLY_DIR"/BAT*; do
        [[ -f $bat/status && $(<"$bat/status") == Discharging ]] && return 0
    done
    return 1
}

check_battery() {
    local bat cap
    local -a low=()
    for bat in "$POWER_SUPPLY_DIR"/BAT*; do
        [[ -f $bat/capacity ]] || continue
        cap=$(<"$bat/capacity")
        [[ $cap =~ ^[0-9]+$ ]] || continue
        ((cap < MIN_BATTERY)) || return 0
        low+=("${bat##*/} ($cap %)")
    done
    ((${#low[@]})) && on_battery || return 0

    warn "Der Akku ist nur noch zu ${low[*]} geladen und das Netzteil ist nicht angeschlossen."
    warn "Ein Update bei fast leerem Akku kann das System beschädigen, wenn der Rechner mittendrin ausgeht."
    info "Bitte schließe jetzt das Netzteil an - das Skript wartet bis zu $(((BATTERY_WAIT + 59) / 60)) Minuten ..."

    local waited=0
    while ((waited < BATTERY_WAIT)); do
        sleep 10
        waited=$((waited + 10))
        on_battery || { ok "Netzteil angeschlossen - das Update wird fortgesetzt."; return 0; }
    done
    die "Update abgebrochen: Akku fast leer und kein Netzteil angeschlossen. Bitte Netzteil anschließen und das Skript erneut starten."
}

clock_behind() {
    local f t ref=0
    for f in /var/log/pacman.log /var/lib/pacman/local; do
        t=$(stat -c %Y -- "$f" 2>/dev/null) || continue
        ((t > ref)) && ref=$t
    done
    (($(date +%s) < ref - 86400))
}

check_ntp() {
    command -v timedatectl >/dev/null || return 0
    [[ $(timedatectl show -p NTP --value 2>/dev/null) == yes ]] && return 0
    systemctl is-active --quiet chronyd ntpd 2>/dev/null && return 0
    info "Die automatische Zeit-Synchronisation (NTP) ist ausgeschaltet - schalte sie ein ..."
    if run_fix sudo timedatectl set-ntp true; then
        SUMMARY+=("[!]       Automatische Zeit-Synchronisation (NTP) war ausgeschaltet und wurde eingeschaltet")
        return 0
    fi
    SUMMARY+=("[!]       Automatische Zeit-Synchronisation (NTP) ist ausgeschaltet und konnte nicht eingeschaltet werden")
    return 1
}

fix_clock() {
    local i
    command -v timedatectl >/dev/null || return 1
    check_ntp || return 1
    info "Warte bis zu 30 Sekunden, bis die Uhr gestellt ist ..."
    for ((i = 0; i < 6; i++)); do
        [[ $(timedatectl show -p NTPSynchronized --value 2>/dev/null) == yes ]] && ! clock_behind && return 0
        sleep 5
    done
    return 1
}

fix_space() {
    info "Wenig Speicherplatz - entferne alte Pakete aus dem Paket-Cache ..."
    if command -v paccache >/dev/null; then
        run_fix sudo paccache -rk1 && run_fix sudo paccache -ruk0
    else
        run_fix "${PAC[@]}" -Sc --noconfirm
    fi
}

check_snapshot() {
    local fs
    command -v snapper >/dev/null && return 0
    fs=$(findmnt -no FSTYPE / 2>/dev/null)
    if [[ $fs == btrfs ]]; then
        if command -v timeshift-autosnap >/dev/null; then
            :
        elif command -v timeshift >/dev/null; then
            SUMMARY+=("[!]       Timeshift ist installiert, legt aber vor Updates keinen automatischen Schnappschuss an")
            SUMMARY+=("          Handlungsempfehlung: Für automatische Schnappschüsse vor jedem Update: sudo pacman -S timeshift-autosnap-manjaro")
        elif [[ $(findmnt -no SOURCE / 2>/dev/null) == *"[/@]" ]]; then
            SNAP_INSTALL=1
        else
            SUMMARY+=("[!]       Keine automatischen System-Schnappschüsse eingerichtet")
            SUMMARY+=("          Handlungsempfehlung: Dein Btrfs-System hat nicht die Aufteilung, die Timeshift braucht (Unterbereich @).")
            SUMMARY+=("          Schnappschüsse bitte mit Hilfe einrichten, z.B. mit Snapper.")
        fi
        if ((SNAP_INSTALL)) || command -v timeshift-autosnap >/dev/null; then
            command -v grub-mkconfig >/dev/null && [[ ! -e /etc/grub.d/41_snapshots-btrfs ]] && SNAP_GRUB=1
        fi
        return 0
    fi
    command -v timeshift-autosnap >/dev/null && grep -qE '"backup_device_uuid" *: *"[^"]+' /etc/timeshift/timeshift.json 2>/dev/null && return 0
    SUMMARY+=("[!]       Keine automatischen System-Schnappschüsse eingerichtet")
    SUMMARY+=("          Handlungsempfehlung: Dein Dateisystem (${fs:-unbekannt}) kann keine Schnappschüsse.")
    SUMMARY+=("          Mit dem Programm Timeshift kannst du stattdessen Sicherungskopien des Systems")
    SUMMARY+=("          anlegen (dauert länger und braucht Platz, am besten auf einer zweiten Festplatte).")
    SUMMARY+=("          Einrichtung: Timeshift installieren, darin \"RSYNC\" wählen und den Assistenten folgen.")
    SUMMARY+=("          Danach macht timeshift-autosnap-manjaro vor jedem Update automatisch eine Kopie.")
}

check_ignorepkg() {
    local pat p
    local -a pats=() installed=()
    mapfile -t pats < <(pacman-conf --config "$PACMAN_CONF" IgnorePkg 2>/dev/null)
    ((${#pats[@]})) || return 0
    mapfile -t installed < <(pacman -Qq 2>/dev/null)
    for p in "${installed[@]}"; do
        for pat in "${pats[@]}"; do
            [[ $p == $pat ]] && { IGNORED_PKGS+=("$p"); break; }
        done
    done
    ((${#IGNORED_PKGS[@]})) || return 0
    SUMMARY+=("[!]       Vom Update ausgeschlossen (IgnorePkg): ${IGNORED_PKGS[*]}")
    SUMMARY+=("          Handlungsempfehlung: Diese Pakete werden nicht aktualisiert - das kann Teil-Updates erzeugen und andere Programme kaputt machen.")
    SUMMARY+=("          Meist ist das ein alter Notbehelf. Wenn es keinen bewussten Grund mehr gibt: den Eintrag IgnorePkg in $PACMAN_CONF entfernen.")
}

phase_precheck() {
    local free_kb
    free_kb=$(df --output=avail -k / 2>/dev/null | tail -n 1 | tr -d ' ')
    if [[ $free_kb =~ ^[0-9]+$ ]] && ((free_kb < MIN_FREE_KB)); then
        warn "Nur noch $((free_kb / 1024)) MB frei auf der Systempartition."
        fix_space
    fi
    check_battery
    check_ntp
    check_snapshot
    check_ignorepkg
}

# ===== 3. System-Update (Fälle 3.1-3.15) =====

cmd_repo() {
    wait_for_lock || return 1
    run_logged "${PAC[@]}" -Syu --noconfirm
}

# Ein arbeitendes Paketprogramm hält die Sperrdatei geöffnet, eine verwaiste gehört niemandem
lock_holder() {
    sudo find /proc -maxdepth 3 -path '/proc/[0-9]*/fd/*' -lname "$LOCK" 2>/dev/null | cut -d / -f 3 | sort -u
}

fix_lock() {
    [[ -e $LOCK ]] || return 0
    local holder
    holder=$(lock_holder | paste -sd ',')
    if [[ -n $holder ]] || pgrep -x "$PKG_MANAGERS" >/dev/null; then
        err "Ein anderes Paketprogramm läuft noch (z.B. Pamac / 'Software hinzufügen/entfernen')."
        err "Bitte dieses Programm schließen und das Skript erneut starten."
        {
            echo "Paketdatenbank gesperrt, folgendes Paketprogramm läuft noch:"
            pgrep -ax "$PKG_MANAGERS"
            [[ -n $holder ]] && ps -o pid=,comm= -p "$holder"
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

fix_keyring() {
    info "Aktualisiere die Signatur-Schlüssel (Keyrings) ..."
    if run_fix "${PAC[@]}" -Sy --noconfirm --needed archlinux-keyring manjaro-keyring; then
        run_fix sudo pacman-key --populate archlinux manjaro && return 0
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

cache_file() {
    local dir f
    while IFS= read -r dir; do
        for f in "${dir%/}/$1-$2-"*.pkg.tar.*; do
            [[ -f $f && $f != *.sig ]] && { echo "$f"; return 0; }
        done
    done < <(pacman-conf CacheDir 2>/dev/null)
    return 1
}

removable_orphans() {
    local p o
    local -A in_set=()
    for p; do in_set[$p]=1; done
    for p; do
        pacman -Qqe -- "$p" >/dev/null 2>&1 && return 1
        for o in $(pkg_field -Qi "$p" 'Optional For'); do
            [[ $o == None || -n ${in_set[$o]:-} ]] || return 1
        done
    done
}

resolve_blocker() {
    local pkg=$1 names r d ver file
    local -a set=() reqs=() needed=()

    if LC_ALL=C pacman -Si -- "$pkg" >/dev/null 2>&1; then
        DEP_HINTS+=("$pkg ist noch in den Manjaro-Paketquellen, passt aber nicht zur neuen Version einer Abhängigkeit. Die Manjaro-Server sind vermutlich noch nicht synchron - bitte das Skript in ein paar Tagen erneut starten.")
        once mirrors && fix_mirrors
        return
    fi

    if pacman -Qqe -- "$pkg" >/dev/null 2>&1; then
        DEP_HINTS+=("$pkg wurde aus den Manjaro-Paketquellen entfernt und blockiert das System-Update. Es wurde von Hand installiert und wird deshalb NICHT automatisch gelöscht. Bitte den Update-Bericht in einen KI-Chat kopieren und fragen, ob $pkg entfernt werden kann.")
        return 1
    fi

    mapfile -t set < <(LC_ALL=C pacman -Rsc --print --print-format '%n' -- "$pkg" 2>/dev/null)
    if ((${#set[@]})) && removable_orphans "${set[@]}"; then
        warn "$pkg wurde aus den Manjaro-Paketquellen entfernt und wird von keinem Programm mehr gebraucht."
        info "Entferne die nicht mehr benötigten Pakete: ${set[*]} ..."
        run_fix "${PAC[@]}" -Rn --noconfirm -- "${set[@]}" || return 1
        SUMMARY+=("[!]       Entfernt (aus Manjaro entfernt und von nichts mehr gebraucht): ${set[*]}")
        return 0
    fi

    names=" $pkg $(dep_names "$(pkg_field -Qi "$pkg" Provides)" | paste -sd ' ') "
    read -ra reqs <<<"$(pkg_field -Qi "$pkg" 'Required By')"
    for r in "${reqs[@]}"; do
        [[ $r == None ]] && continue
        if ! LC_ALL=C pacman -Si -- "$r" >/dev/null 2>&1; then
            needed+=("$r")
            continue
        fi
        for d in $(dep_names "$(pkg_field -Si "$r" 'Depends On')"); do
            [[ $names == *" $d "* ]] && { needed+=("$r"); break; }
        done
    done

    ver=$(pacman -Q -- "$pkg" 2>/dev/null | awk '{print $2}')
    file=$(cache_file "$pkg" "$ver")

    if ((${#needed[@]} == 0)) && [[ ${reqs[0]:-None} != None ]]; then
        if [[ -z $file ]]; then
            DEP_HINTS+=("$pkg wurde aus den Manjaro-Paketquellen entfernt. Die neuen Versionen von ${reqs[*]} brauchen es nicht mehr, es liegt aber keine Sicherungskopie im Paket-Cache. Es wird deshalb NICHT automatisch gelöscht. Bitte den Update-Bericht in einen KI-Chat kopieren.")
            return 1
        fi
        warn "$pkg wurde aus den Manjaro-Paketquellen entfernt - die neuen Versionen von ${reqs[*]} brauchen es nicht mehr."
        info "Entferne $pkg (Sicherungskopie: $file) ..."
        run_fix "${PAC[@]}" -Rdd --noconfirm -- "$pkg" || return 1
        RESTORE_PKGS+=("$file")
        SUMMARY+=("[!]       Entfernt: $pkg (aus Manjaro entfernt, die neuen Versionen von ${reqs[*]} brauchen es nicht mehr)")
        return 0
    fi

    if ((${#needed[@]})) && aur_lookup "$pkg" && [[ -n ${AUR_VER[$pkg]:-} ]]; then
        if [[ -z $file ]]; then
            DEP_HINTS+=("$pkg wurde von Manjaro ins AUR verschoben und wird noch gebraucht von: ${needed[*]}. Es liegt aber keine Sicherungskopie im Paket-Cache, deshalb wird es NICHT automatisch ausgetauscht. Bitte den Update-Bericht in einen KI-Chat kopieren.")
            return 1
        fi
        warn "$pkg wurde von Manjaro ins AUR verschoben und wird noch gebraucht von: ${needed[*]}."
        info "Entferne $pkg vorübergehend (Sicherungskopie: $file) und installiere es nach dem System-Update neu aus dem AUR ..."
        run_fix "${PAC[@]}" -Rdd --noconfirm -- "$pkg" || return 1
        RESTORE_PKGS+=("$file")
        AUR_REINSTALL+=("$pkg")
        return 0
    fi

    DEP_HINTS+=("$pkg wurde aus den Manjaro-Paketquellen entfernt, wird aber noch gebraucht von: ${needed[*]:-einem anderen Programm}. Es wird deshalb NICHT automatisch gelöscht. Bitte den Update-Bericht in einen KI-Chat kopieren und fragen, ob diese Pakete noch gebraucht werden.")
    return 1
}

fix_deps() {
    local pkg rc=1
    for pkg in "${IGNORED_PKGS[@]}"; do
        grep -qE -- "(^|[^A-Za-z0-9@._+-])$(re_escape "$pkg")([^A-Za-z0-9@._+-]|$)" "$LAST_OUT" && once "ign:$pkg" &&
            DEP_HINTS+=("$pkg ist in $PACMAN_CONF vom Update ausgeschlossen (IgnorePkg) und kommt in der Fehlermeldung vor. Die Sperrung blockiert vermutlich das Update. Bitte prüfen, ob sie noch gebraucht wird, und sie sonst entfernen.")
    done
    for pkg in $(grep -oE "(breaks dependency|unable to satisfy dependency) '[^']+' required by [^ ]+" "$LAST_OUT" | awk '{print $NF}' | sort -u); do
        once "dep:$pkg" || continue
        resolve_blocker "$pkg" && rc=0
    done
    return "$rc"
}

fix_autosnap() {
    has 'Creating Timeshift snapshot before upgrade' && has 'failed to run transaction hooks' && once autosnap || return 1
    warn "Der automatische Timeshift-Schnappschuss vor dem Update ist fehlgeschlagen - versuche das Update ohne Schnappschuss ..."
    SNAP_SKIP=1
    PAC=(sudo env LC_ALL=C SKIP_AUTOSNAP=1 stdbuf -oL pacman)
    SUMMARY+=("[FEHLER]  Timeshift-Schnappschuss vor dem Update fehlgeschlagen - das Update wurde ohne Schnappschuss versucht")
    SUMMARY+=("          Handlungsempfehlung: Timeshift prüfen (Programm öffnen). Bis dahin gibt es vor Updates keinen Weg zurück.")
    FAILED=1
    {
        echo
        echo "--- Timeshift-Schnappschuss vor dem Update ---"
        echo "Hinweis: Der pacman-Haken von timeshift-autosnap konnte keinen Schnappschuss anlegen und hat dadurch das Update blockiert. Das Skript hat das Update ohne Schnappschuss wiederholt (SKIP_AUTOSNAP=1). Bitte erklären, warum Timeshift scheitert und wie ich es repariere."
        echo "Letzte Ausgabe:"
        grep -v '^[[:space:]]*$' "$LAST_OUT" | tail -n 40
    } >>"$ERR_REPORT"
    return 0
}

fix_system() {
    fix_autosnap || fix_repo || fix_deps
}

restore_removed() {
    ((${#RESTORE_PKGS[@]})) || return 0
    info "Das System-Update ist trotzdem fehlgeschlagen - stelle die entfernten Pakete wieder her ..."
    if run_fix "${PAC[@]}" -U --noconfirm --asdeps -- "${RESTORE_PKGS[@]}"; then
        SUMMARY+=("[OK]      Wiederhergestellt: ${RESTORE_PKGS[*]##*/}")
        return 0
    fi
    SUMMARY+=("[FEHLER]  Wiederherstellung fehlgeschlagen: ${RESTORE_PKGS[*]##*/}")
    FAILED=1
    {
        echo
        echo "--- Wiederherstellung entfernter Pakete ---"
        echo "Hinweis: Das Skript hatte Pakete entfernt, um das System-Update zu ermöglichen. Das Update schlug trotzdem fehl und die Wiederherstellung ebenfalls. Befehl zur Wiederherstellung:"
        echo "sudo pacman -U --asdeps ${RESTORE_PKGS[*]}"
    } >>"$ERR_REPORT"
}

check_hooks() {
    local h critical=0 list prev
    local -a failed=() ran=() old=()
    mapfile -t failed < <(awk '/^:: Running post-transaction hooks/ {p=1}
        p && /^\( *[0-9]+\/[0-9]+\) / {h=$0; sub(/^\( *[0-9]+\/[0-9]+\) /, "", h)}
        p && /^error: command failed to execute correctly/ {print (h == "" ? "unbekannter Schritt" : h)}' "$LAST_OUT" 2>/dev/null)
    mapfile -t ran < <(sed -n '/^:: Running post-transaction hooks/,$p' "$LAST_OUT" 2>/dev/null | sed -nE 's/^\( *[0-9]+\/[0-9]+\) //p')
    sed -n '/^:: Running post-transaction hooks/,$p' "$LAST_OUT" 2>/dev/null | grep -qE '^==> ERROR:|^Error! ' && critical=1
    for h in "${failed[@]}"; do
        [[ ${h,,} =~ initramfs|initcpio|dkms|module|grub|kernel|nvidia|ucode ]] && critical=1
    done
    if ((critical == 0)); then
        prev=$(list_logs | grep -vxF -- "$LOG_FILE" | head -n 1)
        [[ -n $prev ]] && while IFS= read -r h; do
            printf '%s\n' "${ran[@]}" | grep -qxF -- "$h" || old+=("$h")
        done < <(sed -n 's/^Nacharbeit fehlgeschlagen: //p' "$prev")
        ((${#failed[@]} + ${#old[@]})) || return 0
        for h in "${failed[@]}" "${old[@]}"; do
            [[ -n $LOG_FILE ]] && printf 'Nacharbeit fehlgeschlagen: %s\n' "$h" >>"$LOG_FILE"
        done
        list=$(printf '%s, ' "${failed[@]}" "${old[@]/%/ (aus einem früheren Lauf)}")
        SUMMARY+=("[!]       Ein Schritt nach dem System-Update meldete einen Fehler: ${list%, }")
        SUMMARY+=("          Handlungsempfehlung: Meist harmlos. Tritt es bei jedem Update auf, das Programm prüfen, zu dem dieser Schritt gehört.")
        return 0
    fi
    list=$(printf '%s, ' "${failed[@]}")
    list=${list%, }
    err "Ein wichtiger Schritt nach dem System-Update ist fehlgeschlagen - den Rechner NOCH NICHT neu starten!"
    SUMMARY+=("[FEHLER]  Nacharbeiten nach dem System-Update fehlgeschlagen: ${list:-Initramfs oder Kernel-Module}")
    SUMMARY+=("          Handlungsempfehlung: Den Rechner NOCH NICHT neu starten! Sonst startet er eventuell nicht mehr oder zeigt einen schwarzen Bildschirm.")
    SUMMARY+=("          Erst den Update-Bericht unten in einen KI-Chat kopieren und das Problem beheben.")
    FAILED=1
    REBOOT_HINTED=1
    HOOKS_FAILED=1
    {
        echo
        echo "--- Nacharbeiten nach dem System-Update ---"
        echo "Hinweis: Die Pakete wurden installiert, aber mindestens ein Schritt danach ist fehlgeschlagen (z.B. Initramfs erzeugen oder Kernel-Module bauen). Ich habe den Rechner noch NICHT neu gestartet. Bitte erkläre mir, wie ich das repariere, bevor ich neu starte, und wie ich prüfe, ob es geklappt hat."
        echo "Fehlgeschlagene Schritte: ${list:-nicht eindeutig erkennbar}"
        echo "Ausgabe ab den Nacharbeiten:"
        sed -n '/^:: Running post-transaction hooks/,$p' "$LAST_OUT" | grep -v '^[[:space:]]*$' | tail -n 60
    } >>"$ERR_REPORT"
}

phase_system() {
    PACLOG_START=$(wc -l <"$PACMAN_LOG" 2>/dev/null)
    if ! run_step "System-Pakete (pacman)" cmd_repo fix_system; then
        REPO_OK=0
        if has 'breaks dependency|unable to satisfy dependency'; then
            local h
            for h in "${DEP_HINTS[@]}"; do
                SUMMARY+=("          Handlungsempfehlung: $h")
            done
        fi
        restore_removed
    fi
    check_hooks
}

# ===== 4. Werkzeuge (Fälle 4.1-4.6) =====

# Liefert "x11" oder "wayland", wenn eine grafische Sitzung läuft, sonst nichts
clip_kind() {
    if [[ ${XDG_SESSION_TYPE:-} == wayland || -n ${WAYLAND_DISPLAY:-} ]]; then
        echo wayland
    elif [[ ${XDG_SESSION_TYPE:-} == x11 || -n ${DISPLAY:-} ]]; then
        echo x11
    fi
}

ensure_tool() {
    local tool=$1
    shift
    command -v "$tool" >/dev/null && return 0

    info "$tool ist nicht installiert - versuche die Installation ..."
    if "$@" && command -v "$tool" >/dev/null; then
        ok "$tool wurde installiert."
        SUMMARY+=("[OK]      Installation von $tool")
    else
        warn "$tool konnte nicht installiert werden - das Update wird fortgesetzt."
        SUMMARY+=("[!]       Installation von $tool fehlgeschlagen")
    fi
}

install_yay_from_aur() (
    local dir
    run_fix sudo pacman -S --needed --noconfirm git base-devel || return 1
    dir=$(mktemp -d) || return 1
    trap 'run_fix rm -rf -- "$dir"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    run_fix git clone -- https://aur.archlinux.org/yay.git "$dir/yay" &&
        (CDPATH= cd -- "$dir/yay" && run_fix makepkg -si --noconfirm)
)

install_yay() {
    local repo_info
    if repo_info=$(LC_ALL=C pacman -Si yay 2>&1); then
        run_fix sudo pacman -S --needed --noconfirm yay
    elif [[ $repo_info == "error: package 'yay' was not found" ]]; then
        warn "yay fehlt in den offiziellen Paketquellen - baue es aus dem AUR. Dabei wird ein Build-Skript aus der Community ausgeführt."
        install_yay_from_aur
    else
        warn "Die offiziellen Paketquellen konnten nicht auf yay geprüft werden."
        printf '%s\n' "$repo_info" | tee -a "$LOG_FILE"
        return 1
    fi
}

phase_tools() {
    ((REPO_OK)) || return 0
    ensure_tool arch-audit run_fix sudo pacman -S --needed --noconfirm arch-audit
    ensure_tool paccache run_fix sudo pacman -S --needed --noconfirm pacman-contrib
    ensure_tool smartctl run_fix sudo pacman -S --needed --noconfirm smartmontools
    ((SNAP_INSTALL)) && ensure_tool timeshift-autosnap run_fix sudo pacman -S --needed --noconfirm timeshift timeshift-autosnap-manjaro
    ((SNAP_GRUB)) && ensure_tool grub-btrfsd run_fix sudo pacman -S --needed --noconfirm grub-btrfs
    case $(clip_kind) in
        x11)     ensure_tool xclip   run_fix sudo pacman -S --needed --noconfirm xclip ;;
        wayland) ensure_tool wl-copy run_fix sudo pacman -S --needed --noconfirm wl-clipboard ;;
    esac
    ensure_tool yay install_yay
}

# ===== 5. AUR-Update (Fälle 5.1-5.3) =====

cmd_aur() {
    wait_for_lock || return 1
    local ignore=() skip=()
    [[ -n $AUR_IGNORE ]] && ignore=(--ignore "$AUR_IGNORE")
    ((SNAP_SKIP)) && skip=(env SKIP_AUTOSNAP=1)
    ((SNAP_SKIP)) && ignore+=(--sudoflags --preserve-env=SKIP_AUTOSNAP)
    run_logged "${skip[@]}" yay -Sua --noconfirm --answerclean "$AUR_CLEAN" --answerdiff None --answeredit None --removemake "${ignore[@]}"
}

reinstall_aur() {
    ((${#AUR_REINSTALL[@]})) || return 0
    local list=${AUR_REINSTALL[*]}
    echo
    info "Installiere die von Manjaro ins AUR verschobenen Pakete neu: $list"
    if command -v yay >/dev/null && run_logged yay -S --asdeps --noconfirm --answerclean All --answerdiff None --answeredit None --removemake "${AUR_REINSTALL[@]}"; then
        SUMMARY+=("[!]       Von Manjaro ins AUR verschoben, neu aus dem AUR installiert: $list")
        return 0
    fi
    SUMMARY+=("[FEHLER]  Neuinstallation aus dem AUR fehlgeschlagen: $list")
    SUMMARY+=("          Handlungsempfehlung: Update-Bericht unten in einen KI-Chat kopieren. Programme, die $list brauchen, funktionieren bis dahin eventuell nicht.")
    FAILED=1
    {
        echo
        echo "--- Neuinstallation aus dem AUR ---"
        echo "Hinweis: $list wurde von Manjaro ins AUR verschoben und blockierte das System-Update. Das Skript hat es entfernt, das System-Update lief durch, aber die Neuinstallation aus dem AUR ist fehlgeschlagen. Erneut versuchen mit: yay -S --asdeps $list"
        command -v yay >/dev/null || echo "yay ist nicht installiert."
        echo "Letzte Ausgabe:"
        grep -v '^[[:space:]]*$' "$LAST_OUT" | tail -n 60
    } >>"$ERR_REPORT"
    return 1
}

defer_pkg() {
    [[ ",$AUR_IGNORE," == *",$1,"* ]] && return 1
    AUR_IGNORE+="${AUR_IGNORE:+,}$1"
    AUR_DEFER[$1]=$2
    AUR_DEFER_OUT[$1]=$(grep -v '^[[:space:]]*$' "$LAST_OUT" | tail -n 60)
    warn "Zurückgestellt: $1 ($2${3-, als Manjaro gerade anbietet})"
    return 0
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

failed_while() {
    local failed
    failed=$(grep -oE '^[^ ]+ - exit status [0-9]+' "$LAST_OUT" | awk '{print $1}' | sort -u)
    awk -v pat="$1" '/==> Making package: /{pkg=$4} tolower($0) ~ pat {if (pkg != "") print pkg}' "$LAST_OUT" | sort -u |
        if [[ -n $failed ]]; then grep -Fxf <(printf '%s\n' "$failed"); else cat; fi
}

tool_owner() {
    local exe
    exe=$(command -v "$1") || return 1
    pacman -Qqo -- "$exe" 2>/dev/null || echo "-"
}

tool_hint() {
    case $2 in
        "$HOME"/.nvm/*) echo "nvm install --lts" ;;
        "$HOME"/.local/share/fnm/* | "$HOME"/.fnm/*) echo "fnm install --lts" ;;
        "$HOME"/.volta/*) echo "volta install node" ;;
        "$HOME"/.pyenv/*) echo "mit pyenv eine neuere Python-Version installieren (pyenv install --list zeigt die verfügbaren)" ;;
        "$HOME"/*conda*/* | "$HOME"/miniforge*/*) echo "Conda ist aktiv und stört den Bau von Paketen - vor dem Update ausführen: conda deactivate" ;;
        "$HOME"/.local/bin/*) echo "pipx upgrade $1 (oder: pip install --user --upgrade $1)" ;;
        /usr/local/*) echo "$1 wurde von Hand nach /usr/local installiert - dort aktualisieren oder entfernen, dann wird die Manjaro-Version benutzt" ;;
    esac
}

update_toolchain() {
    local owner
    owner=$(tool_owner "$2")
    [[ -n $(failed_while "$1") ]] && command -v rustup >/dev/null &&
        [[ $owner == rustup || $(command -v "$2") == "$HOME"/.cargo/bin/* ]] && once rustup || return 1
    info "Rust wird bei dir über rustup verwaltet, nicht über Manjaro - aktualisiere es (rustup update stable) ..."
    if run_fix rustup update stable; then
        SUMMARY+=("[OK]      Rust über rustup aktualisiert (rustup update stable)")
        return 0
    fi
    SUMMARY+=("[!]       Rust konnte über rustup nicht aktualisiert werden")
    SUMMARY+=("          Handlungsempfehlung: Im Terminal ausführen und die Meldung lesen: rustup update stable")
    return 1
}

defer_matching() {
    local k found=1 self=0 path hint owner=""
    [[ -n ${3:-} ]] && owner=$(tool_owner "$3")
    [[ $owner == - ]] && self=1
    for k in $(failed_while "$1"); do
        if [[ $owner == - || $owner == rustup ]]; then
            defer_pkg "$k" "$2" ", nicht von Manjaro verwaltet - Warten auf Manjaro hilft nicht" && found=0 && AUR_SELF[$k]=1
        else
            defer_pkg "$k" "$2" && found=0
        fi
    done
    if ((found == 0 && self)) && once "self:$3"; then
        path=$(command -v "$3")
        hint=$(tool_hint "$3" "$path")
        SUMMARY+=("[!]       $3 stammt nicht aus einem Manjaro-Paket (selbst installiert: $path) - Warten auf Manjaro hilft hier nicht")
        SUMMARY+=("          Handlungsempfehlung: ${hint:-$3 mit dem Werkzeug aktualisieren, mit dem du es installiert hast.}")
    fi
    return "$found"
}

fix_aur() {
    local keys k rc=0 new=0
    fix_autosnap && return 0
    for k in $(grep -oiE '\(required by: [^)]+\)' "$LAST_OUT" | sed -E 's/.*required by: ([^)]+)\)/\1/I' | tr ', ' '\n\n' | sed '/^$/d' | sort -u); do
        defer_pkg "$k" "braucht eine neuere Abhängigkeit" && new=1
    done
    update_toolchain 'requires rustc|rustc .* is not supported' rustc && return 0
    defer_matching 'requires rustc|rustc .* is not supported' "braucht ein neueres Rust" rustc && new=1
    defer_matching 'requires go >= ?[0-9]|go[.]mod requires go' "braucht ein neueres Go" go && new=1
    defer_matching 'cmake [0-9.]+ or higher is required' "braucht ein neueres CMake" cmake && new=1
    defer_matching 'meson version is .* but project requires' "braucht ein neueres Meson" meson && new=1
    defer_matching 'requires a different python|python [0-9.]+ or (newer|higher|later) is required|requires python ?>= ?[0-9]' "braucht ein neueres Python" python && new=1
    defer_matching 'engine "node" is incompatible|requires node(js)? ?>= ?[0-9]|node(js)? [0-9.]+ or (newer|higher|later) is required' "braucht ein neueres Node.js" node && new=1
    defer_matching 'gcc (version )?[0-9.]+ or (newer|higher|later) is required|requires gcc ?>= ?[0-9]' "braucht einen neueren GCC-Compiler" gcc && new=1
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

phase_aur() {
    ((REPO_OK)) && reinstall_aur

    if ! command -v yay >/dev/null; then
        SUMMARY+=("[--]      AUR-Pakete (yay ist nicht installiert)")
    elif ((REPO_OK)); then
        if ! run_step "AUR-Pakete (yay)" cmd_aur fix_aur; then
            local aur_failed
            aur_failed=$(grep -oE '^[^ ]+ - exit status [0-9]+' "$LAST_OUT" | awk '{print $1}' | sort -u | paste -sd ' ')
            [[ -n $aur_failed ]] && SUMMARY+=("          Nicht gebaut: $aur_failed - alle anderen AUR-Pakete wurden aktualisiert")
        fi
        local pkg streak until why
        for pkg in ${AUR_IGNORE//,/ }; do
            streak=$(defer_streak "$pkg")
            until=" bis Manjaro nachzieht"
            why="als Manjaro anbietet. Bitte prüfen, ob Manjaro wirklich nur hinterherhinkt oder ob ein anderes Problem vorliegt."
            if [[ -n ${AUR_SELF[$pkg]:-} ]]; then
                until=""
                why="als installiert ist. Das Werkzeug wird nicht von Manjaro verwaltet, Warten auf Manjaro hilft also nicht. Bitte erklären, wie ich es aktualisiere."
            fi
            if ((streak < DEFER_LIMIT)); then
                SUMMARY+=("[!]       Zurückgestellt$until: $pkg (${AUR_DEFER[$pkg]}) - $streak. Tag in Folge")
                continue
            fi
            SUMMARY+=("[FEHLER]  $pkg: seit $streak Tagen in Folge zurückgestellt (${AUR_DEFER[$pkg]})")
            FAILED=1
            {
                echo
                echo "--- AUR-Paket $pkg: an $streak Update-Tagen in Folge zurückgestellt ---"
                echo "Hinweis: Das Skript überspringt dieses Paket seit $streak Tagen mit Update-Lauf, weil es ${AUR_DEFER[$pkg]#braucht } braucht, $why"
                echo "Letzte Ausgabe:"
                printf '%s\n' "${AUR_DEFER_OUT[$pkg]}"
            } >>"$ERR_REPORT"
        done
    else
        SUMMARY+=("[--]      AUR-Pakete (übersprungen, weil das System-Update fehlschlug)")
    fi
}

# ===== 6. Flatpak und Snap (Fälle 6.1-6.4) =====

cmd_flatpak() {
    run_logged flatpak update -y --noninteractive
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

flatpak_refs() {
    LC_ALL=C flatpak list -a --runtime --columns=ref,size 2>/dev/null | sort -u
}

# Bewusst ohne sudo: Als root sieht Flatpak die Programme des Benutzers nicht
clean_flatpak() {
    local before after gone size
    before=$(flatpak_refs)
    info "Entferne ungenutzte Flatpak-Bausteine ..."
    if ! run_fix flatpak uninstall --unused --noninteractive; then
        SUMMARY+=("[!]       Ungenutzte Flatpak-Bausteine konnten nicht entfernt werden (nicht schlimm, sie belegen nur Platz)")
        return 0
    fi
    after=$(flatpak_refs)
    [[ -n $after ]] || return 0
    gone=$(comm -23 <(echo "$before") <(echo "$after"))
    [[ -n $gone ]] || return 0
    size=$(LC_ALL=C awk -F'\t' '{gsub(/[^0-9.A-Za-z]+/, " ", $2); split($2, a, " ")
        s += a[1] * (a[2] == "GB" ? 1e9 : a[2] == "MB" ? 1e6 : a[2] == "kB" ? 1e3 : 1)} END {printf "%.0f", s}' <<<"$gone")
    SUMMARY+=("[OK]      Ungenutzte Flatpak-Bausteine entfernt: $(wc -l <<<"$gone") (ca. $(human_size "$size"))")
}

# Geschützte (gepinnte) Bausteine, die nachweislich kein Programm nutzt
pinned_unused() {
    local refs used pat ref base n a b
    refs=$(LC_ALL=C flatpak list -a --columns=ref 2>/dev/null)
    used=$(LC_ALL=C flatpak list --app --columns=runtime 2>/dev/null)
    while read -r pat; do
        IFS=/ read -r n a b <<<"${pat#runtime/}"
        while read -r ref; do
            [[ -n $ref && $ref == ${n:-*}/${a:-*}/${b:-*} ]] || continue
            grep -qxF -- "$ref" <<<"$used" && continue
            base=$(LC_ALL=C flatpak info --show-metadata "$ref" </dev/null 2>/dev/null | sed -nE '/^\[ExtensionOf\]/,$s/^ref *= *(runtime|app)\///p' | head -n 1)
            if [[ -n $base ]]; then
                grep -qxF -- "$base" <<<"$refs" && continue
            elif [[ ! ${ref%%/*} =~ \.(Platform|Sdk)$ ]]; then
                continue
            fi
            echo "$ref"
        done <<<"$refs"
    done < <(LC_ALL=C flatpak pin 2>/dev/null | grep '^ ') | sort -u
}

check_pinned() {
    local ref new=0
    local -a pinned=()
    mapfile -t pinned < <(pinned_unused)
    ((${#pinned[@]})) || return 0
    for ref in "${pinned[@]}"; do
        is_new "flatpak-pin $ref" && new=1
    done
    fact "$(plural ${#pinned[@]} "Ein geschützter Flatpak-Baustein, den" "${#pinned[@]} geschützte Flatpak-Bausteine, die") kein Programm mehr nutzt: ${pinned[*]}" \
        "Vermutlich einmal von Hand installiert, z.B. zum Testen, und dann vergessen. Das belegt nur etwas Platz." \
        "Nichts. Das Skript entfernt so etwas nie selbst. Auf Nachfrage kann man klären, ob es weg kann. Befehl dazu: flatpak uninstall ${pinned[*]}"
    if ((new)); then
        SUMMARY+=("[!]       Geschützte Flatpak-Bausteine, die kein Programm mehr nutzt: ${pinned[*]}")
        SUMMARY+=("          Handlungsempfehlung: Vielleicht zum Testen installiert und vergessen. Entfernen, falls nicht mehr gebraucht: flatpak uninstall ${pinned[*]}")
    else
        SUMMARY+=("[!]       $(plural ${#pinned[@]} "Einen geschützten Flatpak-Baustein" "${#pinned[@]} geschützte Flatpak-Bausteine") nutzt kein Programm mehr (schon gemeldet)")
    fi
}

cmd_snap() {
    run_logged sudo snap refresh
}

fix_snap() {
    if systemctl -q is-active snapd.service 2>/dev/null; then
        return 1
    fi
    once snap || return 1
    info "Der Snap-Dienst (snapd) läuft nicht - starte ihn (nicht dauerhaft, höchstens bis zum nächsten Neustart) ..."
    run_fix sudo systemctl start snapd.service
}

phase_flatpak() {
    if command -v flatpak >/dev/null; then
        run_step "Flatpak-Programme" cmd_flatpak fix_flatpak && clean_flatpak
        check_pinned
        local eol apps
        eol=$(LC_ALL=C flatpak list --runtime --columns=application,branch,options 2>/dev/null | awk -F'\t' '$3 ~ /(^|,)eol=/ {print $1 "|" $2}')
        if [[ -n $eol ]]; then
            apps=$(LC_ALL=C flatpak list --app --columns=name,runtime 2>/dev/null |
                awk -F'\t' 'NR == FNR {old[$0] = 1; next} {split($2, r, "/"); if ((r[1] "|" r[3]) in old) print $1}' <(echo "$eol") - | sort -u | paste -sd ',' | sed 's/,/, /g')
            if [[ -n $apps ]]; then
                SUMMARY+=("[!]       Diese Flatpak-Programme nutzen eine veraltete Grundlage ohne Sicherheitsupdates: $apps")
                SUMMARY+=("          Handlungsempfehlung: Nichts tun. Der Hersteller muss das Programm umstellen, das Update kommt dann automatisch.")
                fact "Programme mit veralteter technischer Grundlage: $apps" \
                    "Die Programme laufen weiter. Ein Baustein, auf dem sie aufbauen, bekommt aber keine Sicherheitsupdates mehr." \
                    "Nichts. Nur der Hersteller kann das ändern. Das Update kommt dann automatisch."
            else
                SUMMARY+=("[--]      Flatpak: veraltete Bausteine vorhanden, aber kein Programm nutzt sie direkt als Grundlage")
            fi
        fi
    else
        SUMMARY+=("[--]      Flatpak (ist nicht installiert)")
    fi
    if command -v snap >/dev/null; then
        run_step "Snap-Pakete" cmd_snap fix_snap
    else
        SUMMARY+=("[--]      Snap (ist nicht installiert)")
    fi
}

# ===== 7. Nachkontrolle (Fälle 7.1-7.17) =====

orphan_info() {
    local -A cmds=()
    local p desc size group
    for p in $(LC_ALL=C pacman -Ql -- "$@" 2>/dev/null | awk '$2 ~ /\/bin\/[^\/]+$/ {print $1}' | sort -u); do
        cmds[$p]=1
    done
    LC_ALL=C pacman -Qi -- "$@" 2>/dev/null | awk -F' *: ' '
        /^Name/ {n = $2}
        /^Description/ {d = $2}
        /^Installed Size/ {split($2, a, " "); f = (a[2] == "KiB") ? 1024 : (a[2] == "MiB") ? 1048576 : (a[2] == "GiB") ? 1073741824 : 1; s = int(a[1] * f)}
        /^$/ && n != "" {print n "|" s "|" d; n = ""}
        END {if (n != "") print n "|" s "|" d}' |
        while IFS='|' read -r p size desc; do
            group="Bibliothek oder Daten (keine eigenen Befehle)"
            [[ -n ${cmds[$p]:-} ]] && group="bringt Befehle mit (wird evtl. direkt benutzt)"
            printf '%s|%s|%s|%s\n' "$p" "$group" "$size" "$desc"
        done
}

orphan_report() {
    local p group size desc
    ORPHAN_REPORT=$(mktemp "$LOG_DIR/.orphans.XXXXXX")
    {
        echo
        echo "=== Teil: Nicht mehr gebrauchte Pakete ==="
        cat <<EOF
Dieser Teil ist nur zum Nachschlagen, falls ich danach frage. Nenne in deiner ersten Antwort keine einzelnen Pakete und keine Befehle daraus.

Die folgenden Pakete wurden nur als Abhängigkeit installiert und werden laut pacman von keinem installierten Paket mehr gebraucht, auch nicht optional. Zusammen belegen sie $(human_size "$1"). Manche Pakete nutze ich vielleicht direkt oder über Programme, die pacman nicht kennt (z.B. Entwicklungsumgebungen oder eigene Skripte). Bauwerkzeuge installiert yay beim nächsten Bau eines AUR-Pakets von selbst wieder.

Wenn ich danach frage:
- Teile die Pakete in "kann weg" und "besser behalten" ein, jeweils mit einer kurzen Begründung.
- Frag mich zuerst, ob ich Pakete der Gruppe "bringt Befehle mit" selbst nutze.
- Gib mir danach einen einzigen Befehl zum Entfernen: sudo pacman -R paket1 paket2 ... (ohne -s, damit nichts unbemerkt mitentfernt wird).
- Gib mir zusätzlich den Befehl, mit dem ich alles zurückholen kann: sudo pacman -S --asdeps paket1 paket2 ...

Paket | Gruppe | Größe | Beschreibung
EOF
        while IFS='|' read -r p group size desc; do
            echo "$p | $group | $(human_size "$size") | $desc"
        done
    } >"$ORPHAN_REPORT"
}

check_packages() {
    local p days now line
    local -a orphans=() foreign=() gone=() stale=()

    mapfile -t orphans < <(pacman -Qdtq 2>/dev/null)
    ORPHANS=("${orphans[@]}")
    if ((${#orphans[@]})); then
        local info total
        info=$(orphan_info "${orphans[@]}")
        total=$(awk -F'|' '{s += $3} END {print s + 0}' <<<"$info")
        if ((total >= ORPHAN_MIN_BYTES)); then
            orphan_report "$total" <<<"$info"
        fi
        fact "$(plural ${#orphans[@]} "Ein altes Hilfspaket belegt" "${#orphans[@]} alte Hilfspakete belegen zusammen") $(human_size "$total")" \
            "Kein installiertes Paket braucht das noch. Es stört nicht und macht den Rechner nicht langsamer." \
            "Nichts. Aufräumen ist freiwillig und bringt nur etwas Speicherplatz."
        if ((total >= ORPHAN_MIN_BYTES)) && ! is_new "orphans"; then
            SUMMARY+=("[!]       $(plural ${#orphans[@]} "Ein Paket wird" "${#orphans[@]} Pakete werden") von keinem Programm mehr gebraucht (zusammen $(human_size "$total"), schon gemeldet)")
        else
            SUMMARY+=("[!]       $(plural ${#orphans[@]} "Ein Paket wird" "${#orphans[@]} Pakete werden") von keinem Programm mehr gebraucht (zusammen $(human_size "$total")):")
            while IFS= read -r line; do
                SUMMARY+=("          $line")
            done < <(fmt -w 70 <<<"${orphans[*]}")
            if ((total >= ORPHAN_MIN_BYTES)); then
                SUMMARY+=("          Handlungsempfehlung: Den UPDATE-BERICHT unten in einen KI-Chat kopieren. Die KI hilft zu entscheiden, was weg kann und was du besser behältst.")
            else
                SUMMARY+=("          Handlungsempfehlung: Liste prüfen. Was du nicht selbst nutzt, kannst du entfernen mit: sudo pacman -R paketname")
            fi
        fi
    fi

    mapfile -t foreign < <(pacman -Qmq 2>/dev/null)
    ((${#foreign[@]})) || return 0
    if ! aur_lookup "${foreign[@]}"; then
        SUMMARY+=("[!]       Prüfung der Fremdpakete übersprungen (AUR nicht erreichbar)")
        return 0
    fi
    now=$(date +%s)
    for p in "${foreign[@]}"; do
        if [[ -z ${AUR_VER[$p]:-} ]]; then
            gone+=("$p")
        elif [[ -n ${AUR_ORPHAN[$p]:-} ]]; then
            stale+=("$p (ohne Betreuer)")
        elif [[ -n ${AUR_OOD[$p]:-} ]]; then
            days=$(((now - AUR_OOD[$p]) / 86400))
            ((days >= STALE_DAYS)) && stale+=("$p (seit $days Tagen als veraltet markiert)")
        fi
    done
    local d
    local -a rest=()
    for p in "${gone[@]}"; do
        d=""
        for d in $(dep_names "$(pkg_field -Qi "$p" Provides)"); do
            [[ $d != "$p" ]] && LC_ALL=C pacman -Si -- "$d" >/dev/null 2>&1 && break
            d=""
        done
        if [[ -z $d ]]; then
            rest+=("$p")
            continue
        fi
        SUMMARY+=("[!]       $p bekommt keine Updates mehr - Nachfolger in den Paketquellen: $d")
        SUMMARY+=("          Handlungsempfehlung: Zum Nachfolger wechseln, zuerst: sudo pacman -S $d")
        SUMMARY+=("          Fragt pacman, ob $p entfernt werden soll, mit Ja antworten. Sonst danach: sudo pacman -R $p")
        SUMMARY+=("          NICHT 'pacman -Rs $p' verwenden - das kann wichtige Pakete mitentfernen, die $p nachgezogen hat.")
    done
    gone=("${rest[@]}")
    if ((${#gone[@]})); then
        SUMMARY+=("[!]       Bekommen keine Updates mehr (weder in Manjaro noch im AUR): ${gone[*]}")
        SUMMARY+=("          Handlungsempfehlung: Prüfen, ob du diese Programme noch brauchst. Nicht mehr benötigte entfernen mit: sudo pacman -R paketname")
        SUMMARY+=("          Was danach von nichts mehr gebraucht wird, erscheint beim nächsten Lauf in der Liste der nicht mehr gebrauchten Pakete.")
        local name
        local -a apps=() parts=()
        for p in "${gone[@]}"; do
            name=$(app_name "$p")
            if [[ -n $name ]]; then apps+=("$name (Paket $p)"); else parts+=("$p"); fi
        done
        ((${#apps[@]})) && fact "Programme aus dem Startmenü, die keine Updates mehr bekommen: $(printf '%s\n' "${apps[@]}" | paste -sd ',' | sed 's/,/, /g')" \
            "Sie funktionieren weiter. Neue Fehler und Sicherheitslücken darin werden aber nicht mehr behoben." \
            "Keine Eile. Wer möchte, klärt bei Gelegenheit, ob er sie noch braucht."
        ((${#parts[@]})) && fact "Hilfsbausteine im Hintergrund, die keine Updates mehr bekommen: ${parts[*]}" \
            "Das sind keine Programme, die man selbst öffnet. Neue Fehler und Sicherheitslücken darin werden nicht mehr behoben." \
            "Keine Eile. Auf Nachfrage kann man klären, ob sie noch gebraucht werden."
        SUMMARY+=("          Programme, die du weiter nutzt, beim Hersteller auf eine aktuelle Version prüfen.")
    fi
    if ((${#stale[@]})); then
        fact "Programme, um die sich gerade niemand kümmert: ${stale[*]}" \
            "Sie funktionieren weiter, bekommen aber verspätet oder gar keine Updates." \
            "Keine Eile. Bei Gelegenheit kann man nach einer Alternative suchen."
        SUMMARY+=("[!]       Im AUR nicht mehr gepflegt:")
        for p in "${stale[@]}"; do
            SUMMARY+=("          $p")
        done
        SUMMARY+=("          Handlungsempfehlung: Auf https://aur.archlinux.org nach dem Paket suchen und in den Kommentaren nach einer Alternative schauen.")
    fi
}

audit_packages() {
    local repo_ok=$1 output line rc invalid=0 fixes unused todo
    local -a findings=() details=() names=()
    local -i fixed=0
    if ! command -v arch-audit >/dev/null; then
        SUMMARY+=("[--]      Sicherheitsprüfung (arch-audit ist nicht installiert)")
        return 0
    fi

    info "Prüfe installierte Pakete auf bekannte Sicherheitslücken (arch-audit) ..."
    if output=$(LC_ALL=C timeout 30s arch-audit --color never --format '%n|%s|%t|%v' 2>/dev/null); then
        while IFS= read -r line; do
            [[ -z $line ]] && continue
            if [[ $line =~ ^([a-zA-Z0-9@._+-]+)\|(Critical|High|Medium|Low|Unknown)\ risk\|([^|]*)\|(.*)$ ]]; then
                case ${BASH_REMATCH[2]} in
                    Critical|High)
                        findings+=("${BASH_REMATCH[1]} (${BASH_REMATCH[2]})")
                        details+=("${BASH_REMATCH[1]} (${BASH_REMATCH[2]}, ${BASH_REMATCH[3]}, Korrektur: ${BASH_REMATCH[4]:-noch keine bekannt})")
                        names+=("${BASH_REMATCH[1]}")
                        [[ -n ${BASH_REMATCH[4]} ]] && fixed+=1 ;;
                esac
            else
                invalid=1
            fi
        done <<< "$output"
    else
        rc=$?
        SUMMARY+=("[!]       Sicherheitsprüfung (arch-audit) fehlgeschlagen (Exit-Code $rc)")
        return 0
    fi

    if ((invalid)); then
        SUMMARY+=("[!]       Sicherheitsprüfung (arch-audit): unerwartete Ausgabe, Ergebnis möglicherweise unvollständig")
    fi
    if ((${#findings[@]} == 0)); then
        ((invalid)) || SUMMARY+=("[OK]      Sicherheitsprüfung: keine hohen oder kritischen Befunde in den Arch-Linux-Daten")
        return 0
    fi

    fixes="Für $fixed davon nennt Arch Linux eine korrigierte Version."
    ((fixed)) || fixes="Für keine davon nennt Arch Linux bisher eine korrigierte Version."
    unused=$(comm -12 <(printf '%s\n' "${names[@]}" | sort -u) <(printf '%s\n' "${ORPHANS[@]}" | sort -u) | paste -sd ' ')
    todo="Nichts. Weiter regelmäßig aktualisieren, dann kommt die Korrektur automatisch."
    ((repo_ok)) || todo="Zuerst das gescheiterte System-Update beheben. Danach kommen verfügbare Korrekturen automatisch."
    [[ -n $unused ]] && todo+=" Davon braucht kein installiertes Paket mehr: $unused. Auf Nachfrage kann man klären, ob es weg kann."
    fact "Bekannte Sicherheitslücken in $(plural ${#findings[@]} "einem installierten Paket" "${#findings[@]} installierten Paketen"): $(printf '%s; ' "${details[@]}")" \
        "Das heißt nicht, dass der Rechner angegriffen wurde. $fixes" "$todo"
    SUMMARY+=("[!]       Sicherheitsprüfung: hohe oder kritische Befunde in den Arch-Linux-Daten")
    for line in "${findings[@]}"; do
        SUMMARY+=("          $line")
    done
    if ((repo_ok)); then
        SUMMARY+=("          Handlungsempfehlung: Starte das Update-Skript in ein paar Tagen erneut.")
        SUMMARY+=("          Manjaro testet die Korrektur möglicherweise noch, oder die Entwickler arbeiten noch daran.")
        SUMMARY+=("          Nutze die genannten Programme bis dahin nur, wenn du sie brauchst.")
    else
        SUMMARY+=("          Handlungsempfehlung: Behebe zuerst das fehlgeschlagene System-Update (siehe Update-Bericht unten).")
        SUMMARY+=("          Starte das Update-Skript danach erneut, damit verfügbare Sicherheitsupdates installiert werden.")
    fi
}

kernel_org_lts() {
    local json
    json=$(curl -fsS --proto '=https' --max-time 10 https://www.kernel.org/releases.json 2>/dev/null) || return 1
    awk '/"moniker":/ { m = ($0 ~ /"longterm"/) } /"version":/ { v=$2; gsub(/[",]/,"",v) } /"iseol":/ && m && /false/ { split(v,a,"."); if (a[2] != "") print a[1] "." a[2] }' <<<"$json" | sort -uV
}

kernel_notice() {
    cat <<EOF
===============================================================
  WICHTIGER KERNEL-HINWEIS - BITTE VORHER EIN FOTO MACHEN
===============================================================

Dein Kernel $1 ($2) bekommt keine Sicherheitsupdates mehr -
er ist "end-of-life". Er funktioniert noch, aber neue
Sicherheitslücken werden nicht mehr geschlossen.
Du solltest innerhalb der nächsten Wochen auf den neueren
Kernel $3 wechseln.

*** MACHE JETZT MIT DEINEM HANDY EIN FOTO VON DIESEM BLOCK, ***
*** BEVOR DU WEITERMACHST. ***

Was kann schiefgehen?
  Die Installation ist sicher, aber in seltenen Fällen gehen
  danach Grafik oder WLAN nicht mehr. Dein alter Kernel bleibt
  installiert und kann weiterhin gestartet werden.

NOTFALL - falls der Rechner nicht mehr richtig startet:
  1. Beim Einschalten mehrmals die ESC- oder Shift-Taste
     drücken, bis das Startmenü (GRUB) erscheint.
  2. "Advanced options for Manjaro" wählen.
  3. Dort den ALTEN Kernel wählen (kleinere Nummer).
  4. Nach dem Start den neuen Kernel entfernen:
     sudo mhwd-kernel -r $3

Manuell installieren kannst du den Kernel mit:
  sudo mhwd-kernel -i $3
===============================================================
EOF
}

remove_eol_kernels() {
    local running=$1 k
    shift
    local -a old=()
    ((REPO_OK)) || return 0
    for k in $(pacman -Qq 2>/dev/null | grep -xE 'linux[0-9]+'); do
        [[ $k == "$running" ]] && continue
        printf '%s\n' "$@" | grep -qx "$k" || old+=("$k")
    done
    for k in "${old[@]}"; do
        info "Entferne den alten Kernel $k - er bekommt keine Sicherheitsupdates mehr, der laufende Kernel $running ist aktuell ..."
        run_logged sudo mhwd-kernel -r "$k" < <(yes '')
        if pacman -Q -- "$k" >/dev/null 2>&1; then
            SUMMARY+=("[!]       Alter Kernel $k (keine Sicherheitsupdates mehr) konnte nicht entfernt werden")
            SUMMARY+=("          Handlungsempfehlung: Von Hand entfernen mit: sudo mhwd-kernel -r $k")
        else
            SUMMARY+=("[OK]      Alter Kernel ohne Sicherheitsupdates entfernt: $k")
        fi
    done
}

check_kernel_eol() {
    command -v mhwd-kernel >/dev/null || return 0

    local running_ver running_name target cand series ans line
    local -a avail=()
    running_ver=$(uname -r)
    [[ $running_ver == *-MANJARO && $running_ver != *-rt* ]] || return 0
    [[ $running_ver =~ ^([0-9]+)\.([0-9]+) ]] || return 0
    running_name="linux${BASH_REMATCH[1]}${BASH_REMATCH[2]}"

    mapfile -t avail < <(LC_ALL=C mhwd-kernel -l 2>/dev/null | tr -s '[:space:]' '\n' | grep -xE 'linux[0-9]+' | sort -u)
    ((${#avail[@]})) || return 0
    if printf '%s\n' "${avail[@]}" | grep -qx "$running_name"; then
        remove_eol_kernels "$running_name" "${avail[@]}"
        return 0
    fi

    target=""
    while IFS= read -r series; do
        cand="linux${series/./}"
        printf '%s\n' "${avail[@]}" | grep -qx "$cand" && { target=$cand; break; }
    done < <(kernel_org_lts | sort -rV)
    if [[ -z $target ]]; then
        warn "Dein Kernel $running_name ist end-of-life, aber der passende LTS-Kernel konnte nicht ermittelt werden (kernel.org nicht erreichbar)."
        SUMMARY+=("[!]       Kernel $running_name ist end-of-life (keine Sicherheitsupdates mehr)")
        SUMMARY+=("          Handlungsempfehlung: Das Update-Skript später erneut starten - dann wird der passende LTS-Kernel angeboten.")
        return 0
    fi

    if pacman -Q -- "$target" >/dev/null 2>&1; then
        warn "Dein Kernel $running_name ist end-of-life. Der neue Kernel $target ist schon installiert, läuft aber noch nicht."
        SUMMARY+=("[!]       Kernel $running_name ist end-of-life - der neue Kernel $target ist schon installiert")
        SUMMARY+=("          Handlungsempfehlung: Starte den Rechner neu, dann läuft automatisch $target.")
        REBOOT_WHY="der neue Kernel $target ist installiert, läuft aber noch nicht"
        REBOOT_HINTED=1
        return 0
    fi

    if ((REPO_OK == 0)); then
        warn "Dein Kernel $running_name ist end-of-life, aber das System-Update ist fehlgeschlagen."
        warn "Behebe zuerst den Update-Fehler (Update-Bericht unten) - der Kernel-Wechsel kommt danach."
        SUMMARY+=("[!]       Kernel $running_name ist end-of-life (keine Sicherheitsupdates mehr)")
        SUMMARY+=("          Handlungsempfehlung: Erst den Update-Fehler beheben, dann installieren mit: sudo mhwd-kernel -i $target")
        return 0
    fi

    kernel_notice "$running_ver" "$running_name" "$target" | tee -a "$LOG_FILE"
    echo
    warn "Wenn du das Foto gemacht hast und den neuen Kernel $target jetzt installieren willst,"
    warn "tippe genau ein: KERNEL UPDATE   (und drücke Enter)"
    warn "Jede andere Eingabe lässt alles, wie es ist."
    read -r -p "> " ans
    echo
    if [[ $ans != "KERNEL UPDATE" ]]; then
        info "Kernel-Wechsel übersprungen."
        SUMMARY+=("[!]       Kernel $running_name ist end-of-life (keine Sicherheitsupdates mehr) - Wechsel übersprungen")
        SUMMARY+=("          Handlungsempfehlung: Innerhalb der nächsten Wochen installieren mit: sudo mhwd-kernel -i $target")
        return 0
    fi

    info "Installiere den neuen Kernel $target ..."
    run_logged sudo mhwd-kernel -i "$target" < <(yes '')
    if pacman -Q -- "$target" >/dev/null 2>&1; then
        ok "Kernel $target installiert - er wird beim nächsten Start verwendet."
        SUMMARY+=("[OK]      Neuer Kernel installiert: $target - aktiv nach dem nächsten Neustart (Notfallschritte stehen in deinem Foto)")
        REBOOT_WHY="der neue Kernel $target wurde installiert"
        REBOOT_HINTED=1
        return 0
    fi
    err "Die Installation von $target ist fehlgeschlagen."
    SUMMARY+=("[FEHLER]  Kernel-Installation fehlgeschlagen: $target")
    FAILED=1
    {
        echo
        echo "--- Kernel-Installation ---"
        echo "Hinweis: Der Kernel $running_name ist end-of-life und bekommt keine Sicherheitsupdates mehr. Die Installation des neuen Kernels $target ist fehlgeschlagen. Manuell versuchen mit: sudo mhwd-kernel -i $target"
        echo "Letzte Ausgabe:"
        grep -v '^[[:space:]]*$' "$LAST_OUT" | tail -n 40
    } >>"$ERR_REPORT"
    return 0
}

# Ohne Kommentare, Leerzeilen und private Schlüsselblöcke
conf_lines() {
    sudo cat -- "$1" | sed -E -e '/BEGIN .*PRIVATE KEY/,/END .*PRIVATE KEY/{/BEGIN .*PRIVATE KEY/!d;s/.*/<privater Schlüssel entfernt>/}' -e '/^[[:space:]]*(#|$)/d'
}

pacnew_diff() {
    local f=$1 active=${1%.pacnew} d pkg
    case $active in
        /etc/passwd|/etc/shadow|/etc/group|/etc/gshadow)
            echo "Benutzerkonten-Datei: Inhalt aus Datenschutzgründen nicht angezeigt. Niemals durch die neue Fassung ersetzen."
            return ;;
    esac
    if [[ $f == *.pacsave ]]; then
        echo "Gesicherte Einstellung eines entfernten Pakets. Inhalt nicht angezeigt."
    elif ! sudo test -f "$active"; then
        echo "Die aktive Datei $active existiert nicht."
    elif [[ ! -r $active || ! -r $f ]]; then
        echo "Geschützte Datei, die nur der Administrator lesen darf. Inhalt aus Datenschutzgründen nicht angezeigt."
    else
        pkg=$(pacman -Qqo -- "$active" 2>/dev/null | head -n 1)
        [[ -n $pkg ]] && echo "Gehört zu: $pkg ($(pkg_field -Qi "$pkg" Description))"
        echo "Neue Fassung vom: $(sudo stat -c %y -- "$f" 2>/dev/null | cut -c1-10)"
        d=$(LC_ALL=C diff -U3 <(conf_lines "$active") <(conf_lines "$f") | tail -n +3 |
            sed -E 's/((pass(word|wort|wd|phrase)?|secret|token|psk|api_?key|private_?key|privkey|pre_?shared_?key)[a-z_-]*["'\'']?[[:space:]]*[:=][[:space:]]*).+/\1<entfernt>/I')
        if [[ -z $d ]]; then
            echo "Nur Kommentare oder Leerzeilen unterscheiden sich. Die neue Fassung bringt keine geänderte Einstellung."
            return
        fi
        head -n 150 <<<"$d"
        (($(wc -l <<<"$d") > 150)) && echo "... (gekürzt, nur die ersten 150 Zeilen)"
    fi
}

check_pacnew() {
    local f
    local -a files=() others=()
    mapfile -t files < <(sudo find /etc -xdev -type f \( -name '*.pacnew' -o -name '*.pacsave' \) 2>/dev/null | sort)
    for f in "${files[@]}"; do
        if [[ $f == /etc/pacman.d/mirrorlist.pacnew ]] && run_fix sudo rm -f -- "$f"; then
            SUMMARY+=("[OK]      Überflüssige Datei entfernt: $f (die Liste der Spiegelserver verwaltet Manjaro selbst)")
            continue
        fi
        others+=("$f")
    done
    ((${#others[@]})) || return 0

    local new=0
    fact "Für $(plural ${#others[@]} "eine Einstellungsdatei" "${#others[@]} Einstellungsdateien") gibt es eine neue oder gesicherte Fassung" \
        "Die bisherigen Einstellungen sind weiter aktiv und wurden nicht verändert." \
        "Nichts, solange alles funktioniert. Die neuen Fassungen nicht einfach übernehmen, sonst können eigene Einstellungen verloren gehen."
    for f in "${others[@]}"; do
        is_new "pacnew $(sudo stat -c %Y -- "$f" 2>/dev/null) $f" && new=1
    done
    if ((new)); then
        SUMMARY+=("[!]       $(plural ${#others[@]} "Eine Einstellungsdatei hat" "${#others[@]} Einstellungsdateien haben") eine neue Fassung (.pacnew/.pacsave):")
        for f in "${others[@]}"; do
            SUMMARY+=("          $f")
        done
        SUMMARY+=("          Handlungsempfehlung: Den UPDATE-BERICHT unten in einen KI-Chat kopieren. Vorher unbedingt die Datenschutz-Warnung beachten.")
    else
        SUMMARY+=("[!]       $(plural ${#others[@]} "Eine Einstellungsdatei hat" "${#others[@]} Einstellungsdateien haben") eine neue Fassung (.pacnew/.pacsave, schon gemeldet)")
    fi

    PACNEW_REPORT=$(mktemp "$LOG_DIR/.pacnew.XXXXXX")
    {
        echo
        echo "=== Teil: Einstellungsdateien (.pacnew/.pacsave) ==="
        cat <<'EOF'
Dieser Teil ist nur zum Nachschlagen, falls ich danach frage. Erwähne in deiner ersten Antwort keine einzelnen Dateien daraus.

Der Paketmanager pacman hat neue Fassungen von Einstellungsdateien mitgebracht (.pacnew). Weil meine bisherigen Dateien verändert wurden, hat er sie nicht überschrieben. Aktiv sind weiter meine bisherigen Dateien. .pacsave-Dateien sind gesicherte Einstellungen von entfernten Paketen.

So liest du die Unterschiede: Zeilen mit "-" stehen nur in meiner aktiven Datei, Zeilen mit "+" nur in der neuen Fassung. Kommentare und Leerzeilen sind weggelassen. Steht kein "gekürzt" dabei, sind alle nicht gezeigten Einstellungen gleich.

Wenn ich danach frage:
- Erkläre zuerst ohne Fachwörter, wofür die Datei da ist und was sich für mich ändern würde.
- Sag klar, ob ich meine Einstellungen behalten soll. Im Zweifel bleiben sie, wie sie sind.
- Meine eigenen Einstellungen müssen erhalten bleiben. Lass mich vor jeder Änderung eine Sicherungskopie anlegen.
- Warne mich deutlich, wenn ein Schritt verhindern kann, dass mein Rechner startet.
- /etc/passwd, /etc/shadow, /etc/group und /etc/gshadow enthalten meine Benutzerkonten. Sie dürfen niemals durch die neue Fassung ersetzt werden.
EOF
        echo
        echo "Betroffene Dateien:"
        for f in "${others[@]}"; do
            echo
            echo "--- $f ---"
            pacnew_diff "$f"
        done
    } >"$PACNEW_REPORT"
}

cache_bytes() {
    du -sb -- "$@" 2>/dev/null | awk '{s += $1} END {print s + 0}'
}

human_size() {
    numfmt --to=iec --suffix=B "$1" 2>/dev/null || echo "$1 Bytes"
}

yay_old_sources() {
    local dir=$1 s f n
    local -A keep=()
    git -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0
    while IFS= read -r s; do
        s=${s#*= }
        if [[ $s == *::* ]]; then f=${s%%::*}; else f=${s##*/}; fi
        keep[$f]=1
    done < <(grep -E '^[[:space:]]*source(_[a-z0-9_]+)? = ' "$dir.SRCINFO")
    while IFS= read -r f; do
        keep[$f]=1
    done < <(git -C "$dir" ls-files 2>/dev/null)
    keep[PKGBUILD]=1
    for f in "$dir"*; do
        n=${f##*/}
        [[ -f $f && $n != *.pkg.tar.* && -z ${keep[$n]:-} ]] && echo "$f"
    done
}

clean_caches() {
    ((REPO_OK)) || return 0
    local yay_dir=${XDG_CACHE_HOME:-$HOME/.cache}/yay dir p keep before after
    local -a dirs=() old=()
    mapfile -t dirs < <(pacman-conf CacheDir 2>/dev/null)
    [[ -d $yay_dir ]] && dirs+=("$yay_dir")
    before=$(cache_bytes "${dirs[@]}")

    info "Räume den Paket-Cache auf ..."
    if command -v paccache >/dev/null; then
        run_fix sudo paccache -rk2 && run_fix sudo paccache -ruk0
    else
        run_fix "${PAC[@]}" -Sc --noconfirm
    fi

    if [[ -d $yay_dir ]]; then
        for dir in "$yay_dir"/*/; do
            [[ -f $dir.SRCINFO ]] || continue
            keep=0
            for p in $(sed -n 's/^[[:space:]]*pkgname = //p' "$dir.SRCINFO"); do
                pacman -Q -- "$p" >/dev/null 2>&1 && { keep=1; break; }
            done
            if ((keep)); then
                command -v paccache >/dev/null && run_fix paccache -q -rk1 -c "$dir"
                mapfile -t old < <(yay_old_sources "$dir")
                ((${#old[@]})) && run_fix rm -f -- "${old[@]}"
            else
                run_fix rm -rf -- "$dir"
            fi
        done
    fi

    after=$(cache_bytes "${dirs[@]}")
    ((before > after)) && SUMMARY+=("[OK]      Paket-Cache aufgeräumt: $(human_size $((before - after))) frei")
    return 0
}

check_reboot() {
    local p reason list
    local -a reasons=()
    ((REBOOT_HINTED)) && return 0
    [[ -d $MODULES_DIR/$(uname -r) ]] || reasons+=("Kernel")
    if [[ $PACLOG_START =~ ^[0-9]+$ ]]; then
        while IFS= read -r p; do
            case $p in
                systemd) reason="systemd" ;;
                glibc) reason="glibc" ;;
                linux-firmware*) reason="Firmware" ;;
                intel-ucode|amd-ucode) reason="Prozessor-Microcode" ;;
                mhwd-nvidia*|nvidia-driver-assistant) continue ;;
                *nvidia*) reason="NVIDIA-Grafiktreiber" ;;
                *) continue ;;
            esac
            [[ " ${reasons[*]} " == *" $reason "* ]] || reasons+=("$reason")
        done < <(tail -n +"$((PACLOG_START + 1))" "$PACMAN_LOG" 2>/dev/null | sed -nE 's/.*\[ALPM\] (upgraded|installed|reinstalled) ([^ ]+) .*/\2/p')
    fi
    ((${#reasons[@]})) || return 0
    list=$(printf '%s, ' "${reasons[@]}")
    REBOOT_WHY="aktualisiert wurden: ${list%, }"
    SUMMARY+=("[!]       Bitte den Rechner neu starten - aktualisiert wurden: ${list%, }")
    SUMMARY+=("          Handlungsempfehlung: Bis zum Neustart können z.B. USB-Geräte, WLAN oder Grafikprogramme Probleme machen.")
}

check_smart() {
    local name type tran dev rc
    if ! command -v smartctl >/dev/null; then
        SUMMARY+=("[--]      Festplatten-Gesundheit (smartctl ist nicht installiert)")
        return 0
    fi
    info "Prüfe die Gesundheit der Festplatten (SMART) ..."
    while read -r name type tran; do
        [[ $type == disk && $tran != usb && $name != zram* ]] || continue
        dev=/dev/$name
        LC_ALL=C sudo smartctl -H -n standby "$dev" >>"$LOG_FILE" 2>&1
        rc=$?
        if ((rc & 8)); then
            err "Die Festplatte $dev meldet einen drohenden Defekt - SOFORT alle wichtigen Daten sichern!"
            SUMMARY+=("[FEHLER]  Festplatte $dev meldet einen drohenden Defekt (SMART)")
            SUMMARY+=("          Handlungsempfehlung: SOFORT alle wichtigen Daten auf ein anderes Laufwerk sichern und die Festplatte austauschen.")
            FAILED=1
            {
                echo
                echo "--- Festplatten-Gesundheit $dev ---"
                echo "Hinweis: Die Selbstdiagnose (SMART) der Festplatte meldet einen drohenden Defekt. Seriennummer und Gerätekennungen wurden entfernt."
                echo "SMART-Details:"
                LC_ALL=C sudo smartctl -a "$dev" 2>&1 |
                    sed -E 's/^((Serial Number|LU WWN Device Id|[^:]*EUI-64|[^:]*NGUID):[[:space:]]*).*/\1<entfernt>/' |
                    head -n 80
            } >>"$ERR_REPORT"
        elif ((rc & 3)); then
            SUMMARY+=("[--]      Festplatten-Gesundheit: $dev nicht abfragbar (z.B. im Ruhezustand oder ohne SMART)")
        fi
    done < <(lsblk -dnr -o NAME,TYPE,TRAN 2>/dev/null)
    return 0
}

same_disk() {
    [[ -d $1 && $(df --output=source -- "$1" 2>/dev/null | tail -n 1) == $(df --output=source / 2>/dev/null | tail -n 1) ]]
}

# Nur Größen, nie Dateinamen. Löscht nichts.
disk_usage() {
    local name dir kb
    while IFS='|' read -r name dir; do
        same_disk "$dir" && [[ $dir != "$HOME" || $name == Persönlicher* ]] || continue
        kb=$(timeout 60 sudo -n du -skx -- "$dir" 2>/dev/null | awk '{print $1}')
        [[ $kb =~ ^[0-9]+$ ]] && ((kb >= 102400)) && printf '%s|%s: %s\n' "$kb" "$name" "$(human_size $((kb * 1024)))"
    done < <(
        echo "Papierkorb|${XDG_DATA_HOME:-$HOME/.local/share}/Trash"
        echo "Downloads|$(xdg-user-dir DOWNLOAD 2>/dev/null)"
        echo "Videos|$(xdg-user-dir VIDEOS 2>/dev/null)"
        echo "Bilder|$(xdg-user-dir PICTURES 2>/dev/null)"
        echo "Zwischenspeicher der Programme|${XDG_CACHE_HOME:-$HOME/.cache}"
        echo "Daten der Flatpak-Programme|$HOME/.var/app"
        echo "Flatpak-Programme|/var/lib/flatpak"
        echo "Systemprotokolle|/var/log/journal"
        echo "Persönlicher Ordner insgesamt|$HOME"
    ) | sort -t '|' -k1,1rn | cut -d '|' -f 2-
}

check_disk() {
    local avail size free usage note="" urgent=0 tip="den Papierkorb leeren und den Ordner Downloads durchsehen"
    read -r avail size < <(df --output=avail,size -k / 2>/dev/null | tail -n 1)
    [[ $avail =~ ^[0-9]+$ && $size =~ ^[1-9][0-9]*$ ]] || return 0
    ((avail < MIN_FREE_KB || (avail < DISK_URGENT_KB && avail * 100 < size * DISK_URGENT_PCT))) && urgent=1
    ((urgent || (avail < DISK_HINT_KB && avail * 100 < size * DISK_HINT_PCT))) || return 0
    free=$(human_size $((avail * 1024)))
    info "Der Speicherplatz wird knapp ($free frei) - messe, was viel Platz belegt (kann etwas dauern) ..."
    usage=$(disk_usage | paste -sd ';' | sed 's/;/; /g')
    : "${usage:=nicht messbar}"
    [[ $(findmnt -no FSTYPE / 2>/dev/null) == btrfs ]] &&
        note=" Gibt es Schnappschüsse, wird gelöschter Platz eventuell erst frei, wenn alte Schnappschüsse ersetzt sind."
    same_disk "$HOME" || tip="mit dem Update-Bericht Hilfe holen. Papierkorb und Downloads liegen auf einer anderen Partition, dort zu löschen schafft hier keinen Platz"
    if ((urgent)); then
        err "Die Festplatte ist fast voll: nur noch $free frei."
        SUMMARY+=("[FEHLER]  Die Festplatte ist fast voll: nur noch $free frei")
        SUMMARY+=("          Handlungsempfehlung: Bald $tip. Sonst können Updates und Programme scheitern.")
        SUMMARY+=("          Das belegt viel Platz: $usage")
        FAILED=1
        {
            echo
            echo "--- Festplatte fast voll ---"
            echo "Hinweis: Auf der Systempartition sind nur noch $free von $(human_size $((size * 1024))) frei. Läuft sie ganz voll, können Updates und Programme scheitern.$note Empfehlung: $tip."
            echo "Gemessene Größen (die Bereiche überschneiden sich teilweise): $usage"
        } >>"$ERR_REPORT"
        return 0
    fi
    is_new "disk-low"
    SUMMARY+=("[!]       Der Speicherplatz wird knapp: noch $free frei")
    SUMMARY+=("          Handlungsempfehlung: Bei Gelegenheit $tip.")
    SUMMARY+=("          Das belegt viel Platz: $usage")
    fact "Der Speicherplatz wird langsam knapp: noch $free frei" \
        "Der Rechner funktioniert normal. Wird die Festplatte ganz voll, können Updates und Programme scheitern." \
        "Bei Gelegenheit $tip. Gemessene Größen (teilweise überschneidend): $usage.$note"
}

phase_check() {
    check_smart
    check_packages
    check_pacnew
    audit_packages "$REPO_OK"
    ((HOOKS_FAILED)) || check_kernel_eol
    clean_caches
    check_disk
    check_reboot
}

# ===== 8. Abschluss =====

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
    command -v snap >/dev/null && echo "snap:     $(pacman -Q snapd 2>/dev/null || echo "Version unbekannt")"
    echo "Datum:    $(date '+%Y-%m-%d %H:%M')"
}

# Entschärft Sonderzeichen für die Suche mit sed und grep
re_escape() { sed 's/[][\\.*^$|(){}?+]/\\&/g' <<<"$1"; }

# Namen, die auch Pakete, Ordner oder Befehle sind, würden den Bericht zerstören
generic_name() {
    [[ ${1,,} =~ ^(manjaro|linux|arch|archlinux|localhost|root|user|admin|bin|boot|dev|etc|home|lib|mnt|opt|proc|run|srv|sys|tmp|usr|var|pacman|yay|flatpak|snap|system|update|desktop|kernel|stable)$ ]] ||
        pacman -Qq -- "${1,,}" >/dev/null 2>&1
}

anonymize() {
    local host user
    host=$(cat /etc/hostname 2>/dev/null)
    user=$(id -un 2>/dev/null)
    local -a expr=(
        -e 's/\x1b\[[0-9;]*[A-Za-z]//g'
        -e "s|$(re_escape "$HOME")|~|g"
        -e 's/[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}/<entfernt>/g'
        -e 's/(UUID="?|by-(part)?uuid\/)[0-9a-fA-F]+(-[0-9a-fA-F]+)*/\1<entfernt>/g'
    )
    [[ -n $host ]] && ! generic_name "$host" && expr+=(-e "s|\\b$(re_escape "$host")\\b|<rechnername>|gI")
    [[ -n $user ]] && ! generic_name "$user" && expr+=(-e "s|\\b$(re_escape "$user")\\b|<benutzername>|gI")
    sed -E "${expr[@]}"
}

explain_error() {
    has 'exists in filesystem' &&
        echo "Hinweis: Dateikonflikt - eine Datei gehört bereits zu einem anderen Paket oder wurde von Hand angelegt. Wird bewusst NICHT automatisch überschrieben, weil das Systemdateien beschädigen kann."
    has 'are in conflict|conflicting dependencies|conflicting files' &&
        echo "Hinweis: Paketkonflikt - bitte 'sudo pacman -Syu' von Hand ausführen und die Rückfragen beantworten."
    has 'could not satisfy dependencies|unable to satisfy dependency|breaks dependency' &&
        echo "Hinweis: Abhängigkeitsproblem - oft verursacht durch ein veraltetes AUR-Paket. Eigene AUR-Pakete anzeigen mit: pacman -Qm"
    if has 'breaks dependency|unable to satisfy dependency'; then
        local h
        for h in "${DEP_HINTS[@]}"; do
            echo "Hinweis: $h"
        done
    fi
    has 'failure occurred in|error making|failed to build' &&
        echo "Hinweis: Ein AUR-Paket ließ sich nicht bauen. Die Kommentare zum Paket auf https://aur.archlinux.org helfen oft weiter."
    has 'requires rustc|rustc .* is not supported' &&
        echo "Hinweis: Das Paket braucht einen neueren Rust-Compiler (rustc), als installiert ist. Kommt Rust aus dem Manjaro-Paket 'rust', erledigt sich das meist von selbst, sobald Manjaro es aktualisiert. Wird Rust über rustup verwaltet, hilft: rustup update stable"
    has 'lock database|paketdatenbank gesperrt' &&
        echo "Hinweis: Die Paketdatenbank ist gesperrt. Alle Paketprogramme schließen und das Skript erneut starten."
    has 'failed retrieving file|could not resolve host|failed to synchronize|no internet' &&
        echo "Hinweis: Netzwerk- oder Spiegelserverproblem - Internetverbindung prüfen und später erneut versuchen."
    has 'signature from .* is (unknown trust|invalid|marginal trust)|is unknown trust|invalid or corrupted package \(pgp signature\)|unknown public key|required key missing from keyring|keyring is not writable' &&
        echo "Hinweis: Problem mit Signatur-Schlüsseln."
    has 'no space left|not enough free disk space' &&
        echo "Hinweis: Zu wenig Speicherplatz auf der Festplatte."
    has 'cannot communicate with server|snapd.*unavailable' &&
        echo "Hinweis: Der Snap-Dienst (snapd) läuft nicht. Status prüfen mit: systemctl status snapd"
    return 0
}

result_kind() {
    if ((DONE == 0 || REPO_OK == 0 || HOOKS_FAILED)); then
        echo fehlgeschlagen
    elif ((FAILED)); then
        echo fehler
    else
        echo erfolgreich
    fi
}

report_facts() {
    local line urgent=0 disk
    case $(result_kind) in
        erfolgreich) echo "Ergebnis: ERFOLGREICH. Alle Updates wurden ohne Fehler installiert." ;;
        fehler) echo "Ergebnis: MIT FEHLERN. Das System selbst ist aktuell, aber etwas anderes hat nicht geklappt." ;;
        *) echo "Ergebnis: FEHLGESCHLAGEN. Das Update ist nicht vollständig oder ein wichtiger Schritt danach ist gescheitert." ;;
    esac
    if ((HOOKS_FAILED)); then
        echo "Neustart: NEIN, noch nicht neu starten. Erst muss der Fehler behoben sein, sonst startet der Rechner eventuell nicht mehr."
    elif ((DONE == 0)); then
        echo "Neustart: nicht geprüft, weil das Skript vorher abgebrochen wurde."
    elif ((REPO_OK == 0)); then
        echo "Neustart: noch nicht. Erst den Fehler beim System-Update klären."
    elif [[ -n $REBOOT_WHY ]]; then
        echo "Neustart: empfohlen, Grund: $REBOOT_WHY."
    else
        echo "Neustart: nicht nötig. Es wartet kein neuer Kernel."
    fi
    disk=$(df -h --output=avail,size / 2>/dev/null | awk 'NR == 2 {print $1 " von " $2}')
    echo "Freier Speicherplatz: ${disk:-unbekannt}"
    echo
    echo "JETZT KÜMMERN:"
    for line in "${SUMMARY[@]}"; do
        [[ $line == "[FEHLER]"* ]] && { echo "- ${line#"[FEHLER]  "}"; urgent=1; }
    done
    [[ -n $ABORTED ]] && { echo "- $ABORTED"; urgent=1; }
    ((urgent)) || { ((FAILED)) && echo "- siehe Fehlerdetails" || echo "- nichts"; }
    echo
    echo "HAT ZEIT (kein Grund zur Sorge):"
    if ((${#FACTS[@]})); then printf '%s\n' "${FACTS[@]}"; else echo "- nichts"; fi
}

ai_prompt() {
    cat <<'EOF'
Hallo! Mein Manjaro-Rechner wurde gerade mit einem Update-Skript aktualisiert. Ich habe keine Linux-Kenntnisse. Bitte übersetze mir das Ergebnis in einfache, ehrliche und ruhige Worte.

Das Skript hat alles schon geprüft und bewertet. Die Bewertung steht unter "Feste Tatsachen". Übernimm sie. Mach nichts dringender und nichts harmloser, als es dort steht.

SO SCHREIBST DU
- Schreib kurze Sätze, wie für jemanden, der nur im Internet surft und E-Mails liest.
- Nenne in der ersten Antwort keine Dateinamen, Ordner, technischen Paketnamen, Abkürzungen oder Fachwörter. Namen von Programmen, die ich selbst öffne, sind erlaubt.
- Sag immer zuerst, was etwas für mich bedeutet. Dann sag, ob ich etwas tun muss.
- Verunsichere mich nicht mit Dingen, um die ich mich nicht kümmern muss.

NICHT RATEN
- Sag nur, was im Bericht steht oder was du sicher weißt. Erfinde keine Gründe und keine Folgen.
- Fehlt dir etwas, sag offen: "Das steht nicht im Bericht." Frag mich dann oder gib mir einen Befehl, der nur etwas anzeigt.

DEINE ERSTE ANTWORT (höchstens 200 Wörter, genau diese Überschriften)
1. "Wie geht es meinem Rechner?" - ein bis zwei Sätze, passend zum Ergebnis.
2. "Muss ich neu starten?" - ja oder nein, mit dem Grund aus dem Bericht.
3. "Was muss ich jetzt tun?" - nur das, was unter JETZT KÜMMERN steht. Steht dort "nichts", schreib: "Nichts. Du kannst deinen Rechner ganz normal benutzen." Steht dort etwas, nenne das Wichtigste und nur den ersten Schritt.
4. "Gut zu wissen" - zu jedem Thema unter HAT ZEIT ein bis zwei einfache Sätze: was es ist und dass ich mich nicht darum kümmern muss. Steht dort "Programme aus dem Startmenü", nenne sie beim Namen. Keine Befehle, keine Aufgaben. Gibt es keine Themen, lass diesen Punkt weg.
5. Ohne Überschrift, wörtlich als letzter Satz: "Du kannst jederzeit nachfragen, wenn dich ein Thema interessiert."

BEISPIEL
Schlecht: "/etc/default/grub.pacnew enthält Boot-Parameter, die neuen Vorgaben würden sie verlieren. Bitte prüfen."
Gut: "Für einige Programme gibt es Vorschläge für neue Einstellungen. Deine bisherigen Einstellungen funktionieren weiter. Du musst nichts tun."

WENN ICH NACHFRAGE ODER WIR EINEN FEHLER BEHEBEN
- Immer nur ein Schritt pro Antwort. Warte dann auf meine Rückmeldung.
- Sag vor jedem Befehl in einem einfachen Satz, was er macht und ob er etwas verändert.
- Gib Befehle einzeln zum Kopieren an, ohne Kommentarzeichen (#). Sag mir, wie ich das Terminal öffne und was ich dir danach zurückschicken soll.
- Verändert ein Befehl etwas, sag mir vorher, wie ich es rückgängig mache. Warne mich deutlich vor Risiken.
- Empfiehl keine Teil-Updates wie "pacman -Sy paketname". Manjaro bekommt Pakete später als Arch Linux.

NUR WENN ICH SELBST NACH DEM ENTFERNEN FRAGE
Schlage mir nie von dir aus vor, etwas zu entfernen.
Einzige Ausnahme: Der Bericht sagt, dass der Speicherplatz knapp oder die Festplatte fast voll ist. Dann darfst du vorschlagen, den Papierkorb zu leeren und eigene Downloads durchzusehen, außer der Bericht sagt, dass sie auf einer anderen Partition liegen. Sag dazu, dass geleerte Dateien endgültig weg sind. Persönliche Dateien wähle nur ich selbst aus.
Frage ich nach dem Entfernen, gilt:
- Frag mich zuerst, ob ich das Programm oder etwas, das es braucht, noch nutze. pacman kennt nur Programme, die es selbst installiert hat.
- Zeig mir zuerst mit einem Befehl, der nichts verändert, was alles entfernt würde.
- Entferne Pakete nur mit "sudo pacman -R", nie mit -Rs, -Rns, -Rc oder -Rdd.
- Sag mir vor dem Entfernen, wie ich es zurückhole. Bist du nicht sicher, ob das geht, sag es offen.
- Persönliche Ordner und Einstellungen gehören in den Papierkorb (gio trash), nie sofort löschen. Prüfe vorher mit mir, ob ein anderes Programm sie auch nutzt.

=== Feste Tatsachen (vom Skript geprüft) ===
EOF
}

ai_report() {
    report_facts
    echo
    echo "=== Technische Einzelheiten (nur für dich, nicht vorlesen) ==="
    system_info
    if ((${#SUMMARY[@]})); then
        echo
        echo "Zusammenfassung des Skripts. [OK] = geklappt, [!] = Hinweis, [FEHLER] = Fehler, [--] = übersprungen. Steht ein wichtiger [!]-Hinweis nicht unter HAT ZEIT, nenne ihn unter \"Gut zu wissen\" mit seiner Handlungsempfehlung in einfachen Worten:"
        printf '%s\n' "${SUMMARY[@]}"
    fi
    if [[ -s $ERR_REPORT ]]; then
        echo
        echo "=== Fehlerdetails ==="
        cat "$ERR_REPORT"
    fi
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

offer_copy() {
    local name=$1 text=$2 ans
    local -a clip=()
    case $(clip_kind) in
        x11)     command -v xclip >/dev/null && clip=(xclip -selection clipboard) ;;
        wayland) command -v wl-copy >/dev/null && clip=(wl-copy) ;;
    esac
    echo
    if ((${#clip[@]} == 0)); then
        info "Den $name oben mit der Maus markieren und mit Strg+Umschalt+C kopieren."
        return 0
    fi
    read -r -p "$name in die Zwischenablage kopieren? [J/n] " ans || return 0
    [[ -z $ans || $ans =~ ^([JjYy]|[Jj][Aa])$ ]] || return 0
    if printf '%s\n' "$text" | setsid "${clip[@]}" >/dev/null 2>&1; then
        ok "$name liegt in der Zwischenablage - im KI-Chat mit Strg+V einfügen."
    else
        warn "Kopieren fehlgeschlagen - den Bericht oben mit der Maus markieren und Strg+Umschalt+C drücken."
    fi
}

finish() {
    local rc=$? line color="" hints=0 show=0 base report=""
    stop_keepalive
    [[ -n $LOG_FILE ]] && printf 'Gesamtdauer: %d s\n' "$SECONDS" >>"$LOG_FILE"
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
        FAILED=1
        [[ -n $ABORTED && ! -s $ERR_REPORT ]] || show=1
    elif ((MAINT_NEW)); then
        show=1
    fi
    if ((show)); then
        base=$(ai_prompt; ai_report | anonymize)
        ((FAILED)) && [[ -n $LOG_FILE ]] && printf '%s\n' "$base" >>"$LOG_FILE"
        report=$base
        [[ -s $PACNEW_REPORT ]] && report+=$'\n'$(anonymize <"$PACNEW_REPORT")
        [[ -s $ORPHAN_REPORT ]] && report+=$'\n'$(anonymize <"$ORPHAN_REPORT")
        [[ -s $PACNEW_REPORT ]] && printf '%s\n' "${C_RED}ACHTUNG DATENSCHUTZ: Der folgende Text enthält Inhalte deiner Einstellungsdateien. Bitte vor dem Absenden vollständig durchlesen und alles löschen, was wie ein Passwort, ein Schlüssel oder ein privater Name aussieht.${C_OFF}"
        printf '%s\n' "${C_YELLOW}===== UPDATE-BERICHT ANFANG =====${C_OFF}" "$report" "${C_YELLOW}===== UPDATE-BERICHT ENDE =====${C_OFF}"
        echo
        warn "Datenschutz: Persönlicher Ordnerpfad, Benutzername, Rechnername und Geräte-Kennungen wurden im Bericht ersetzt. Bitte trotzdem kurz durchlesen."
    fi
    ((DONE)) && printf '%s\n' "${MAINT_NOW[@]}" >"$LOG_DIR/gemeldet"
    rm -f -- ${PACNEW_REPORT:+"$PACNEW_REPORT"} ${ORPHAN_REPORT:+"$ORPHAN_REPORT"} ${LAST_OUT:+"$LAST_OUT"} ${ERR_REPORT:+"$ERR_REPORT"}
    trap 'echo; exit "$FAILED"' INT TERM
    [[ -n $LOG_FILE ]] && echo "    Protokoll: $LOG_FILE"
    echo
    if [[ $(result_kind) == fehlgeschlagen ]]; then
        banner "$C_BG_FAIL" "UPDATE FEHLGESCHLAGEN"
        ((HOOKS_FAILED)) && printf '%s%s%s\n' "$C_RED" "  Den Rechner NOCH NICHT neu starten! Erst das Problem beheben." "$C_OFF"
    elif ((FAILED)); then
        banner "$C_BG_WARN" "UPDATE MIT FEHLERN"
        printf '%s\n' "  Das System ist aktuell, aber etwas anderes hat nicht geklappt."
    else
        banner "$C_BG_OK" "UPDATE ERFOLGREICH"
        ((show)) && printf '%s\n' "  Du musst jetzt nichts tun. Es gibt Neuigkeiten - der Bericht oben erklärt sie, wenn du magst."
        ((hints)) && printf '%s%s%s\n' "$C_YELLOW" "  Gelbe Hinweise mit [!] stehen in der Zusammenfassung." "$C_OFF"
    fi
    [[ -n $ABORTED ]] && printf '  %s\n' "$ABORTED"
    if [[ -t 0 ]]; then
        [[ -n $report ]] && offer_copy "Update-Bericht" "$report"
        echo
        read -r -p "Drücke [Enter], um das Fenster zu schließen ..." _
    fi
}

# ===== Hauptablauf =====

main() {
    timed "1. Start" phase_start "$@"
    timed "2. Vorab-Prüfungen" phase_precheck
    timed "3. System-Update" phase_system
    timed "4. Werkzeuge" phase_tools
    timed "5. AUR-Update" phase_aur
    timed "6. Flatpak und Snap" phase_flatpak
    timed "7. Nachkontrolle" phase_check
    DONE=1
    exit "$FAILED"
}

main "$@"
