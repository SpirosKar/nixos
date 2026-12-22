{ lib
, stdenvNoCC
, lua
}:
let
	inherit (lib.strings) join;
	luaEnv = lua.withPackages (ps: [ ps.argparse ]);
	scriptContent = join "\n" [
		"#!${luaEnv}/bin/lua"
		(builtins.readFile ./nixos.lua)
	];
in
stdenvNoCC.mkDerivation {
	pname = "nixos-helper";
	version = "1.0.0";

	dontUnpack = true;

	passAsFile = [ "scriptContent" ];
	inherit scriptContent;

	installPhase = join "\n" [
		"runHook preInstall"
		"install -Dm755 \"$scriptContentPath\" \"$out/bin/nixos\""
		"install -Dm644 ${./completion.bash} \"$out/share/bash-completion/completions/nixos\""
		"install -Dm644 ${./completion.zsh} \"$out/share/zsh/site-functions/_nixos\""
		"install -Dm644 ${./completion.fish} \"$out/share/fish/vendor_completions.d/nixos.fish\""
		"runHook postInstall"
	];

	meta = {
		description = "NixOS system management helper CLI with cross-shell completions";
		platforms = lib.platforms.linux;
	};
}
