NBFC-Gtk - GUI for NBFC-Linux
=============================

**nbfc-gtk** is a simple Gtk-based graphical user interface for [nbfc-linux](https://github.com/nbfc-linux/nbfc-linux).

Installation
------------

- Arch Linux:
  - Packages is available via the Arch User Repository:
    - `yay -S nbfc-gtk`
  - Or manually:
    - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/arch-linux-nbfc-gtk-git-1.1.0-1-any.pkg.tar.zst)
    - Install package: `pacman -U ./arch-linux-nbfc-gtk-git-1.1.0-1-any.pkg.tar.zst`
- Void Linux:
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/void-nbfc-gtk-1.1.0_1.x86_64.xbps)
  - Install package: `sudo xbps-rindex -a ./void-nbfc-gtk-1.1.0_1.x86_64.xbps && sudo xbps-install -y -R . void-nbfc-gtk-1.1.0_1.x86_64.xbps`
- Alpine Linux:
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/alpine-nbfc-gtk-1.1.0-r0.apk)
  - Install package: `sudo apk add --allow-untrusted ./alpine-nbfc-gtk-1.1.0-r0.apk`

- Debian / Ubuntu:
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/ubuntu-resolute-nbfc-gtk_1.1.0_amd64.deb)
  - Install package: `apt install ./ubuntu-resolute-nbfc-gtk_1.1.0_amd64.deb`

- Fedora:
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/fedora-45-nbfc-gtk-1.1.0-1.noarch.rpm)
  - Install package: `dnf install ./fedora-45-nbfc-gtk-1.1.0-1.noarch.rpm`

- OpenSuse (Tumbleweed)
  - [Download Latest Version 1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/opensuse-nbfc-gtk-1.1.0-1.noarch.rpm)
  - Install package: `zypper install ./opensuse-nbfc-gtk-1.1.0-1.noarch.rpm`

- In general:
  - make && sudo make install

Usage
-----

Run `nbfc-gtk` as a normal user. Actions that require root privileges
(starting/stopping the service, saving the configuration, updating model
configurations) are carried out by a privileged helper process that is started
once via `pkexec`, so you only need to enter your password the first time you
trigger such an action.

This requires `polkit` and a running Polkit authentication agent in your
desktop session. If authentication fails, install your distribution's Polkit
agent (e.g. `polkit-gnome`), or as a fallback run `sudo nbfc-gtk`.

For **controlling** the fans, no root privileges are needed.

Screenshots
-----------

![Screenshot NBFC-Gtk Service control](http://nbfc-linux.github.io/img/nbfc-gtk/nbfc-gtk-service.png)

![Screenshot NBFC-Gtk Fan Control](http://nbfc-linux.github.io/img/nbfc-gtk/nbfc-gtk-fans.png)

![Screenshot NBFC-Gtk Basic Configuration](http://nbfc-linux.github.io/img/nbfc-gtk/nbfc-gtk-basic.png)

![Screenshot NBFC-Gtk Sensor Configuration](http://nbfc-linux.github.io/img/nbfc-gtk/nbfc-gtk-sensors.png)

![Screenshot NBFC-Gtk Update](http://nbfc-linux.github.io/img/nbfc-gtk/nbfc-gtk-update.png)

