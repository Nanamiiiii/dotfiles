{ lib, ... }:
{
  services.desktopManager.budgie.enable = true;

  # Use Budgie's session-specific nm-applet autostart entry.
  programs.nm-applet.enable = lib.mkForce false;

  # Budgie starts its own polkit agent.
  systemd.user.services.polkit-gnome-authentication-agent-1.enable = lib.mkForce false;
}
