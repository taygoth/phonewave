# OnePlus 15 (infiniti)

The phone runs Debian trixie on a mainline-based kernel, booted from RAM
(`fastboot boot`) with its root on UFS. Denial comes from the Debian
packages at packages.denialwm.org; this directory holds what the phone adds
on top of them.

`boot/tail/` is the boot image's tail, as on the other phones: the units and
drop-ins the hardware needs, with the `<target>.wants/` links that turn them
on, the firmware link and the phone's own files under `infiniti/`, which the
units read from `/usr/lib/modules/RELEASE/infiniti`. There is no
`build-boot.sh` yet: the kernel is not in linux-perpetua. Until then
`install ROOT USER RELEASE AUDIOREACH_TOPOLOGY [VAULT]` puts the tail into a
Debian root, at `/usr/lib/modules/RELEASE` with its units in
`/usr/lib/systemd/system` and its firmware in `/usr/lib/firmware`, together
with the speaker topology and, given the vault, the voice call profile (see
Audio and Calls), `debian/` (Debian's own additions), the parts of
`image/rootfs` a Debian root can use, the card's UCM profile and the account
Denial runs as.

The image's own services come to Debian as packages built on an arm64
Debian from the same sources as Arch's: `services/sensors/hexagonrpcd`,
`services/sensors/steinerd`, `services/dsp/fastrpc`,
`services/modem/linux-msm` (qrtr, rmtfs, tqftpserv, in place of Debian's
libqrtr1, qrtr-tools, rmtfs and tqftpserv) and `services/modem/dmail` each
have a `build-deb OUTDIR`. Install them with `apt install ./NAME.deb`, which
brings their dependencies, before running `install`.

| File | What it does |
|---|---|
| `boot/tail/systemd/system/denial.service.d/50-infiniti.conf`, `boot/tail/infiniti/outputs.conf` | the display and GPU nodes and the panel |
| `boot/tail/systemd/system/usb-runtime-pm.service` | the DWC3 core and the QMP USB3/DP PHY forbid runtime PM by default: let them suspend while no cable is attached |
| `boot/tail/systemd/system/infiniti-bdaddr.service` | the WCN7860 Bluetooth controller has no address of its own and comes up unconfigured: set the phone's address from `/etc/infiniti/bdaddr` (one line, `XX:XX:XX:XX:XX:XX`, read from Android once: `adb shell settings get secure bluetooth_address`); without the file Bluetooth stays off |
| `boot/tail/stock-firmware.conf`, `boot/tail/stock-firmware.sha256` | the ADSP, CDSP, modem and IPA firmware, signed for OnePlus, from the booted slot's `modem` partition, read-only (`image/stock-firmware`) |
| `debian/usr/lib/systemd/system/infiniti-stock-firmware.service`, `boot/tail/infiniti/stock-firmware` | what the image's early userspace does on Arch's phones: points the kernel at the tail's `firmware/` and binds that partition's `image/` in |
| `boot/tail/systemd/system/infiniti-dsp.service` | starts the ADSP and the CDSP once their firmware is bound in: the built-in remoteproc driver asks for it before that |
| `boot/tail/systemd/system/hexagonrpcd.service.d/50-infiniti.conf` | starts hexagonrpcd after the ADSP and its FastRPC node: right after the ADSP, the sensors PD refuses the attach |
| `boot/tail/systemd/system/infiniti-odm.service`, `boot/tail/infiniti/stock-odm` | mounts the stock `odm` from `super` read-only at `/run/infiniti/odm`, for the ADSP's speaker protection modules |
| `boot/tail/systemd/system/infiniti-vendor.service` | mounts the stock `vendor` from `super` read-only at `/run/infiniti/vendor` (`stock-odm DIR vendor`) and binds its `firmware/` into the tail's `firmware/qcom/kaanapali/oneplus/infiniti-vendor`, for the video codec's `vpu40_2v.mbn`, signed for OnePlus |
| `boot/tail/systemd/system/fastrpc-dsp-partition.service.d/infiniti.conf` | waits for the `dsp_a` label, which udev makes after the root is mounted |
| `boot/tail/systemd/system/infiniti-speaker-topology.service`, `boot/tail/infiniti/speaker-topology` | builds the speaker topology from the stock ACDB and calibration on the first start, and picks the one the kernel loads |
| `boot/tail/firmware/qcom/kaanapali/OnePlus-15-tplg.bin` | the topology the kernel loads: a link to the one `speaker-topology` picks |
| `boot/tail/systemd/system/adsprpcd_audiopd.service.d/infiniti.conf` | serves those modules (`odm`'s `lib/rfsa/adsp`) to the ADSP's audio domain; the ADSP's FastRPC node starts it each time it appears (`dev-fastrpc\x2dadsp\x2dsecure.device.wants/`) |
| `boot/tail/braun/imx709.toml`, `boot/tail/braun/imx906.toml`, `boot/tail/braun/ov50d40.toml`, `boot/tail/braun/s5kjn5.toml` | braun's calibration files: each rear camera's role, zoom and focus travel (see Camera) |
| `boot/tail/dmail/device.toml` | dmail's device file: Kaanapali's IPA data endpoints, and the phone as its stock Android names it, for VoLTE |
| `boot/tail/systemd/system/infiniti-modem-feature-map.service`, `boot/tail/infiniti/modem-feature-map` | hands the modem the phone's feature map, from `oplusreserve1`, before dmail starts it: without it the modem has no IMEI |
| `boot/tail/systemd/system/infiniti-ipa.service` | brings IPA, a module, up before dmail starts the modem, binding it again where it probed before its firmware was there |
| `boot/tail/systemd/system/*.target.wants/`, `dmail.service.wants/` | turn on the USB runtime PM, the ADSP, the vendor partition, the speaker topology, hexagonrpcd, dmail with the feature map and IPA and, with the controller, the Bluetooth address; steinerd starts over D-Bus |
| `debian/usr/lib/systemd/system/denial.service.d/55-foot.conf` | Debian's terminal |
| `debian/usr/lib/systemd/system/denial.service.d/60-mesa-op15.conf` | Mesa from upstream main in /opt/mesa-op15, until a Debian Mesa has the Turnip fix Denial's Vulkan renderer needs; delete it then |
| `debian/usr/share/polkit-1/rules.d/40-infiniti-no-poweroff.rules` | the session may not power off or suspend: the phone cannot wake from either without USB yet. A tail cannot carry a polkit rule; the image will need its own answer |

Denial's Vulkan renderer needs Mesa with commit 78f9b71dd7c1 (Turnip, lazily
allocated memory with VK_EXT_device_memory_report): 26.3 or later.

The clock needs no rtc-offset service: the kernel keeps the RTC's offset in
PMK8850 SDAM2 at 0x7c, as on nx809j. Wi-Fi in Settings goes through
NetworkManager, which `install` turns on with Phonewave's DNS and USB
settings; systemd-networkd keeps usb0.

The ADSP, CDSP, modem and IPA firmware is the phone's own, signed for
OnePlus, from its `modem` partition (`boot/tail/stock-firmware.conf`): nothing
is copied.

## Modem

dmail (`services/modem/dmail`) owns it, as on every phone: its `modem-setup`
starts rmtfs on the phone's own EFS partitions, read-only, and tqftpserv
(`services/modem/linux-msm`), which serves the modem persist's `rfs/msm/mpss`.
The data endpoints are Kaanapali's IPA (AP to modem 2, modem to AP 24). The
`[ims]` section of the device file names the phone as CPH2747_16.0.3.503(EX01)
does (Android 16, SDK 36, build BP2A.250605.015).

The modem reads a feature map from SMEM at start: the XML `<Feature>` record
`oplusreserve1` keeps 0x493000 bytes in (region, SIM configuration, IMEI SV,
the start of the SoC's serial). The kernel's `oneplus,project-info` device
allocates the item as stock Android's kernel does and gives it as
`feature_map`; `modem-feature-map` writes the record there before dmail starts
the modem. Without it the modem starts with no IMEI. The partition is only
read.

IPA is a module: built in, it probes before the modem partition's firmware is
bound in. `infiniti-ipa` brings it up before the modem, which it has to
precede.

Bluetooth needs bluez and the WCN7860 firmware `qca/brhbtfw20.tlv` and
`qca/brhbtnv20.bin` from the phone's `bluetooth` partition. The device tree
names both, and a patch named there is sent as TLV, so the `.mbn` will not do.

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
audioreach-topology, into a configuration and a topology in the tail's
`infiniti/`; `install` runs it, and any other root needs it run so:

```
devices/infiniti/audio/build ~/.cache/phonewave/src/audioreach-topology ROOT/usr/lib/modules/RELEASE/infiniti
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
sub-graphs belong to the playback backend's graph. The card's PCM 0 plays to
the speakers. Its UCM profile, `services/audio/ucm/ucm2/.../OnePlus-15/`, puts
the amplifiers at stock's speaker level and the ADSP's stream gain at unity;
PipeWire sets the volume in software, as on the other phones.

The microphones are analog, on a WCD9395 codec that sends them to the LPASS
TX macro over SoundWire; PCM 2 records them through TX_CODEC_DMA_TX_3. The
profile records one at a time: AMIC1 (Mic1, the default) through ADC1 or
AMIC5 (Mic2) through ADC3, in the ADC's HiFi mode as on stock, every other
ADC off. Stock's recorder brings the level up itself; the profile sets the
ADC's full 30 dB instead. A quiet recording needs the kernel's TX macro to
turn off the decimators' adaptive block, which otherwise lifts the noise
floor by about 15 dB.

NXP's speaker protection modules, `libtfadsp_sb5_5_{rx,tx}.so`, are in the
stock `odm`'s `lib/rfsa/adsp`. `infiniti-odm.service` maps `odm` from `super`
read-only at `/run/infiniti/odm`, and adsprpcd, from `services/dsp/fastrpc`,
serves them to the ADSP's audio domain.

## Calls

The modem hands a call's speech to the ADSP, which plays and records it once
the kernel's q6apm voice session has opened and started two graphs from the
card's voice profile, `qcom/kaanapali/OnePlus-15-voice.bin`. voicegen makes
the profile from the stock ACDB in `odm`'s `etc/acdbdata/acdb_cal.acdb` as
`audio/voice.toml` says, the way stock opens the graphs for a call on the
earpiece: the handset's RX graph, which has no speaker protection, and the
handset microphone's TX graph with Fluence Endfire, stock's choice. Oplus's
own modules in both graphs are built into the ADSP image. The profile is
vendor data: copy `odm`'s ACDB into a vault at
`infiniti/reference/stock-audio/odm/etc/acdbdata/`, build voicegen
(`make -C services/audio/voicegen`) and give `install` the vault, or run

```
services/audio/voicegen/voiceprofile.py --vault VAULT devices/infiniti/audio/voice.toml ROOT/usr/lib/firmware/qcom/kaanapali/OnePlus-15-voice.bin
```

The earpiece is the top TFA9865. Stock switches it to its receiver profile;
the UCM verb `Voice Call` plays it alone at about that profile's level, the
bottom one off, and records AMIC1, as the profile reads one microphone
channel. callaudio switches the card to the verb for as long as a call runs.

## Camera

braun (services/camera/braun), in every image, finds the IMX906 main
camera, the OV50D40 ultrawide, the S5KJN5 telephoto and the IMX709 front
camera. The tail carries `braun/imx709.toml`,
`imx906.toml`, `ov50d40.toml` and `s5kjn5.toml`: each rear camera's role,
its zoom against the main camera (0.6x for the ultrawide's 16 mm, 3.5x for
the telephoto), as the stock camera app shows them, and each camera's
focus travel: the ultrawide's through its JD5516W and the front camera's
through a part reading back 0xEB, both of which the DW9719 driver takes,
the main camera's and the telephoto's through their DW9827C, which stock
drives as an AK7375. Colour is the stock tuning's, as chromatix-braun
(services/camera/braun/tools) reads it: the locus from OPlus AWB's
`awb_parameter` table, the matrices and lens shading from `com.qti.tuned`;
the tunings' own AWB reference points are Qualcomm's placeholders.
