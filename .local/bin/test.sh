#!/bin/bash

# location: ~/.local/bin/<filename>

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
			echo -e "\nContinuing ...";;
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
 

# ======
# SCRIPT
# ======

#---------------------------------
# CREATE SYMLINKS TO DOT FILES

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


# ----
# EXIT

echo -e "\n\n\nFINISHED!\nSway setup script completed\n\n"
exit 0
