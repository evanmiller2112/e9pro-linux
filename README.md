# Solakaka E9 PRO on Linux

Configure the Solakaka E9 PRO mouse from Linux using the vendor's official web driver:
<https://driver.yuandaxin-tech.com/HYX/E9PRO/#/>

## The problem

The web driver uses **WebHID**. On Linux, the mouse's `/dev/hidraw*` nodes are owned by root
with mode `0600` by default, so the browser can't open them. The page lists the device,
but connecting fails with:

```
NotAllowedError: Failed to open the device.
```

## The fix

A udev rule that gives the logged-in user access (via `uaccess`) to the mouse's hidraw nodes.

| Vendor ID | Product ID | Notes |
|-----------|------------|-------|
| `04f3` (Elan / "Yuan Da Xin") | `026f` | Seen on USB as `E9PRO` |
| `04f3` | `026e` | Also recognized by the web driver |

## Install

```bash
git clone <this repo>
cd <repo>
./install.sh
```

Then:

1. Unplug the mouse or its dongle, then plug it back in.
2. Open a **Chromium-based** browser (Chrome, Chromium, Brave, Edge). Firefox doesn't support WebHID.
3. Go to the web driver, click connect, and pick **E9PRO**.

### Manual install

```bash
sudo cp 70-e9pro.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=hidraw
```

## Check that it worked

```bash
for h in /sys/class/hidraw/hidraw*; do
  grep -qiE 'HID_ID=.*000004F3:0000026[EF]' "$h/device/uevent" || continue
  n=$(basename "$h"); echo "$n: $(stat -c '%a %U' /dev/$n)"; getfacl -p "/dev/$n" | grep '^user:'
done
```

You should see mode `660` and a `user:<you>:rw-` ACL entry.

## Tested on

- Bazzite 45 (Fedora 45 Kinoite base), kernel 7.3
- Chromium 158 (Flatpak `org.chromium.Chromium`)
- Mouse connected over USB as `04f3:026f`. The web driver connected and could configure the mouse.

## Notes

- **Flatpak browsers:** The Flatpak builds of Chromium and Ungoogled Chromium have `devices=all`
  by default, so they work without any extra steps. If another Flatpak browser doesn't, run
  `flatpak override --user --device=all <app-id>`.
- **Immutable distros:** On Bazzite, Silverblue and Kinoite, `/etc` is writable, so the rule
  stays after updates.

## Uninstall

```bash
./uninstall.sh
```
