#!/usr/bin/env bash
# Install Firefox Breeze Theme into one or all Firefox profiles.
#
#   scripts/install.sh              # all profiles in the detected Firefox dir
#   scripts/install.sh -p NAME      # only the profile whose folder ends in NAME
#   scripts/install.sh -f DIR       # Firefox dir holding profiles.ini
#   scripts/install.sh -k           # also follow the current KDE colour scheme
#   scripts/install.sh -u           # uninstall
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
name="firefox-breeze-theme"
profile_filter=""
firefox_dir=""
kde_colors=0
uninstall=0

while getopts "p:f:kuh" opt; do
	case "$opt" in
		p) profile_filter="$OPTARG" ;;
		f) firefox_dir="$OPTARG" ;;
		k) kde_colors=1 ;;
		u) uninstall=1 ;;
		*) sed -n '2,9p' "$0"; exit 0 ;;
	esac
done

if [[ -z "$firefox_dir" ]]; then
	for d in "${XDG_CONFIG_HOME:-$HOME/.config}/mozilla/firefox" \
	         "$HOME/.mozilla/firefox" \
	         "$HOME/.var/app/org.mozilla.firefox/config/mozilla/firefox" \
	         "$HOME/.var/app/org.mozilla.firefox/.mozilla/firefox" \
	         "$HOME/snap/firefox/common/.mozilla/firefox"; do
		[[ -f "$d/profiles.ini" ]] && { firefox_dir="$d"; break; }
	done
fi
[[ -f "$firefox_dir/profiles.ini" ]] || { echo "Firefox profiles.ini not found; use -f DIR" >&2; exit 1; }

if pgrep -x firefox >/dev/null 2>&1; then
	echo "Note: Firefox is running — restart it to apply the changes."
fi

mapfile -t profiles < <(grep -E '^Path=' "$firefox_dir/profiles.ini" | cut -d= -f2-)

prefs=(
	'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
	'user_pref("svg.context-properties.content.enabled", true);'
	'user_pref("browser.uidensity", 0);'
	'user_pref("browser.theme.dark-private-windows", false);'
	'user_pref("browser.tabs.inTitlebar", 0);'
)

for rel in "${profiles[@]}"; do
	[[ -n "$profile_filter" && "$rel" != *"$profile_filter" ]] && continue
	if [[ "$rel" = /* ]]; then p="$rel"; else p="$firefox_dir/$rel"; fi
	[[ -d "$p" ]] || continue
	chrome="$p/chrome"

	if (( uninstall )); then
		rm -rf "${chrome:?}/$name"
		for f in userChrome.css userContent.css; do
			[[ -f "$chrome/$f" ]] && sed -i "\#$name/#d" "$chrome/$f"
		done
		[[ -f "$p/user.js" ]] && sed -i '/Firefox Breeze Theme/,/End Firefox Breeze Theme/d' "$p/user.js"
		echo "Removed from $p"
		continue
	fi

	mkdir -p "$chrome/$name"
	cp -r "$here/theme" "$here/userChrome.css" "$here/userContent.css" "$chrome/$name/"

	# Import from the profile's own userChrome/userContent, keeping user rules.
	for f in userChrome.css userContent.css; do
		line="@import \"$name/$f\";"
		if [[ ! -s "$chrome/$f" ]]; then
			echo "$line" > "$chrome/$f"   # sed '1i' does nothing on an empty file
		elif ! grep -qxF "$line" "$chrome/$f"; then
			sed -i "1i $line" "$chrome/$f"
		fi
	done

	# Prefs (block is replaced on every install)
	touch "$p/user.js"
	sed -i '/Firefox Breeze Theme/,/End Firefox Breeze Theme/d' "$p/user.js"
	{
		echo "// Firefox Breeze Theme"
		printf '%s\n' "${prefs[@]}"
		(( kde_colors )) && echo 'user_pref("breezeTheme.kdeColors", true);'
		echo "// End Firefox Breeze Theme"
	} >> "$p/user.js"

	if (( kde_colors )); then
		"$here/scripts/sync-kde-colors.sh" "$chrome/$name/theme/colors/kde.css" >/dev/null
	fi

	echo "Installed into $p"
done
