{ config, pkgs, lib, ... }:
let
  rubyEnv = pkgs.sure.rubyEnv or (pkgs.bundlerEnv {
    name = "sure-ruby-env-${pkgs.sure.version}";
    ruby = pkgs.ruby_3_4;
    inherit (pkgs.sure) version;
    gemdir = pkgs.sure.src;
    gemset = "${pkgs.path}/pkgs/by-name/su/sure/rubyEnv/gemset.nix";
  });
  domain = "ass.tail3764a7.ts.net";
  port = 8443;
in
{
  imports = [ ../../modules/sure.nix ];

  services.sure = {
    enable = true;
    package = pkgs.sure.overrideAttrs (old: {
      passthru = old.passthru // { inherit rubyEnv; };
    });
    localDomain = domain;
    configureNginx = false;
    forceSSL = true;
    sidekiqThreads = 2;
    environment = {
      RAILS_MAX_THREADS = "3";
      APP_DOMAIN = "${domain}:${toString port}";
    };
  };

  services.postgresqlBackup = {
    enable = true;
    databases = [ "sure" ];
  };

  systemd.services.tailscale-serve-sure = {
    after = [ "tailscaled.service" "sure-web.service" ];
    wants = [ "tailscaled.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      Restart = "on-failure";
      RestartSec = 10;
      ExecStart = "${lib.getExe config.services.tailscale.package} serve --bg --https=${toString port} http://127.0.0.1:${toString config.services.sure.webPort}";
    };
  };
}
