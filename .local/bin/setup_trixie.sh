#!/bin/bash

# location: .../.local/bin/<filename>

# See manual:
# https://manpages.debian.org/trixie/rsync/rsync.1.en.html

# Source path WITH a trailing slash (/): 
# This tells rsync to copy the contents of the source directory. 
# The files and subdirectories within the source are copied directly
# into the destination directory.

# Source path WITHOUT a trailing slash: 
# This tells rsync to copy the source directory itself 
# into the destination. 
# An extra directory level with the source directory's name 
# is created inside the destination.

# Always use absolute paths (paths starting with /) in scripts
# to ensure the command behaves consistently 
# regardless of the current working directory (CWD)
# where the script is executed. 
# The shell expands relative paths based on 
# the CWD before rsync runs.

# ================
# DEFINE VARIABLES
# ===============

# -------------------------
# SET GITRIX REPO VARIABLES

REPO_PARENT="$HOME"
REPO_FNAME="gitrix"
REPO_DIR="$REPO_PARENT/$REPO_FNAME"


# ================
# DEFINE FUNCTIONS
# ================

# --------------------------
# FUNCTION: GET CONFIRMATION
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
# FUNCTION: ERROR HANDLING

handle_error() {
	local returned=$?
	echo -e "\nERROR!!! An error occurred on line ${BASH_LINENO[0]} while executing ${BASH_COMMAND}\n" 
	read -p "Continue with Sway setup? (Y/n)" choice
	case $choice in
		[Nn])
			echo -e "\nExiting Sway setup.\n\n"
			exit "${returned}";;
		*)
			echo -e "\nContinuing ...\n";;
	esac
}

# Set a trap to call the handle_error function upon any error (ERR)
trap 'handle_error $LINENO' ERR


# --------------------------
# FUNCTION: CREATE SYM LINKS

create_symlinks() {
	
  local REPO_DIR="$1" 
	# this is the git repo folder where config/setup files are located
	local SYMLINK_DIR="$2" 
	# this is a folder where sym links/pointers to config/setup files are located

  mkdir -p $SYMLINK_DIR

  cp --no-dereference --recursive --preserve=all --symbolic-link --update=none "$REPO_DIR/." "$SYMLINK_DIR/"
  # The /. addresses the classic cp nesting problem: 
  # when the destination directory already exists, cp copies 
  # the source directory into it, 
  # creating $SYMLINK_DIR/.config/.config/... instead of $SYMLINK_DIR/.config/.... 
  # The fix: use /. on the source (not just a trailing slash)
  # The /. means "the contents of this directory" rather than "the directory itself" 
  # This works regardless of whether the destination exists — no nesting either way
  
  # --no-dereference = symlinks are copied as symlinks in all cases, 
    # including non-recursive copies; 
    # the destination gets a new symlink with 
    # the same target string as the source 
  # --recursive = copy directories recursively
  # --preserve=all = preserve mode,ownership,timestamps,links,context,xattr
  # --symbolic-link = create symlinks instead of copying files
  # --update=none = never replace any existing file in the destination.

}


# =====================
# SCRIPT
# =====================


# ---------------
# WELCOME

echo -e "\n\n\n"
echo "===================================================="
echo "WELCOME TO THE TRIXIE SETUP SCRIPT"
echo "This script will install utilities, apps, and config files to create a"
echo "full-functioned installation of Debian running Wayland and Sway:
echo "===================================================="

 
# ---------------
# UPDATE PACKAGES

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will update packages ..."
if confirm_go; then
	sudo apt update
else
	echo -e "Package updates cancelled. Script file terminated.\n"
	exit 0
fi


# -----------------------------
# INSTALL FILE MANAGEMENT UTILS

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install file management utilities ..."
if confirm_go; then 
	sudo apt install --yes curl wget rsync
	sudo apt install --yes zip unzip
fi


# -----------------------------------
# INSTALL NETWORK MANAGEMENT UTILIIES

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install network management utilities ..."
if confirm_go; then
	sudo apt install --yes network-manager network-manager-applet
  sudo apt install --yes wavemon
fi


# -------------------------------------
# INSTALL HARDWARE MANAGEMENT UTILITIES

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install hardware management utilities ..."
if confirm_go; then
	sudo apt install inxi --no-install-recommends
	sudo apt install --yes hwinfo lshw
fi


# -----------------
# INSTALL FASTFETCH

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install fastfetch ..."
if confirm_go; then 
	sudo apt install --yes fastfetch
