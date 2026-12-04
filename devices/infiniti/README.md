# OnePlus 15 (infiniti)

The phone runs Debian trixie on a mainline-based kernel, booted from RAM
(`fastboot boot`) with its root on UFS. Denial comes from the Debian
packages at packages.denialwm.org; this directory holds what the phone adds
on top of them. `install` copies it, with the parts of `image/rootfs` a
Debian root can use, into a root filesystem.

| File | What it does |
|---|---|
| `rootfs/usr/lib/systemd/system/denial.service.d/50-infiniti.conf` | the display and GPU nodes, the output config, the terminal |
| `rootfs/usr/lib/systemd/system/denial.service.d/60-mesa-op15.conf` | Mesa from upstream main in /opt/mesa-op15, until a Debian Mesa has the Turnip fix Denial's Vulkan renderer needs; delete it then |
| `rootfs/usr/share/infiniti/outputs.conf` | the panel |
| `rootfs/usr/lib/systemd/system/infiniti-bdaddr.service`, `rootfs/usr/lib/udev/rules.d/80-infiniti-bdaddr.rules` | the WCN7860 Bluetooth controller has no address of its own and comes up unconfigured: set the phone's address from `/etc/infiniti/bdaddr` (one line, `XX:XX:XX:XX:XX:XX`, read from Android once: `adb shell settings get secure bluetooth_address`); without the file Bluetooth stays off |
| `rootfs/usr/lib/systemd/system/infiniti-adsp.service` | starts the ADSP once the root filesystem holds its firmware: the built-in remoteproc driver asks for it before that |
| `rootfs/usr/lib/systemd/system/hexagonrpcd.service.d/50-infiniti.conf` | starts hexagonrpcd after the ADSP and its FastRPC node: right after the ADSP, the sensors PD refuses the attach |
| `rootfs/usr/lib/systemd/system/infiniti-odm.service`, `rootfs/usr/lib/infiniti/stock-odm` | mounts the stock `odm` from `super` read-only at `/run/infiniti/odm`, for the ADSP's speaker protection modules |
| `rootfs/usr/lib/systemd/system/fastrpc-dsp-partition.service.d/infiniti.conf` | waits for the `dsp_a` label, which udev makes after the root is mounted |
| `rootfs/usr/lib/systemd/system/infiniti-speaker-topology.service`, `rootfs/usr/lib/infiniti/speaker-topology` | builds the speaker topology from the stock ACDB and calibration on the first start, and picks the one the kernel loads |
| `rootfs/usr/lib/systemd/system/adsprpcd_audiopd.service.d/infiniti.conf` | serves those modules (`odm`'s `lib/rfsa/adsp`) to the ADSP's audio domain, after the ADSP and its FastRPC node |
| `rootfs/usr/share/polkit-1/rules.d/40-infiniti-no-poweroff.rules` | the session may not power off or suspend: the phone cannot wake from either without USB yet |

Denial's Vulkan renderer needs Mesa with commit 78f9b71dd7c1 (Turnip, lazily
allocated memory with VK_EXT_device_memory_report): 26.3 or later.

The clock needs no rtc-offset service: the kernel keeps the RTC's offset in
PMK8850 SDAM2 at 0x7c, as on nx809j. Wi-Fi in Settings goes through
NetworkManager, which `install` turns on with Phonewave's DNS and USB
settings; systemd-networkd keeps usb0.

The ADSP needs the OnePlus-signed `qcom/kaanapali/OnePlus/Infiniti/adsp.mbn`
and `adsp_dtb.mbn`, squashed from `adsp.mdt` and `adsp_dtb.mdt` in the phone's
`modem` partition, with the `adsp*.jsn` files next to them.

Bluetooth needs bluez and the WCN7860 firmware `qca/brhbtfw20.mbn` and
`qca/brhbtnv20.bin` from the phone's `bluetooth` partition.

The sensors (lsm6dsv, ak09919, tcs3760 proximity and under-display colour
sensor) sit on the ADSP. hexagonrpcd and steinerd from `services/sensors`
serve them; `stock-sensors` finds the configuration in the erofs `vendor` and
`odm` in `super` and in `persist`, with no slot on this kernel's command line.
The core has no `ambient_light`: steinerd reads the illuminance from
`wise_rgb`. The sensor axes are the screen's, so the tail needs no
`steinerd/top`.

The speakers are two TFA9865 amplifiers on the primary MI2S, the top one on
the left slot and the bottom one on the right, as on stock. Their data line is
SD1; their current and voltage come back on SD0. As on stock, NXP's
SpeakerBoost modules on the ADSP protect them: the TX module takes the sense
data, the RX module in front of the amplifiers gets it over a control link
and limits what the speakers are sent. The ADSP's AudioReach topology is
`audio/OnePlus-15.m4`; `audio/OnePlus-15-nosb.m4` is the same without
protection. `audio/build` turns them, with the macros of linux-msm's
audioreach-topology, into a configuration and a topology:

```
audio/build ~/.cache/phonewave/src/audioreach-topology ~/.cache/phonewave/infiniti/audio
TOPOLOGY=~/.cache/phonewave/infiniti/audio devices/infiniti/install ROOT USER
```

The modules' configuration is the vendor's: it is not in this repository.
On the first start `infiniti-speaker-topology.service` completes the
configuration from the stock ACDB in `odm` and the two speakers' factory
resistance in `persist`'s `media/tfa_cali.bin`, both only read, and builds
`/var/lib/infiniti/OnePlus-15-tplg.bin`; later starts use it. The kernel's
`qcom/kaanapali/OnePlus-15-tplg.bin` links to it through
`/run/infiniti/OnePlus-15-tplg.bin`, or to the topology without protection
when it could not be built. Without protection keep the volume low. Delete
the built file to have it made again.

The DSP opens the sense path with every playback on the speakers: both
sub-graphs belong to the playback backend's graph. The card has one PCM,
playback. Its UCM profile, `services/audio/ucm/ucm2/.../OnePlus-15/`, puts
the amplifiers at stock's speaker level and the ADSP's stream gain at unity;
PipeWire sets the volume in software, as on the other phones.

NXP's speaker protection modules, `libtfadsp_sb5_5_{rx,tx}.so`, are in the
stock `odm`'s `lib/rfsa/adsp`. `infiniti-odm.service` maps `odm` from `super`
read-only at `/run/infiniti/odm`, and adsprpcd, from `services/dsp/fastrpc`,
serves them to the ADSP's audio domain. Debian has no fastrpc package: build
one on an arm64 Debian with `services/dsp/fastrpc/build-deb` and install it
before running `install`, which turns `adsprpcd_audiopd.service` on.
