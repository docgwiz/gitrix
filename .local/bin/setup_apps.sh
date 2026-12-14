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

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install Thunar ..."
if confirm_go; then 
	sudo apt install --yes thunar thunar-volman 
	# Also install the volume management plugin (common on Sway for mounting USB drives):
fi

}


# ------------------------------------------------------------
# INSTALL 1PASSWORD

install_1password() {

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install 1Password ..."
if confirm_go; then 

  # Download the .deb
  curl -o ~/Downloads/1password-latest.deb  https://downloads.1password.com/linux/debian/amd64/stable/1password-latest.deb

  # Install (the apt will handle dependencies)
  sudo apt install --yes  ~/Downloads/1password-latest.deb

  # Delete deb
  rm ~/Downloads/1password-latest.deb

fi

}


# ------------------------------------------------------------
# INSTALL OBSIDIAN

install_obsidian() {

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install Obsidian ..."
if confirm_go; then

  sudo apt install libfuse2
 
	APPDIR="$HOME/AppImages"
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

fi

}

# ------------------------------------------------------------
# INSTALL CHATGPT

install_chatgpt() {

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install ChatGPT ..."
if confirm_go; then 

	curl -sS -o ~/Downloads/chatgpt_amd64.deb https://persistent.oaistatic.com/codex-app-prod/linux/deb/latest/chatgpt_amd64.deb   

	sudo apt install --yes ~/Downloads/chatgpt_amd64.deb

  rm ~/Downloads/chatgpt_amd64.deb

fi

}


# ------------------------------------------------------------
# INSTALL CLAUDE

install_claude() {

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install Claude ..."
if confirm_go; then 

	curl -fsSLo ~/Downloads/claude-desktop.deb "https://downloads.claude.ai/claude-desktop/apt/stable/$(curl -fsS "https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-$(dpkg --print-architecture)/Packages" | grep '^Filename: pool/main/c/claude-desktop/claude-desktop_' | sort -V | tail -n 1 | cut -d' ' -f2)"   

	sudo apt install --yes ~/Downloads/claude-desktop.deb   

	rm ~/Downloads/claude-desktop.deb

fi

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
# install_thunderbird
install_1password
install_obsidian
# install_libre
install_chatgpt
install_claude

exit 0

