#!/usr/bin/env bash
# hostname-manager.sh
# Versión: 2.1
# Autor: Rodrigo47363
# Descripción: Script bilingüe (ES/EN) para guardar hostname, cambiarlo y restaurarlo.
# Requiere: sudo

set -euo pipefail
IFS=$'\n\t'

BACKUP_DIR="$HOME/.hostname_manager"
BACKUP_FILE="$BACKUP_DIR/hostname.backup"
HOSTS_BACKUP="$BACKUP_DIR/hosts.backup"
TMP_HOSTS="/tmp/hosts.$RANDOM"
LANG=""

# Colors / UI
CSI='\033['
RESET="${CSI}0m"
BOLD="${CSI}1m"
GREEN="${CSI}32m"
YELLOW="${CSI}33m"
RED="${CSI}31m"
CYAN="${CSI}36m"
MAG="${CSI}35m"

# Mensajes
declare -A MSG
MSG[select_lang_es]="Selecciona idioma / Select language:\n1) Español\n2) English\nElige [1-2]: "
MSG[need_root_es]="Este script necesita privilegios de root. Ejecútalo con sudo."
MSG[info_backup_es]="Hostname actual guardado en: "
MSG[info_hosts_es]="Copia de /etc/hosts guardada en: "
MSG[warn_no_backup_es]="No se encontró backup de /etc/hosts"
MSG[menu_title_es]="Hostname Manager — Estético"
MSG[menu_options_es]="1) Guardar hostname actual (backup)
2) Mostrar estado actual
3) Cambiar hostname del sistema (y /etc/hosts)
4) Configurar hostname DHCP para una conexión NM
5) Restaurar hostname guardado (revert)
6) Mostrar conexiones NetworkManager activas
7) Abrir /etc/hosts en editor (nano)
8) Salir"
MSG[prompt_option_es]="Elige una opción [1-8]: "
MSG[exit_es]="Saliendo. ¡Cuida tu privacidad!"
MSG[enter_continue_es]="Pulsa Enter para continuar..."

MSG[select_lang_en]="Select language / Selecciona idioma:\n1) Español\n2) English\nChoose [1-2]: "
MSG[need_root_en]="This script requires root privileges. Run it with sudo."
MSG[info_backup_en]="Current hostname saved in: "
MSG[info_hosts_en]="Backup of /etc/hosts saved in: "
MSG[warn_no_backup_en]="No /etc/hosts backup found"
MSG[menu_title_en]="Hostname Manager — Aesthetic"
MSG[menu_options_en]="1) Save current hostname (backup)
2) Show current status
3) Change system hostname (and /etc/hosts)
4) Set DHCP hostname for a NM connection
5) Restore saved hostname (revert)
6) Show active NetworkManager connections
7) Open /etc/hosts in editor (nano)
8) Exit"
MSG[prompt_option_en]="Choose an option [1-8]: "
MSG[exit_en]="Exiting. Take care of your privacy!"
MSG[enter_continue_en]="Press Enter to continue..."

# Helpers
info()   { printf "${GREEN}[INFO]${RESET} %s\n" "$*"; }
warn()   { printf "${YELLOW}[WARN]${RESET} %s\n" "$*"; }
err()    { printf "${RED}[ERROR]${RESET} %s\n" "$*"; }
prompt() { printf "${CYAN}>${RESET} %s" "$*"; }

require_root() {
  if [[ "$EUID" -ne 0 ]]; then
    if [[ "$LANG" == "EN" ]]; then
      err "${MSG[need_root_en]}"
    else
      err "${MSG[need_root_es]}"
    fi
    exit 1
  fi
}

ensure_backup_dir() {
  mkdir -p "$BACKUP_DIR"
  chmod 700 "$BACKUP_DIR"
}

save_current_hostname() {
  local current
  current="$(hostnamectl --static)"
  echo "$current" > "$BACKUP_FILE"
  if [[ "$LANG" == "EN" ]]; then
    info "${MSG[info_backup_en]}$BACKUP_FILE -> '$current'"
  else
    info "${MSG[info_backup_es]}$BACKUP_FILE -> '$current'"
  fi
}

save_hosts_file() {
  cp /etc/hosts "$HOSTS_BACKUP"
  if [[ "$LANG" == "EN" ]]; then
    info "${MSG[info_hosts_en]}$HOSTS_BACKUP"
  else
    info "${MSG[info_hosts_es]}$HOSTS_BACKUP"
  fi
}

