# Enable clipboard sharing with an Arch VM

## On the laptop

Arch packages QEMU’s SPICE and video devices separately. The desktop installer includes all eight [host packages](../../packages/kvm.txt). To add them to an existing Arch host, run:

```sh
sudo pacman -S --needed qemu-ui-spice-core qemu-chardev-spice qemu-audio-spice spice-gtk \
  qemu-hw-display-virtio-vga qemu-hw-display-virtio-gpu qemu-hw-display-virtio-gpu-pci \
  qemu-hw-display-qxl
```

If libvirt still reports “spice graphics are not supported with this QEMU”, check that `qemu-ui-spice-core` is installed. For “does not support video model 'virtio'”, check the three Virtio display packages above. If the packages are present, close virt-manager and refresh libvirt’s cached QEMU capabilities. For this repo’s `libvirtd.service` setup, run on the host:

```sh
sudo systemctl stop libvirtd.service libvirtd.socket libvirtd-ro.socket libvirtd-admin.socket
sudo find /var/cache/libvirt/qemu/capabilities -maxdepth 1 -type f -name '*.xml' -delete
sudo systemctl start libvirtd.service
```

On a host using modular libvirt daemons, restart the QEMU daemon with `sudo systemctl restart virtqemud.service`. Reopen virt-manager after the refresh.

## Configure the powered-off VM

Shut down the guest, open its window in Virtual Machine Manager, and select **View → Details**.

1. Select the **Display** device. Set its type to **Spice server** and apply any change. Clipboard sharing is enabled by default. If the display XML contains `<clipboard copypaste="no"/>`, change the value to `yes` and apply. To edit XML in virt-manager, enable XML editing under **Edit → Preferences**.
2. Select **Video**, choose **Virtio**, and apply. Use **QXL** as a fallback.
3. Look for a **Channel** with target name `com.redhat.spice.0` and type **spicevmc**. If it is missing, select **Add Hardware → Channel**, choose **Spice agent (spicevmc)**, set the name to `com.redhat.spice.0`, and select **Finish**.
4. Start the guest and open its graphical console in virt-manager.

## Inside the Arch guest

Install the agent from a guest terminal:

```sh
sudo pacman -S --needed spice-vdagent
```

If you have this repository in the guest, you can run the [guest setup helper](../../scripts/post-install/vm-clipboard/setup-arch-guest.sh) from the checkout root for the same installation:

```sh
./scripts/post-install/vm-clipboard/setup-arch-guest.sh
```

Log out of XFCE and sign back in, or reboot the guest. XFCE starts the user agent through `/etc/xdg/autostart/spice-vdagent.desktop`. The system daemon uses socket activation. A “no installation config” message from `systemctl enable spice-vdagentd.socket` is expected.

## Test and troubleshoot

Open the guest console in virt-manager or virt-viewer. Copy `from laptop` in a graphical text editor on the laptop and paste it into an editor in the guest. Then copy `from guest` in the guest and paste it into the laptop editor.

For automatic guest resizing in virt-manager, enable **View → Scale Display → Auto resize VM with window** if available. **Resize to VM** fits the viewer window to the guest’s current resolution.

If either direction fails, run these checks in a terminal in the guest's graphical session:

```sh
ls /dev/virtio-ports/com.redhat.spice.0
systemctl status spice-vdagentd.socket
pgrep -a spice-vdagent
journalctl -b -u spice-vdagentd.service
```

If the port is missing, shut down the guest and recheck the channel in virt-manager. If the socket is inactive, run `sudo systemctl start spice-vdagentd.socket`. With the console connected and XFCE signed in, look for both `spice-vdagentd` and `spice-vdagent` in the process list. If the user agent is missing, run `spice-vdagent` in the guest terminal and retry. To fix startup on subsequent logins, enable its entry under **Settings → Session and Startup → Application Autostart**, or add the command there if the entry is missing. Clipboard integration depends on the guest session. If the agent is running and sharing still fails under Wayland, retry in an X11 guest session if available. [SPICE user manual](https://www.spice-space.org/spice-user-manual.html)
