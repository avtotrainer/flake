{ config, lib, pkgs, ... }:

{
  # ----------------------------------------
  # WSL hardware abstraction
  # ----------------------------------------

  # boot.isContainer აქ არ იწერება: NixOS-WSL kernel/initrd/bootloader-ს თავად გამორთავს.
  # isContainer = true WSL-ზე udev-ს თიშავს და resolv.conf-ს "host"-ისგან ელის — ეს WSL-ისთვის არასწორია.

  # systemd cgroup v2 გამოიყენება დეფოლტად (არ ვეხებით)
  # systemd.enableUnifiedCgroupHierarchy — REMOVED (obsolete)

  # Clock / RTC irrelevant WSL-ში
  time.hardwareClockInLocalTime = false;

  # Console / kernel noise მინიმუმამდე
  boot.kernel.sysctl = {
    "kernel.printk" = "3 3 3 3";
  };
}

