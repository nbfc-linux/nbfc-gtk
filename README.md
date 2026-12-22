NBFC-Gtk - GUI for NBFC-Linux
=============================

**nbfc-gtk** is a simple Gtk-based graphical user interface for [nbfc-linux](https://github.com/nbfc-linux/nbfc-linux).

Installation
------------

| Operating System        | Download                       | Command                                                                            |
|-------------------------|--------------------------------|------------------------------------------------------------------------------------
| Arch Linux              | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/arch-linux-nbfc-gtk-git-1.1.0-1-any.pkg.tar.zst)       | `sudo pacman -U ./arch-linux-nbfc-gtk-git-1.1.0-1-any.pkg.tar.zst`                                             |
| Debian Trixie           | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/debian-trixie-nbfc-gtk_1.1.0_amd64.deb)   | `sudo apt install ./debian-trixie-nbfc-gtk_1.1.0_amd64.deb`                                       |
| Debian Bookworm         | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/debian-bookworm-nbfc-gtk_1.1.0_amd64.deb) | `sudo apt install ./debian-bookworm-nbfc-gtk_1.1.0_amd64.deb`                                     |
| Ubuntu Resolute         | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/ubuntu-resolute-nbfc-gtk_1.1.0_amd64.deb) | `sudo apt install ./ubuntu-resolute-nbfc-gtk_1.1.0_amd64.deb`                                     |
| Ubuntu Noble            | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/ubuntu-noble-nbfc-gtk_1.1.0_amd64.deb)    | `sudo apt install ./ubuntu-noble-nbfc-gtk_1.1.0_amd64.deb`                                        |
| Ubuntu Jammy            | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/ubuntu-jammy-nbfc-gtk_1.1.0_amd64.deb)    | `sudo apt install ./ubuntu-jammy-nbfc-gtk_1.1.0_amd64.deb`                                        |
| Linux Mint 22 (Wilma)   | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/linux-mint-22-nbfc-gtk_1.1.0_amd64.deb)   | `sudo apt install ./linux-mint-22-nbfc-gtk_1.1.0_amd64.deb`                                       |
| Linux Mint 21 (Vanessa) | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/linux-mint-21-nbfc-gtk_1.1.0_amd64.deb)   | `sudo apt install ./linux-mint-21-nbfc-gtk_1.1.0_amd64.deb`                                       |
| Fedora 45               | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/fedora-45-nbfc-gtk-1.1.0-1.noarch.rpm)       | `sudo dnf install ./fedora-45-nbfc-gtk-1.1.0-1.noarch.rpm`                                           |
| Fedora 44               | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/fedora-44-nbfc-gtk-1.1.0-1.noarch.rpm)       | `sudo dnf install ./fedora-44-nbfc-gtk-1.1.0-1.noarch.rpm`                                           |
| Fedora 43               | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/fedora-43-nbfc-gtk-1.1.0-1.noarch.rpm)       | `sudo dnf install ./fedora-43-nbfc-gtk-1.1.0-1.noarch.rpm`                                           |
| OpenSuse (Tumbleweed)   | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/opensuse-nbfc-gtk-1.1.0-1.noarch.rpm)        | `sudo zypper install ./opensuse-nbfc-gtk-1.1.0-1.noarch.rpm`                                         |
| Void Linux              | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/void-nbfc-gtk-1.1.0_1.x86_64.xbps)            | `sudo xbps-rindex -a ./void-nbfc-gtk-1.1.0_1.x86_64.xbps && sudo xbps-install -y -R . void-nbfc-gtk-1.1.0_1.x86_64.xbps` |
| Alpine Linux            | [1.1.0](https://github.com/nbfc-linux/nbfc-gtk/releases/download/1.1.0/alpine-nbfc-gtk-1.1.0-r0.apk)          | `sudo apk add --allow-untrusted ./alpine-nbfc-gtk-1.1.0-r0.apk`                                |

- Arch Linux: Packages is available via the Arch User Repository: `yay -S nbfc-gtk`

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



