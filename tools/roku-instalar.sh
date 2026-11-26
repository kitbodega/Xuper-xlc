#!/data/data/com.termux/files/usr/bin/bash
# Instala (sideload) un canal Roku desde Android/Termux, sin PC.
# Uso:  ./roku-instalar.sh [canal.zip] [IP_DEL_ROKU]
# Requiere: pkg install curl unzip
set -u

BOLD=""; DIM=""; RED=""; GREEN=""; RESET=""
if [ -t 1 ]; then
  BOLD=$'\033[1m'; DIM=$'\033[2m'; RED=$'\033[31m'; GREEN=$'\033[32m'; RESET=$'\033[0m'
fi

say()  { printf '%s\n' "$*"; }
ok()   { printf '%s%s%s\n' "$GREEN" "$*" "$RESET"; }
err()  { printf '%s%s%s\n' "$RED" "$*" "$RESET" >&2; }
die()  { err "$*"; exit 1; }

need() {
  command -v "$1" >/dev/null 2>&1 || die "Falta '$1'. Ejecuta: pkg install $2"
}
need curl curl
need unzip unzip

ZIP="${1:-}"
IP="${2:-}"

# --- 1. Elegir el ZIP -------------------------------------------------------
if [ -z "$ZIP" ]; then
  for d in "$HOME/storage/downloads" "$HOME/storage/shared/Download" "$HOME/storage/shared" "$PWD"; do
    [ -d "$d" ] || continue
    cand=$(ls -t "$d"/*.zip 2>/dev/null | head -n 1)
    if [ -n "$cand" ]; then ZIP="$cand"; break; fi
  done
fi
[ -n "$ZIP" ] || die "No encontré ningún .zip. Pasa la ruta: ./roku-instalar.sh /sdcard/Download/canal.zip"
[ -f "$ZIP" ] || die "No existe el archivo: $ZIP"

# --- 2. Validar que el manifest esté en la raíz del ZIP ---------------------
if ! unzip -l "$ZIP" 2>/dev/null | awk '{print $4}' | grep -qx 'manifest'; then
  err "El ZIP no tiene 'manifest' en la raíz (Roku lo rechazará)."
  say "${DIM}Comprime el CONTENIDO de la carpeta del canal, no la carpeta:${RESET}"
  say "  cd canal && zip -r ../canal.zip manifest source components images"
  exit 1
fi
say "Canal: ${BOLD}$(basename "$ZIP")${RESET} ($(du -h "$ZIP" | cut -f1))"

# --- 3. IP del Roku ---------------------------------------------------------
scan_roku() {
  local base gw i found=""
  gw=$(ip -4 route 2>/dev/null | awk '/^default/{print $3; exit}')
  [ -n "${gw:-}" ] || gw=$(getprop dhcp.wlan0.gateway 2>/dev/null)
  if [ -z "${gw:-}" ]; then
    say "${DIM}No pude detectar la red. Escribe la IP a mano.${RESET}" >&2
    return 1
  fi
  base="${gw%.*}"
  say "Buscando Roku en ${base}.0/24 (puerto 8060)…" >&2
  for i in $(seq 1 254); do
    ( r=$(curl -s -m 1 "http://${base}.${i}:8060/query/device-info" 2>/dev/null) && \
      case "$r" in *"<device-info>"*) echo "$i" > "/tmp/.roku_$i" ;; esac ) &
    [ $((i % 64)) -eq 0 ] && wait
  done
  wait
  for f in /tmp/.roku_*; do
    [ -e "$f" ] || continue
    i="${f##*_}"; found="${base}.${i}"; rm -f "$f"
    name=$(curl -s -m 2 "http://${found}:8060/query/device-info" | sed -n 's:.*<friendly-device-name>\(.*\)</friendly-device-name>.*:\1:p')
    say "  Encontrado: ${BOLD}${found}${RESET} ${DIM}${name}${RESET}" >&2
  done
  [ -n "$found" ] || { say "${DIM}Ningún Roku respondió.${RESET}" >&2; return 1; }
  printf '%s' "$found"
}

if [ -z "$IP" ]; then
  say ""
  say "IP del Roku (Ajustes > Red > Dirección IP, o la pantalla de modo desarrollador)."
  if detected=$(scan_roku) && [ -n "$detected" ]; then
    printf "Usar %s? [s/N] " "$detected"; read -r ans
    case "$ans" in s|S|y|Y) IP="$detected" ;; esac
  fi
fi
if [ -z "$IP" ]; then
  printf "Escribe la IP del Roku: "; read -r IP
fi
[ -n "$IP" ] || die "Sin IP no se puede instalar."

# --- 4. Contraseña de modo desarrollador ------------------------------------
PASS="${ROKU_PASS:-}"
if [ -z "$PASS" ]; then
  printf "Contraseña de desarrollador (la muestra el Roku): "
  stty -echo 2>/dev/null; read -r PASS; stty echo 2>/dev/null; say ""
fi
[ -n "$PASS" ] || die "Contraseña vacía."

say "Comprobando el Roku en ${IP}…"
curl -s -m 5 -o /dev/null "http://${IP}/" || die "No hay conexión con ${IP}. ¿Mismo Wi-Fi? ¿Modo desarrollador activo?"
info=$(curl -s -m 5 "http://${IP}:8060/query/device-info" 2>/dev/null || true)
case "$info" in
  *"<device-info>"*) say "Roku: ${BOLD}$(printf '%s' "$info" | sed -n 's:.*<model-name>\(.*\)</model-name>.*:\1:p')${RESET}" ;;
  *) say "${DIM}(No pude leer el modelo por ECP; sigo igual)${RESET}" ;;
esac

# --- 5. Instalar ------------------------------------------------------------
say "Subiendo e instalando…"
body=$(mktemp) || die "No pude crear un archivo temporal."
code=$(curl -sS -m 180 -o "$body" -w '%{http_code}' --digest -u "rokudev:${PASS}" \
  -F "mysubmit=Install" \
  -F "archive=@${ZIP};type=application/zip" \
  "http://${IP}/plugin_install" 2>/tmp/roku_err) || {
    err "Falló la subida: $(cat /tmp/roku_err 2>/dev/null)"; rm -f "$body"; exit 1; }
resp=$(cat "$body"); rm -f "$body"

if [ "$code" = "401" ]; then
  die "Contraseña incorrecta (usuario rokudev). Revisa la que muestra el Roku."
fi

clean=$(printf '%s' "$resp" | sed -e 's/<[^>]*>/ /g' -e 's/&quot;/"/g' -e 's/&amp;/\&/g' | tr -s ' \n' ' \n' | grep -v '^[[:space:]]*$' | head -c 800)

case "$resp" in
  *"Identical to existing"*) ok "Ese mismo build ya estaba instalado." ;;
  *"Install Success"*|*"Install success"*) ok "Instalado correctamente." ;;
  *"Install Failure"*|*"Unable to"*|*"Invalid"*)
    err "El Roku rechazó el paquete:"; say "$clean"; exit 1 ;;
  *)
    if [ "$code" != "200" ]; then err "HTTP $code"; say "$clean"; exit 1; fi
    ok "Instalado (respuesta sin mensaje estándar)." ;;
esac

# --- 6. Abrir el canal ------------------------------------------------------
if curl -s -m 5 -X POST "http://${IP}:8060/launch/dev" >/dev/null 2>&1; then
  ok "Canal abierto en el Roku."
else
  say "${DIM}Instalado, pero no pude abrirlo por ECP. Ábrelo a mano en el Roku.${RESET}"
fi

say ""
say "Siguiente vez:  ./roku-instalar.sh $ZIP $IP"
say "${DIM}Para borrar el canal:  curl --digest -u rokudev:CLAVE -F mysubmit=Delete http://${IP}/plugin_install${RESET}"
