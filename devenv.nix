{ config, pkgs, ... }:
{
  languages.rust.enable = true;

  packages = [ pkgs.sqlx-cli ];

  services.postgres = {
    enable = true;
    initialDatabases = [{ name = "prediction_pies"; }];
  };

  env.DATABASE_URL = "postgresql:///prediction_pies?host=${config.env.PGHOST}";
}
