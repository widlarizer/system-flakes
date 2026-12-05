# copyparty file server on http://nas.local:3923
#
# Anyone on the network can read and upload to /home/emil without logging in,
# same as the rootless docker container this replaces.
{ pkgs, ... }:
let
  conf = pkgs.writeText "copyparty.conf" ''
    [global]
      p: 3923
      hist: /var/lib/copyparty/hist
      e2dsa  # index files for search
      e2ts   # index media tags
      no-robots
      q

    [/]
      /home/emil
      accs:
        rw: *
  '';
in
{
  systemd.services.copyparty = {
    description = "copyparty file server";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    path = [ pkgs.ffmpeg-headless ];
    serviceConfig = {
      User = "emil";
      Group = "users";
      StateDirectory = "copyparty";
      StateDirectoryMode = "0700";
      ExecStart = "${pkgs.copyparty}/bin/copyparty -c ${conf}";
      Restart = "on-failure";
      RestartSec = 5;
      NoNewPrivileges = true;
      PrivateTmp = true;
      ProtectSystem = "strict";
      ReadWritePaths = [ "/home/emil" ];
    };
  };

  # Advertise over mDNS so it shows up as nas.local service
  services.avahi.extraServiceFiles.copyparty = ''
    <?xml version="1.0" standalone='no'?>
    <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
    <service-group>
      <name replace-wildcards="yes">copyparty on %h</name>
      <service>
        <type>_http._tcp</type>
        <port>3923</port>
      </service>
    </service-group>
  '';
}