fi

 
# ---------------------
# INSTALL BRAVE BROWSER

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install brave browser ..."
if confirm_go; then 
	sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
	sudo curl -fsSLo /etc/apt/sources.list.d/brave-browser-release.sources https://brave-browser-apt-release.s3.brave.com/brave-browser.sources
	sudo apt update
	sudo apt install --yes brave-browser
fi


# -------------------
# INSTALL FIREFOX-ESR

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install firefox-esr ..."
if confirm_go; then 
	sudo apt install --yes firefox-esr
fi


# -----------
# INSTALL VIM

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install vim ..."
if confirm_go; then 
	sudo apt install --yes vim
fi


# Create un-synced directory for Vim's 
# swap, backup, and undo files

VIM_NOSYNC="$HOME/.local/tmp/vim/"

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will create $VIM_NOSYNC for Vim's swap, backup, and undo files ...\n"
if confirm_go; then 
	# -e FILE	Returns true if the file/path exists.
	# -f FILE	Returns true if the file exists and is a regular file.
	# -d FILE	Returns true if the file exists and is a directory.
	if [[ -d "$VIM_NOSYNC" ]]; then	
		echo -e "\n$VIM_NOSYNC exists.\n"
	else	
		mkdir -p $VIM_NOSYNC
		echo -e "\n$VIM_NOSYNC created.\n"
	fi
fi


# Make Vim the default editor
echo -e "\n\n\n-----------------------------------------------------"
echo "Script will offer default editor selection ..."
if confirm_go; then 
	sudo update-alternatives --config editor
fi


# -----------------
# INSTALL VIFM

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install vifm TUI file manager ..."
if confirm_go; then 
	sudo apt install --yes vifm
fi


# ---------------------
# INSTALL FONT PACKAGES

# Install apt repo font packages
echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install apt repository font packages ..."
if confirm_go; then 
	# Install recommended fonts
	sudo apt install --yes fonts-recommended
	# Install awesome font
	sudo apt install --yes fonts-font-awesome
fi


# Install nerd fonts
echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install nerd fonts ..."
if confirm_go; then 

	FONT_DIR="${HOME}/.local/share/fonts"
	NFONT_REPO="https://github.com/ryanoasis/nerd-fonts/releases/latest/download"

	mkdir --parents "$FONT_DIR"

	declare -a NFONT_NAME_ARRAY=(
	"0xProto"
	"AtkinsonHyperlegibleMono"
	"DejaVuSansMono"
	"FiraMono"
	"InconsolataGo"
	"JetBrainsMono"
	"Meslo"
	)
	# -a flag declares a variable as an indexed array

	for NFONT_NAME in "${NFONT_NAME_ARRAY[@]}"; do
		NFONT_FNAME="${NFONT_NAME}.zip" 
		NFONT_DIR="${FONT_DIR}/${NFONT_NAME}"
		NFONT_PATH="${NFONT_DIR}/${NFONT_FNAME}"
		NFONT_URL="${NFONT_REPO}/${NFONT_FNAME}"
	
		mkdir --parents "$NFONT_DIR"
		wget --directory-prefix "$NFONT_DIR" "$NFONT_URL"
		unzip "$NFONT_PATH" -d "$NFONT_DIR"
		rm -fv "$NFONT_PATH"
	done   
fi


# Rebuild the font cache:
echo -e "\n\n\n-----------------------------------------------------"
echo "Script needs to rebuild the font cache ..."
if confirm_go; then
	fc-cache --force
	# --force: Forces regeneration, even if cache seems up-to-date
	# --system-only: Scans only system-wide directories, skips user-specific dirs
	# --verbose: Shows verbose output (status information)		
	echo -e "Rebuild complete.\n"
fi


# ------------
# INSTALL SWAY

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install Sway WM ..."
if confirm_go; then 
	sudo apt install --yes sway
	# This will automatically install dependencies, including
	# - swagbg (aka swaybackgrounds)
	# - wmenu
	# - foot 
	# - sgml-base (likely installed earlier by polkitd)
	# - xml-core (likely installed earlier by polkitd)
fi


# -------------------------------------
# INSTALL RECOMMENDED PACKAGES FOR SWAY

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install recommended packages for Sway WM ..."
if confirm_go; then 
	# Install recommended packages:
	sudo apt install --yes swaylock swayidle sway-backgrounds
	sudo apt install --yes foot-themes
	sudo apt install --yes debhelper
	# debian helper installs build-essential, make, et al

	sudo apt install --yes xdg-desktop-portal
	# xdg-desktop-portal installs fuse3, x11-common, et al) 
	# AND RECOMMENDS gvfs 

	sudo apt install --yes xdg-desktop-portal-wlr
  # xdg-desktop-portal-wlr installs pipewire, pipewire-pulse, wireplumber, slurp et al

	sudo apt install --yes xdg-desktop-portal-gtk
	sudo apt install --yes xdg-utils
	sudo apt install --yes lm-sensors sgml-base-doc
	sudo apt install --yes liblcms2-utils libwacom-bin