set_system_hostname() {
  local new="$1"
  info "Changing hostname to: $new"
  hostnamectl set-hostname "$new"
  cp /etc/hosts "$TMP_HOSTS"
  if grep -qE '^127\.0\.1\.1' "$TMP_HOSTS"; then
    sed -i "s/^127\.0\.1\.1.*/127.0.1.1\t$new/" "$TMP_HOSTS"
  else
    echo -e "127.0.1.1\t$new" >> "$TMP_HOSTS"
  fi
  cp /etc/hosts "$HOSTS_BACKUP"
  mv "$TMP_HOSTS" /etc/hosts
  info "/etc/hosts updated with 127.0.1.1 -> $new"
}

revert_hostname() {
  if [[ ! -f "$BACKUP_FILE" ]]; then
    warn "No backup found"
    return 1
  fi
  local original
  original="$(cat "$BACKUP_FILE")"
  hostnamectl set-hostname "$original"
  if [[ -f "$HOSTS_BACKUP" ]]; then
    cp "$HOSTS_BACKUP" /etc/hosts
  fi
  info "Hostname restored to: $original"
}

list_nm_connections() {
  if ! command -v nmcli >/dev/null 2>&1; then
    warn "nmcli not found"
    return
  fi
  nmcli -t -f NAME,DEVICE connection show --active || true
}

menu() {
  clear
  if [[ "$LANG" == "EN" ]]; then
    local title="${MSG[menu_title_en]}"
    local options="${MSG[menu_options_en]}"
  else
    local title="${MSG[menu_title_es]}"
    local options="${MSG[menu_options_es]}"
  fi
  cat <<-EOF
	${BOLD}${CYAN}
	╔═══════════════════════════════════════════════════════╗
	║                 $title                                ║
	╠═══════════════════════════════════════════════════════╣
	$options                                                ║
	╚═══════════════════════════════════════════════════════╝
	${RESET}
	EOF
}

select_language() {
  while true; do
    printf "%b" "${MSG[select_lang_es]}"
    read -r langopt
    case "$langopt" in
      1) LANG="ES"; break ;;
      2) LANG="EN"; break ;;
      *) echo "Opción inválida / Invalid option" ;;
    esac
  done
}

main_loop() {
  ensure_backup_dir
  while true; do
    menu
    if [[ "$LANG" == "EN" ]]; then
      prompt "${MSG[prompt_option_en]}"
    else
      prompt "${MSG[prompt_option_es]}"
    fi
    read -r opt
    case "$opt" in
      1)
        save_current_hostname
        save_hosts_file
        [[ "$LANG" == "EN" ]] && read -rp "${MSG[enter_continue_en]}" _ || read -rp "${MSG[enter_continue_es]}" _
        ;;
      2)
        hostnamectl
        [[ "$LANG" == "EN" ]] && read -rp "${MSG[enter_continue_en]}" _ || read -rp "${MSG[enter_continue_es]}" _
        ;;
      3)
        [[ "$LANG" == "EN" ]] && read -rp "New hostname (e.g., my-laptop): " newh || read -rp "Nuevo hostname (ej: rodri-portatil): " newh
        if [[ -n "$newh" ]]; then
          save_current_hostname
          save_hosts_file
          set_system_hostname "$newh"
        fi
        [[ "$LANG" == "EN" ]] && read -rp "${MSG[enter_continue_en]}" _ || read -rp "${MSG[enter_continue_es]}" _
        ;;
      4)
        list_nm_connections
        [[ "$LANG" == "EN" ]] && read -rp "NM connection name to modify: " nmcon || read -rp "Nombre exacto de la conexión NM a modificar: " nmcon
        [[ "$LANG" == "EN" ]] && read -rp "DHCP hostname to use: " dhname || read -rp "Hostname DHCP a usar: " dhname
        if [[ -n "$nmcon" && -n "$dhname" ]]; then
          nmcli connection modify "$nmcon" ipv4.dhcp-hostname "$dhname"
          nmcli connection down "$nmcon" && nmcli connection up "$nmcon"
        fi
        [[ "$LANG" == "EN" ]] && read -rp "${MSG[enter_continue_en]}" _ || read -rp "${MSG[enter_continue_es]}" _
        ;;
      5)
        revert_hostname
        [[ "$LANG" == "EN" ]] && read -rp "${MSG[enter_continue_en]}" _ || read -rp "${MSG[enter_continue_es]}" _
        ;;
      6)
        list_nm_connections
        [[ "$LANG" == "EN" ]] && read -rp "${MSG[enter_continue_en]}" _ || read -rp "${MSG[enter_continue_es]}" _
        ;;
      7)
        sudo nano /etc/hosts
        ;;
      8)
        [[ "$LANG" == "EN" ]] && echo "${MSG[exit_en]}" || echo "${MSG[exit_es]}"
        exit 0
        ;;
      *)
        warn "Invalid option / Opción inválida"
        ;;
    esac
  done
}

# --- Start ---
select_language
require_root
main_loop
