{ config, pkgs, ... }:
{
  languages.rust.enable = true;

  packages = with pkgs; [ sqlx-cli xh ];

  services.postgres = {
    enable = true;
    initialDatabases = [{ name = "prediction_pies"; }];
  };

  env.DATABASE_URL = "postgresql:///prediction_pies?host=${config.env.PGHOST}";
  env.APP_ADDR = "127.0.0.1:3000";
}
