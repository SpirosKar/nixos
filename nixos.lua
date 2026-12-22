local argparse = require("argparse")

local PROFILE = "/nix/var/nix/profiles/system"
local TARGET_DIR = "/etc/nixos"
local DEFAULT_SRC = os.getenv("NIXOS_CONFIG_DIR")

local function banner(msg)
	print(string.format("\n# -\t%s\t- #\n", msg))
end

local function run(cmd)
	local ok, _, code = os.execute(cmd)
	if type(ok) == "number" then
		return ok == 0
	end
	return ok == true and code == 0
end

local function run_or_exit(cmd)
	if not run(cmd) then
		os.exit(1)
	end
end

local function quote(s)
	return "'" .. tostring(s):gsub("'", "'\\''") .. "'"
end

local function prompt(msg)
	io.write(msg)
	io.flush()
	return io.read("*l") or ""
end

local function quote_list(list)
	local out = {}
	for _, item in ipairs(list) do
		out[#out + 1] = quote(item)
	end
	return table.concat(out, " ")
end

local function split_tokens(str)
	local out = {}
	for token in tostring(str):gmatch("%S+") do
		out[#out + 1] = token
	end
	return out
end

local function nix_env(option)
	return "nix-env -p " .. quote(PROFILE) .. " " .. option
end

-- Copy configuration files from project directory into /etc/nixos/
local function sync_config(src_dir)
	local clean_src = tostring(src_dir):gsub("/+$", "")
	-- Using "/." copies all files (including hidden files) into TARGET_DIR cleanly
	run_or_exit("cp -Rvf " .. quote(clean_src .. "/.") .. " " .. quote(TARGET_DIR .. "/"))
	banner("Copy Files: Done")
end

-- Fast-path for shell completion scripts
local function complete_generations()
	local p = io.popen(nix_env("--list-generations") .. " 2>/dev/null")
	if p then
		for line in p:lines() do
			local gen = line:match("^%s*(%d+)")
			if gen then print(gen) end
		end
		p:close()
	end
	os.exit(0)
end

-- Subcommand functions
local function cmd_generations()
	run_or_exit(nix_env("--list-generations"))
end

local function cmd_generations_delete(args)
	run(nix_env("--list-generations"))
	local targets = args.targets
	if #targets == 0 then
		targets = split_tokens(prompt("Which to delete? *[0-9] | old | +N: "))
	end
	local quoted = quote_list(targets)
	if quoted == "" then
		os.exit(1)
	end
	run_or_exit(nix_env("--delete-generations " .. quoted))
end

local function cmd_generations_switch(args)
	run(nix_env("--list-generations"))
	local target = args.generation or prompt("Switch to? *[0-9]: ")
	if target == "" then
		os.exit(1)
	end
	run_or_exit(nix_env("--switch-generation " .. quote(target)))
	run_or_exit(quote(PROFILE .. "/bin/switch-to-configuration") .. " switch")
end

local function cmd_options(args)
	local path = args.path or prompt("Which option?: ")
	if path == "" then
		os.exit(1)
	end
	run_or_exit("nixos-option " .. quote(path))
end

local function cmd_sync(args)
	sync_config(args.from)
end

local function rebuild_with(mode, args)
	if not args.no_sync then
		sync_config(args.from)
	end

	local flags = { "--upgrade-all" }
	if args.show_trace then flags[#flags + 1] = "--show-trace" end
	if args.install_bootloader then flags[#flags + 1] = "--install-bootloader" end

	local extra = quote_list(args.extra)
	local cmd = "nixos-rebuild " .. mode .. " " .. table.concat(flags, " ") .. (extra ~= "" and (" " .. extra) or "")

	run_or_exit(cmd)
	banner("Nixos Rebuild Run: Done")

	run_or_exit("nix-store --gc")
	banner("Nixos Garbage Collection: Done")

	run_or_exit("nix-store --optimize")
	banner("Nixos Optimize: Done")
end

local function cmd_update(args)
	rebuild_with("boot", args)
end

local function cmd_upgrade(args)
	rebuild_with("switch", args)
end

-- Dispatch table
local commands = {
	["generations"] = cmd_generations,
	["generations-delete"] = cmd_generations_delete,
	["generations-switch"] = cmd_generations_switch,
	["options"] = cmd_options,
	["sync"] = cmd_sync,
	["update"] = cmd_update,
	["upgrade"] = cmd_upgrade,
}

-- Execution
if arg[1] == "--complete-generations" then
	complete_generations()
end

local parser = argparse("nixos", "NixOS system management helper")
	:command_target("command")
	:require_command(true)

parser:command("generations", "List system generations")

parser:command("generations-delete", "Delete system generations (e.g., old, +5, 41 42)")
	:argument("targets", "Generation numbers, 'old', or '+N'")
	:args("*")

parser:command("generations-switch", "Switch system generation (e.g., 42)")
	:argument("generation", "Target generation number")
	:args("?")

parser:command("options", "Query NixOS configuration options")
	:argument("path", "NixOS option path (e.g., services.openssh.enable)")
	:args("?")

local sync = parser:command("sync", "Copy project configuration files to /etc/nixos")
sync:option("-f --from", "Source configuration directory", DEFAULT_SRC)

local function add_rebuild_options(cmd_parser)
	cmd_parser:option("-f --from", "Source configuration directory", DEFAULT_SRC)
	cmd_parser:flag("--no-sync", "Skip copying files from project directory before rebuilding")
	cmd_parser:flag("--show-trace", "Pass --show-trace to nixos-rebuild")
	cmd_parser:flag("--install-bootloader", "Pass --install-bootloader to nixos-rebuild")
	cmd_parser:argument("extra", "Extra flags passed to nixos-rebuild"):args("*")
end

add_rebuild_options(parser:command("update", "Sync config, update channels, and run rebuild boot"))
add_rebuild_options(parser:command("upgrade", "Sync config, update channels, and run rebuild switch"))

local args = parser:parse()
commands[args.command](args)
