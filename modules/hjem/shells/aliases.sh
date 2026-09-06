alias -- -="cd -"

alias \
  ...="cd ../.." \
  nhos="nh os switch" \
  nhh="nh home switch" \
  lg="lazygit" \
  arttime="arttime --nolearn --style 1 --pa  --pb  --pl 20"

if command -v eza >/dev/null; then
  # Alias eza to ls if it exists
  alias \
    eza='eza --icons auto --git --group-directories-first --all --across' \
    la='eza -a' \
    ll='eza -l' \
    lla='eza -la' \
    ls=eza \
    lt='eza --tree'
fi

# nix develop with zsh shell
function nixdev() {
  nix develop $1 --command zsh
}

# enter a nix shell with package from unstable branch
function nixpkg-unstable() {
  nix shell nixpkgs/nixos-unstable#$1
}

function kitsd() {
  kitty --detach --session $1 && exit
}

# changes current working directory when existing yazi
function yy() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	[ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
	command rm -f -- "$tmp"
}
