# A drop-off FTP server for the Xerox B215's "Scan to Network" feature.
#
# A plain FTP, kept as small a target as possible:
#
#   * only `ftpUser` may log in, and it is chrooted into `scanDir`,
#   * only the printer's address may reach the FTP ports,
{
  pkgs,
  vars,
  ...
}:
let
  ftpUser = "scan-ftp";

  scanDir = "/media/${vars.mainUsername}/Data/Scans";

  printerAddress = "192.168.1.2";

  # Passive mode picks a port from this range; the default range is "anything
  # above 1024", which cannot be firewalled off.
  passivePorts = {
    from = 51000;
    to = 51099;
  };
in
{
  users.users.${ftpUser} = {
    isSystemUser = true;
    group = ftpUser;
    description = "Xerox B215 scan drop-off";

    # The chroot and the upload target.
    home = scanDir;
    createHome = false;

    shell = "${pkgs.shadow}/bin/nologin";

    hashedPassword = "$y$j9T$bKtc2tgJ8as4D.TTkdqA61$ovJFSdpkvV9lr87LiTvj2fdge2uuCYqTKXWjHxdwNk5";
  };

  users.groups.${ftpUser} = { };

  # Setgid + group-writable so that scans land in the main user's group and
  # stay editable from the desktop, while the FTP account owns the directory
  # it is locked into.
  systemd.tmpfiles.rules = [
    "d ${scanDir} 2775 ${ftpUser} users - -"
  ];

  services.vsftpd = {
    enable = true;

    localUsers = true;
    writeEnable = true;

    # `userlistDeny` stays false, which turns the list into a whitelist.
    userlistEnable = true;
    userlist = [ ftpUser ];

    # Lock the session into the home directory, which is also where the
    # printer writes, hence the writeable chroot.
    chrootlocalUser = true;
    allowWriteableChroot = true;

    extraConfig = ''
      # Uploads readable and writeable by the "users" group, see the tmpfiles
      # rule above.
      local_umask=002

      pasv_min_port=${toString passivePorts.from}
      pasv_max_port=${toString passivePorts.to}

      # Older Xerox firmware falls back to active mode and expects the data
      # connection to come from port 20.
      connect_from_port_20=YES

      # Don't keep half-written scans around after a failed transfer.
      delete_failed_uploads=YES

      # Transfers show up in the journal (the module already turns on syslog).
      xferlog_enable=YES
    '';
  };

  # Without this, PAM falls through to /etc/pam.d/other, which denies
  # everything, and every login fails with "530 Login incorrect".
  security.pam.services.vsftpd = { };

  # Don't expose it to the rest of the network, only the printer.
  networking.firewall = {
    extraCommands = ''
      iptables -I nixos-fw -p tcp -s ${printerAddress} --dport 21 -j nixos-fw-accept
      iptables -I nixos-fw -p tcp -s ${printerAddress} \
        --dport ${toString passivePorts.from}:${toString passivePorts.to} -j nixos-fw-accept
    '';

    extraStopCommands = ''
      iptables -D nixos-fw -p tcp -s ${printerAddress} --dport 21 -j nixos-fw-accept || true
      iptables -D nixos-fw -p tcp -s ${printerAddress} \
        --dport ${toString passivePorts.from}:${toString passivePorts.to} -j nixos-fw-accept || true
    '';
  };
}
