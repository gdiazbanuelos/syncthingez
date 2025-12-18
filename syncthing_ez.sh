#!/usr/bin/env bash
set -e

# ============================================================
# syncthing_ez.sh - lightweight Syncthing CLI wrapper
# ============================================================

# -------------------------
# Load user config (device aliases, etc.)
# -------------------------
CONFIG_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/syncthing_ez/devices.conf"

if [[ -f "$CONFIG_FILE" ]]; then
  # shellcheck source=/dev/null
  source "$CONFIG_FILE"
fi

usage() {
  cat <<EOF
Usage:
  $0 --id

  Folders commands:
    $0 folders list
    $0 folders -l

    $0 folders add "{PATH/TO/FOLDER}" {FOLDER_ID}
    $0 folders -a "{PATH/TO/FOLDER}" {FOLDER_ID}

    $0 folders share {FOLDER_ID} {DEVICE_ID_OR_ALIAS}
    $0 folders rm {FOLDER_ID}

  Devices commands:
    $0 devices list
    $0 devices -l
EOF
}

resolve_device_id() {
  local input="$1"

  # If it already looks like a Syncthing device ID, return as-is
  if [[ "$input" == *"-"* ]]; then
    echo "$input"
    return
  fi

  # Treat input as alias (case-insensitive)
  local var_name
  var_name="$(echo "$input" | tr '[:lower:]' '[:upper:]')"

  # Indirect expansion
  local value="${!var_name}"

  if [[ -z "$value" ]]; then
    echo "Error: Unknown device alias '$input'" >&2
    echo "Define it in: $CONFIG_FILE" >&2
    exit 1
  fi

  echo "$value"
}

case "$1" in
  --id)
    syncthing cli show system | jq -r '.myID'
    ;;

  folders)
    shift
    case "$1" in
      list|-l)
        syncthing cli config folders list
        ;;

      add|-a)
        FOLDER_PATH="$2"
        FOLDER_ID="$3"

        if [[ -z "$FOLDER_PATH" || -z "$FOLDER_ID" ]]; then
          echo "Error: folder path and folder ID are required."
          usage
          exit 1
        fi

        syncthing cli config folders add \
          --id "$FOLDER_ID" \
          --path "$FOLDER_PATH" \
          --label "$FOLDER_ID"
        ;;

      share)
        FOLDER_ID="$2"
        DEVICE_INPUT="$3"

        if [[ -z "$FOLDER_ID" || -z "$DEVICE_INPUT" ]]; then
          echo "Error: folder ID and device ID/alias are required."
          usage
          exit 1
        fi

        DEVICE_ID="$(resolve_device_id "$DEVICE_INPUT")"

        syncthing cli config folders "$FOLDER_ID" devices add \
          --device-id "$DEVICE_ID"
        ;;

      rm|remove|delete)
        FOLDER_ID="$2"

        if [[ -z "$FOLDER_ID" ]]; then
          echo "Error: folder ID is required."
          usage
          exit 1
        fi

        syncthing cli config folders "$FOLDER_ID" delete
        ;;

      *)
        usage
        exit 1
        ;;
    esac
    ;;

  devices)
    shift
    case "$1" in
      list|-l)
        syncthing cli config devices list
        ;;
      *)
        usage
        exit 1
        ;;
    esac
    ;;

  *)
    usage
    exit 1
    ;;
esac
