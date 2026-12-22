_nixos() {
	local cur prev subcmd commands rebuild_flags gens
	cur="${COMP_WORDS[COMP_CWORD]}"
	prev="${COMP_WORDS[COMP_CWORD-1]}"
	subcmd="${COMP_WORDS[1]}"
	commands="generations generations-delete generations-switch options sync update upgrade --help"
	rebuild_flags="-f --from --no-sync --show-trace --install-bootloader --help"

	if [[ $COMP_CWORD -eq 1 ]]; then
		COMPREPLY=( $(compgen -W "$commands" -- "$cur") )
		return 0
	fi

	case "$subcmd" in
		generations-switch)
			if [[ $COMP_CWORD -eq 2 ]]; then
				gens=$(nixos --complete-generations 2>/dev/null)
				COMPREPLY=( $(compgen -W "$gens" -- "$cur") )
			fi
			;;
		generations-delete)
			gens=$(nixos --complete-generations 2>/dev/null)
			COMPREPLY=( $(compgen -W "old $gens" -- "$cur") )
			;;
		sync)
			if [[ "$prev" == "-f" || "$prev" == "--from" ]]; then
				COMPREPLY=( $(compgen -d -- "$cur") )
			else
				COMPREPLY=( $(compgen -W "-f --from --help" -- "$cur") )
			fi
			;;
		update|upgrade)
			if [[ "$prev" == "-f" || "$prev" == "--from" ]]; then
				COMPREPLY=( $(compgen -d -- "$cur") )
			else
				COMPREPLY=( $(compgen -W "$rebuild_flags" -- "$cur") )
			fi
			;;
	esac
}
complete -F _nixos nixos
