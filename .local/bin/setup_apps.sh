#!/bin/bash

# location: .../.local/bin/<filename>

# See manual:
# https://manpages.debian.org/trixie/rsync/rsync.1.en.html

# Always use absolute paths (paths starting with /) in scripts
# to ensure the command behaves consistently 
# regardless of the current working directory (CWD)
# where the script is executed. 
# The shell expands relative paths based on 
# the CWD before rsync runs.


# ================
# DEFINE FUNCTIONS
# ================

# --------------------------
# GET CONFIRMATION

confirm_go () {
	local goodtogo
	read -p "Do you want to proceed? (Y/n) " goodtogo 
	if [[ "$goodtogo" == [nN] ]]; then
		echo -e "\nSkipping ...\n"
		return 1
	else
		echo -e "\n"
		return 0
	fi
}


# ------------------------
# ERROR HANDLING

handle_error() {
	local returned=$?
	echo -e "\nERROR!!! An error occurred on line ${BASH_LINENO[0]} while executing ${BASH_COMMAND}\n" 
	read -p "Continue with apps setup? (Y/n)" choice
	case $choice in
		[Nn])
			echo -e "\nExiting apps setup.\n\n"
			exit "${returned}";;
		*)
			echo -e "\nContinuing ...";;
	esac
}

# Set a trap to call the handle_error function upon any error (ERR)
trap 'handle_error $LINENO' ERR


# ------------------------------------------------------------
# DOWNLOAD OBSIDIAN
#
# Obsidian publishes its official releases through:
#
#   github.com/obsidianmd/obsidian-releases
#
# We query the GitHub API for the latest release and select
# the Debian package from its assets.

install_obsidian() {

	echo
  echo "----------------------------------------------"
  echo " Install Obsidian"
  echo "----------------------------------------------"
	echo

	APPDIR="$HOME/AppImagesTEST"
	APP="Obsidian"
	mkdir -p "$APPDIR"

	# --- Download latest AppImage from GitHub releases ---
	TAG=$(curl -fsSI "https://github.com/obsidianmd/obsidian-releases/releases/latest" \
       | tr -d '\r' | grep -i '^location:' | rev | cut -d/ -f1 | rev)
	VERSION="${TAG#v}"
	URL="https://github.com/obsidianmd/obsidian-releases/releases/download/${TAG}/Obsidian-${VERSION}.AppImage"

	echo "Downloading Obsidian ${VERSION}..."
	curl -fL -o "${APPDIR}/${APP}.AppImage" "$URL"
	chmod +x "${APPDIR}/${APP}.AppImage"

	# --- Create .desktop entry for Sway ---
	mkdir -p "$HOME/.local/share/applications"
	cat > "$HOME/.local/share/applications/${APP}.desktop" <<EOF
	[Desktop Entry]
	Type=Application
	Name=Obsidian
	Exec=${APPDIR}/${APP}.AppImage
	Icon=${APPDIR}/${APP}.AppImage
	Terminal=false
	Categories=Office;Utility;
EOF

echo -e "\nObsidian Installed.\nLaunch with: ${APPDIR}/${APP}.AppImage."   
}

# =============================
# MAIN
# =============================

# ------------------------
# ENABLE PIPEFAIL

# When pipefail is enabled, the pipeline's exit status 
# becomes the exit status of the last command to exit with a non-zero status 
# (or zero if all commands succeed).  
# This ensures that errors in any part of the pipeline are properly propagated, 
# allowing scripts using set -e to detect and handle failures accurately. 

set -euo pipefail


# ---------------
# UPDATE PACKAGES

echo -e "\n\nScript will update packages ..."
if confirm_go; then
	sudo apt update
else
	echo -e "Update cancelled. Script file terminated.\n"
	exit 0
fi



FAILED=0

# install_proton_mail || FAILED=1
# install_1password || FAILED=1
install_obsidian || FAILED=1


if [[ "$FAILED" -ne 0 ]]; then
  echo "WARNING: One or more downloads failed!"
  exit 1
fi

echo -e "\nAll installations succeeded without error."

exit 0

