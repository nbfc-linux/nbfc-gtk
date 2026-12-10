#!/usr/bin/python3

import os
import sys
import argparse
import threading

import gi
gi.require_version("Gtk", "4.0")
from gi.repository import Gtk, GLib, GObject, Gio

#include errors.py
#include version.py
#include nbfc_client.py
#include root_worker.py
#include subprocess_worker.py
#include common.py
#include gtk_common.py

class Globals(GObject.GObject):
    __gsignals__ = {
        "restart_service":      (GObject.SignalFlags.RUN_FIRST, None, (int,)),
        "model_config_changed": (GObject.SignalFlags.RUN_FIRST, None, ()),
    }

    is_root = (os.geteuid() == 0)
    nbfc_client = None

    def __init__(self):
        super().__init__()

    def init(self):
        self.nbfc_client = NbfcClient()

    def set_model_config(self, model_config):
        '''
        Save `model_config` to the service configuration file.

        This may raise an exception.
        '''

        service_config = self.nbfc_client.get_service_config()

        old_model_config = service_config.get('SelectedConfigId', '')

        service_config['SelectedConfigId'] = model_config

        self.nbfc_client.set_service_config(service_config)

        if old_model_config != model_config:
            GLib.idle_add(self.emit, "model_config_changed")

    def set_model_config_and_restart(self, model_config, read_only):
        '''
        Save `model_config` to the service configuration file and restart
        the service.

        This may raise an exception.
        '''

        self.set_model_config(model_config)
        GLib.idle_add(self.emit, "restart_service", read_only)

GLOBALS = Globals()
VERSION = "0.5.0"
REQUIRED_NBFC_VERSION = '0.4.0'
GITHUB_URL = 'https://github.com/nbfc-linux/nbfc-linux'

#include widgets/about_widget.py
#include widgets/apply_buttons_widget.py
#include widgets/service_control_widget.py
#include widgets/basic_config_widget.py
#include widgets/rate_configs_help_widget.py
#include widgets/rate_configs_widget.py
#include widgets/fan_widget.py
#include widgets/fan_control_widget.py
#include widgets/sensor_widget.py
#include widgets/sensors_widget.py
#include widgets/update_widget.py
#include widgets/main_window.py
#include widgets/early_error_window.py

argp = argparse.ArgumentParser(
    prog='nbfc-gtk',
    description='Gtk-based GUI for NBFC-Linux')

argp.add_argument('--version', action='version', version=f'%(prog)s {VERSION}')

# Hidden: internal mode used by the root worker (see root_worker.py)
argp.add_argument('--root-worker', action='store_true', help=argparse.SUPPRESS)
argp.add_argument('--worker-socket', help=argparse.SUPPRESS)

grp = argp.add_argument_group(title='Widgets')

grp.add_argument('--service',
    help='Start with service widget',
    dest='widget', action='store_const', const='service')

grp.add_argument('--fans',
    help='Start with fans widget',
    dest='widget', action='store_const', const='fans')

grp.add_argument('--basic',
    help='Start with basic configuration widget',
    dest='widget', action='store_const', const='basic')

grp.add_argument('--rated',
    help='Start with rated configurations widget',
    dest='widget', action='store_const', const='rated')

grp.add_argument('--sensors',
    help='Start with sensors widget',
    dest='widget', action='store_const', const='sensors')

grp.add_argument('--update',
    help='Start with update widget',
    dest='widget', action='store_const', const='update')

opts = argp.parse_args()

if opts.root_worker:
    root_worker_main(opts.worker_socket)
    sys.exit(0)

class App(Gtk.Application):
    def __init__(self):
        super().__init__()

    def do_activate(self):

        # =====================================================================
        # Initialize globals
        # =====================================================================

        try:
            GLOBALS.init()
        except Exception as e:
            win = EarlyErrorWindow(self, "Error", str(e))
            win.present()
            return

        # =====================================================================
        # Get current version of NBFC-Linux
        # =====================================================================

        try:
            current_version = GLOBALS.nbfc_client.get_version()
        except Exception as e:
            win = EarlyErrorWindow(self, "Error", f"Could not get version of NBFC client: {e}")
            win.present()
            return

        # =====================================================================
        # Check for required version
        # =====================================================================

        if make_version_tuple(current_version) < make_version_tuple(REQUIRED_NBFC_VERSION):
            errmsg = f'''\
NBFC-Linux version <b>{REQUIRED_NBFC_VERSION}</b> or newer is required to run this program.

You can get the latest version from <a href="{GITHUB_URL}">GitHub.com</a>'''
            win = EarlyErrorWindow(self, "Version Error", "")
            win.set_markup(errmsg)
            win.present()
            return

        # =====================================================================
        # Finally run the app
        # =====================================================================

        win = MainWindow(self)

        if opts.widget is not None:
            win.setTabById(opts.widget)

        win.present()

app = App()
app.run()
