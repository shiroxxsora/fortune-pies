{ config, pkgs, ... }:
{
  languages.rust.enable = true;

  packages = with pkgs; [ sqlx-cli xh ];

  services.postgres = {
    enable = true;
    listen_addresses = "127.0.0.1";
    port = 5432;
    initialDatabases = [
      { name = "pies"; user = "pies"; pass = "pies"; }
    ];
  };

  env.DATABASE_URL = "postgresql://pies:pies@127.0.0.1:${toString config.env.PGPORT}/pies";
  env.PORT = toString config.processes.api.ports.http.value;

  tasks."app:migrate" = {
    exec = "sqlx migrate run";
    after = [ "devenv:processes:postgres@ready" ];
  };

  processes.api = {
    exec = "cargo run --locked";
    after = [ "app:migrate" ];
    ports.http.allocate = 3000;
    env.PORT = toString config.processes.api.ports.http.value;
  };
}
