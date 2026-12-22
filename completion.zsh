#compdef nixos
_nixos() {
	local -a commands gens
	commands=(
		'generations:List system generations'
		'generations-delete:Delete system generations (old, +5, 42)'
		'generations-switch:Switch system generation'
		'options:Query NixOS configuration options'
		'sync:Copy project configuration files to /etc/nixos'
		'update:Sync config, update channels, and run rebuild boot'
		'upgrade:Sync config, update channels, and run rebuild switch'
		'--help:Show help message'
	)

	if (( CURRENT == 2 )); then
		_describe 'command' commands
	elif (( CURRENT >= 3 )); then
		case "$words[2]" in
			generations-switch)
				if (( CURRENT == 3 )); then
					gens=(${(f)"$(nixos --complete-generations 2>/dev/null)"})
					_describe 'generation' gens
				fi
				;;
			generations-delete)
				gens=(old ${(f)"$(nixos --complete-generations 2>/dev/null)"})
				_describe 'generation' gens
				;;
			sync)
				_arguments \
					'(-f --from)'{-f,--from}'[Source configuration directory]:directory:_files -/' \
					'(-h --help)'{-h,--help}'[Show help message]'
				;;
			update|upgrade)
				_arguments \
					'(-f --from)'{-f,--from}'[Source configuration directory]:directory:_files -/' \
					'--no-sync[Skip copying files before rebuilding]' \
					'--show-trace[Pass --show-trace to nixos-rebuild]' \
					'--install-bootloader[Pass --install-bootloader to nixos-rebuild]' \
					'(-h --help)'{-h,--help}'[Show help message]'
				;;
		esac
	fi
}
_nixos "$@"
