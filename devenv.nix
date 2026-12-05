{ config, pkgs, ... }:
let
  instanceId = builtins.substring 0 12 (
    builtins.hashString "sha256" config.devenv.root
  );
  apiHostname = "api.fortune-pies-${instanceId}.localhost";
  # convco 0.7.2 requires the experimental SHA-256 build of libgit2.
  convco = pkgs.convco.overrideAttrs (previous: {
    preBuild = (previous.preBuild or "") + ''
      unset LIBGIT2_NO_VENDOR
    '';
  });
in
{
  languages.rust.enable = true;

  packages = with pkgs; [
    sqlx-cli xh prek convco mdformat shfmt shellcheck
    gnupg pass fzf zstd secretspec
  ] ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ wl-clipboard ];

  services.postgres = {
    enable = true;
    listen_addresses = "127.0.0.1";
    port = 5432;
    hbaConf = ''
      local all all trust
      host pies all 127.0.0.1/32 scram-sha-256
      host all all 127.0.0.1/32 reject
    '';
    initialDatabases = [
      { name = "pies"; user = "pies"; }
    ];
  };

  env.DATABASE_URL = "postgresql://pies@127.0.0.1:${toString config.env.PGPORT}/pies";
  process.proxy.enable = true;
  env.API_URL = "http://${apiHostname}";
  env.SQLX_OFFLINE = "true";
  profiles.staging.module.env = {
    SECRETSPEC_PROFILE = "staging";
    DATABASE_URL = pkgs.lib.mkForce "postgresql://pies_staging@127.0.0.1:${toString config.env.PGPORT}/pies";
  };

  env.PORT = toString config.processes.api.ports.http.value;

  scripts.fmt.exec = "bash ${pkgs.lib.escapeShellArg "${config.devenv.root}/scripts/quality.sh"} fmt";
  scripts.chk.exec = "bash ${pkgs.lib.escapeShellArg "${config.devenv.root}/scripts/quality.sh"} chk";

  # The readiness probe uses the administrative Unix socket before passwords are configured.
  processes.postgres.ready.exec = pkgs.lib.mkForce ''
    test -f "$PGDATA/.devenv_initialized" &&
      psql -X -w -h ${pkgs.lib.escapeShellArg config.services.postgres.settings.unix_socket_directories} \
        -d template1 -c 'SELECT 1' > /dev/null
  '';

  tasks."app:migrate" = {
    exec = ''secretspec run --profile "''${SECRETSPEC_PROFILE:-development}" -- sqlx migrate run'';
    after = [ "devenv:processes:postgres@ready" ];
  };

  processes.api = {
    exec = ''secretspec run --profile "''${SECRETSPEC_PROFILE:-development}" -- cargo run --locked'';
    after = [ "app:migrate" ];
    proxy.hostname = apiHostname;
    ports.http.allocate = 3000;
    env.PORT = toString config.processes.api.ports.http.value;
  };
}
