{ ... }:

{
  # Automount USB sticks/drives (via udisks2) as soon as they are plugged in.
  # They show up in Thunar's sidebar and under /run/media/$USER/.
  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;   # desktop notification via mako
    tray = "auto";   # tray icon in waybar only while a device is connected
    settings.program_options.file_manager = "thunar";
  };
}
