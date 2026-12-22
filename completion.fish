complete -c nixos -f

# Subcommands
complete -c nixos -n "__fish_use_subcommand" -a generations -d "List system generations"
complete -c nixos -n "__fish_use_subcommand" -a generations-delete -d "Delete system generations"
complete -c nixos -n "__fish_use_subcommand" -a generations-switch -d "Switch system generation"
complete -c nixos -n "__fish_use_subcommand" -a options -d "Query NixOS configuration options"
complete -c nixos -n "__fish_use_subcommand" -a sync -d "Copy project configuration files to /etc/nixos"
complete -c nixos -n "__fish_use_subcommand" -a update -d "Sync config, update channels, and run rebuild boot"
complete -c nixos -n "__fish_use_subcommand" -a upgrade -d "Sync config, update channels, and run rebuild switch"
complete -c nixos -n "__fish_use_subcommand" -s h -l help -d "Show help message"

# Generations completion
complete -c nixos -n "__fish_seen_subcommand_from generations-switch; and test (count (commandline -opc)) -eq 2" -a "(nixos --complete-generations 2>/dev/null)"
complete -c nixos -n "__fish_seen_subcommand_from generations-delete" -a "old (nixos --complete-generations 2>/dev/null)"

# Sync & rebuild options
complete -c nixos -n "__fish_seen_subcommand_from sync update upgrade" -s f -l from -r -a "(__fish_complete_directories)" -d "Source configuration directory"
complete -c nixos -n "__fish_seen_subcommand_from update upgrade" -l no-sync -d "Skip copying files before rebuilding"
complete -c nixos -n "__fish_seen_subcommand_from update upgrade" -l show-trace -d "Pass --show-trace to nixos-rebuild"
complete -c nixos -n "__fish_seen_subcommand_from update upgrade" -l install-bootloader -d "Pass --install-bootloader to nixos-rebuild"
