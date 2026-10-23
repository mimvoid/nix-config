{ inputs, pkgs, ... }:

{
  imports = [ inputs.nix-minecraft.nixosModules.minecraft-servers ];
  nixpkgs.overlays = [ inputs.nix-minecraft.overlay ];

  services.minecraft-servers = {
    enable = true;
    eula = true;

    servers.dappled-cherry = {
      enable = true;
      package = pkgs.fabricServers.fabric-26_3.override { jre_headless = pkgs.jdk25_headless; };

      whitelist = {
        mimiisol = "3d7c18e1-d517-4917-9014-81771016c3cd";
        XeroAegis = "c1effacd-7189-4fca-9a79-03afaa653a41";
      };
      operators = {
        mimiisol = "3d7c18e1-d517-4917-9014-81771016c3cd";
        XeroAegis = "c1effacd-7189-4fca-9a79-03afaa653a41";
      };

      symlinks =
        let
          modpack = pkgs.fetchModrinthModpack {
            src = ./minecraft-dc-modpack.mrpack;
            packHash = "sha256-hGwq9Uo1F1My8RhOWEY28ne8e+O6pWH8J8gzG///5ns=";
          };
        in
        {
          mods = "${modpack}/mods";
        };

      serverProperties = {
        server-port = 25565;
        motd = "Dappled Cherry";
        gamemode = "survival";
        difficulty = "easy";
        max-players = 5;
        white-list = true;
        allow-flight = true;
        enforce-whitelist = true;
      };
    };
  };
}
