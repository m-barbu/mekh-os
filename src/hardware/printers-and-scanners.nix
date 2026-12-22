{
  pkgs,
  vars,
  ...
}:
{
  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Configure printers
  hardware.printers = {
    ensureDefaultPrinter = "XEROX_B215";
    ensurePrinters = [
      {
        name = "XEROX_B215";
        # IPP is now the new universal standard. PostScript based printing has become obsolete.
        # Note: lpadmin queries the printer when the queue is created, so it
        # has to be reachable for that; see the ensure-printers timer below.
        deviceUri = "ipp://192.168.1.2/ipp/print";
        model = "everywhere";

        description = "Xerox B215 Multifunctional Printer";
        location = "Living Room";

        # Options passed to lpadmin, which can be listed with
        # `lpoptions -l -p <printer-name>`
        ppdOptions = {
          PageSize = "A4";
          Duplex = "DuplexNoTumble";
        };
      }
    ];
  };

  # ensure-printers runs once at boot and fails if the printer is off (or the
  # network isn't up yet). Keep retrying it until it succeeds; once it does,
  # RemainAfterExit keeps the unit active and the timer stops firing.
  # (Restart=on-failure would instead hold up boot and nixos-rebuild switch.)
  systemd.timers.ensure-printers = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "1min";
      OnUnitInactiveSec = "1min";
    };
  };

  # Configure scanners
  hardware.sane = {
    enable = true;

    # Prefer airscan over the default backend...
    # Which doesn't support brightness tweaks for my Xerox B215 machine.
    extraBackends = [ pkgs.sane-airscan ];
    disabledDefaultBackends = [ "escl" ];
  };

  # mDNS, so sane-airscan can discover the network scanner (and .local names
  # resolve).
  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };

  users.users.${vars.mainUsername}.extraGroups = [
    "scanner"
    "lp"
  ];
}
