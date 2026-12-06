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
# INSTALL THUNAR

install_thunar() {

	echo
  echo "----------------------------------------------"
  echo " Install Thunar"
  echo "----------------------------------------------"
	echo
	
	# Also install the volume management plugin (common on Sway for mounting USB drives):
	sudo apt install -y thunar thunar-volman 

}


# ------------------------------------------------------------
# INSTALL 1PASSWORD

install_1password() {

	echo
  echo "----------------------------------------------"
  echo " Install 1Password"
  echo "----------------------------------------------"
	echo
	
	echo -e "\nDownloading 1Password ..."
	curl -sSO https://downloads.1password.com/linux/debian/amd64/1password-latest.deb
	sudo apt install -y ./1password-latest.deb   

}


# ------------------------------------------------------------
# INSTALL OBSIDIAN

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

	echo -e "\nDownloading Obsidian ${VERSION}..."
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

}

# ------------------------------------------------------------
# INSTALL CHATGPT

install_chatgpt() {

	echo
  echo "----------------------------------------------"
  echo " Install ChatGPT"
  echo "----------------------------------------------"
	echo

	curl -sS -o "$HOME/Downloads/chatgpt_amd64.deb" https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb   
	sudo apt install $HOME/Downloads/chatgpt_amd64.deb

}


# =============================
# MAIN
# =============================


# ---------------
# UPDATE PACKAGES

echo -e "\n\nScript will update packages ..."
if confirm_go; then
	sudo apt update
else
	echo -e "Update cancelled. Script file terminated.\n"
	exit 0
fi


install_thunar
# install_proton_mail 
install_1password
install_obsidian
install_chatgpt


exit 0

