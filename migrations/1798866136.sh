echo "Launch T3 Code from disk so it can survive suspend without its AppImage mount"

image="$HOME/.local/share/t3code/T3-Code.AppImage"
[[ -x $image ]] || exit 0

# Only redirect entries pointing to this install. T3 Code refreshes its own
# hidden URL handler the next time it starts.
redirect_t3code() {
  local entry=$1 target=${2//%/%%} current
  [[ -f $entry && ! -L $entry ]] || return 0
  current=$(sed -n '/^Exec=/{p;q;}' "$entry")
  if [[ $current == "Exec=$target %U" || $current == "Exec=\"$target\" %U" ]]; then
    sed -i '0,/^Exec=/{s|^Exec=.*|Exec=omarchy-launch-t3code %U|;}' "$entry"
  fi
}

redirect_t3code "$HOME/.local/share/applications/t3code.desktop" "$image"
data=${XDG_DATA_HOME:-$HOME/.local/share}
handler="$data/applications/com.t3tools.T3Code.desktop"
redirect_t3code "$handler" "$image"
redirect_t3code "$handler" "$data/com.t3tools.T3Code/open-url"
