{ lib }:

''
  safe_icon_name() {
    printf '%s\n' "$1" \
      | tr '[:upper:]' '[:lower:]' \
      | sed 's/[^[:alnum:]]\+/-/g; s/^-//; s/-$//'
  }

  for icon in "$out/share/omarchy/applications/icons"/*.png; do
    icon_name=$(basename "$icon" .png)
    install -Dm644 "$icon" "$out/share/icons/hicolor/256x256/apps/$(safe_icon_name "$icon_name").png"
  done

  # Every desktop entry Omarchy ships that runs one of its own commands:
  # web apps, Game Vibes, Activity Monitor, Herdr, the browser, terminal and
  # agent launchers, and the text-file editor handler. Entries for apps from
  # elsewhere, like foot, are left to their own packages.
  for desktop in "$out/share/omarchy/applications"/*.desktop; do
    grep -qE '^Exec=omarchy-' "$desktop" || continue
    target="$out/share/applications/$(basename "$desktop")"
    cp "$desktop" "$target"
    sed -Ei "s,^Exec=(omarchy-[^ ]+),Exec=$out/bin/\\1," "$target"
  done
''
