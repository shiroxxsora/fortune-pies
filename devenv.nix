{ config, pkgs, ... }:
let
  instanceId = builtins.substring 0 12 (
    builtins.hashString "sha256" config.devenv.root
  );
  apiHostname = "api.fortune-pies-${instanceId}.localhost";
in
{
  languages.rust.enable = true;

  packages = with pkgs; [ sqlx-cli xh prek convco mdformat shfmt shellcheck ];

  services.postgres = {
    enable = true;
    listen_addresses = "127.0.0.1";
    port = 5432;
    initialDatabases = [
      { name = "pies"; user = "pies"; pass = "pies"; }
    ];
  };

  env.DATABASE_URL = "postgresql://pies:pies@127.0.0.1:${toString config.env.PGPORT}/pies";
  process.proxy.enable = true;
  env.API_URL = "http://${apiHostname}";
  env.PORT = toString config.processes.api.ports.http.value;

  scripts.fmt.exec = "bash ${pkgs.lib.escapeShellArg "${config.devenv.root}/scripts/quality.sh"} fmt";
  scripts.chk.exec = "bash ${pkgs.lib.escapeShellArg "${config.devenv.root}/scripts/quality.sh"} chk";

  tasks."app:migrate" = {
    exec = "sqlx migrate run";
    after = [ "devenv:processes:postgres@ready" ];
  };

  processes.api = {
    exec = "cargo run --locked";
    after = [ "app:migrate" ];
    proxy.hostname = apiHostname;
    ports.http.allocate = 3000;
    env.PORT = toString config.processes.api.ports.http.value;
  };
}