fi


# ----------------
# INSTALL XWAYLAND

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install Xwayland for packages that need X11 support ..."
if confirm_go; then 
	sudo apt install --yes xwayland
fi


# --------------
# INSTALL WAYBAR

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install Waybar ..."
if confirm_go; then 
	sudo apt install --yes waybar
fi


# ------------------------------
# INSTALL SWAY SUPPORT UTILITIES

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install brightnessctl ..."
if confirm_go; then 
	sudo apt install --yes brightnessctl
fi

echo -e "\n\n\n-----------------------------------------------------"
echo -e "Tweaking brightnessctl!\nScript will add $USER to video and input groups ..."
if confirm_go; then 
	sudo usermod -a -G video "$USER"
	sudo usermod -a -G input "$USER"
	groups "$USER"	
fi

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install pulseaudio and suggested packages ..."
if confirm_go; then 
	sudo apt install --yes pulseaudio pavucontrol
fi

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install polkit and MATE policy authentication package ..."
if confirm_go; then
	sudo apt install --yes polkitd mate-polkit
fi

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install wl-clipboard ..."
if confirm_go; then 
	sudo apt install --yes wl-clipboard
fi

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install clipman ..."
if confirm_go; then
	sudo apt install --yes clipman
fi

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install additional utilities ..."
if confirm_go; then

	sudo apt install --yes dialog
	# tui dialog creator for bash

	sudo apt install --yes grim slurp
	# tools for screenshots

	sudo apt install --yes hstr
	# see and search bash history
	
	sudo apt install --yes fd-find
	# find files and directories in a filesystem
	
	sudo apt install --yes gawk
	# filtering, formatting, and transforming data

	sudo apt install --yes htop
 	# text-based system monitor
	
	sudo apt install --yes gimp
	
  sudo apt install --yes imagemagick
	# creating, editing, converting, and displaying images
	# gimp supports imagemagick
	
fi


# -------------
# INSTALL MAKO

# Mako needs the libnotify package:
echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install mako ..."
if confirm_go; then 
	sudo apt install --yes libnotify-bin
	sudo apt install --yes mako-notifier
fi


# ------------
# INSTALL WOFI

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install wofi ..."
if confirm_go; then 
	sudo apt install --yes wofi
fi


# ----------------
# INSTALL STARSHIP

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will install starship ..."
if confirm_go; then 
	sudo apt install --yes starship
fi


#---------------------------------
# CREATE SYMLINKS TO DOT FILES

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will create sym links for dotfiles ..."
if confirm_go; then 
  
  SRC="$REPO_DIR"
  
  for file in "$SRC"/.*; do
    [ -f "$file" ] || continue          # skip dirs, broken globs
    dotfile="$(basename "$file")"
    target="$HOME/$dotfile"

    if [ -e "$target" ] || [ -L "$target" ]; then
		  mv "$target" "$target.bak"
      echo -e "\n\n$target exists: backed up"
	  fi
    
	  ln --symbolic "$file" "$target"
    echo "LINKED: $target -> $file"
  done   
fi


# -----------------------------------------
# CREATE SYM LINKS FOR SHELL SCRIPTS

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will create sym links for bash shell scripts ..."
if confirm_go; then 
	SRC_DIR="$REPO_DIR/.local/bin"
  DST_DIR="$HOME/.local/bin"
	create_symlinks "$SRC_DIR" "$DST_DIR"
fi


# -----------------------------------------
# CREATE SYM LINKS FOR CONFIG FILES

echo -e "\n\n\n-----------------------------------------------------"
echo "Script will create sym links for config files ..."
if confirm_go; then 
	SRC_DIR="$REPO_DIR/.config"
  DST_DIR="$HOME/.config"
	create_symlinks "$SRC_DIR" "$DST_DIR"
fi


# -----------------------------
#	INSTALL PACKAGE SUPPORT FILES

# .config/vifm/colors : .vifm files for colorscheme

# .config/vim/autoload : plug.vim
# ~/vim-plugged : location of plugins


# ----
# EXIT

echo -e "\n\n\n"
echo "===================================================="
echo "FINISHED! Trixie setup complete."
echo "===================================================="
echo -e "\n\n"
exit 0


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

