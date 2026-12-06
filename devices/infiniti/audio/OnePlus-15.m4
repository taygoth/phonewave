# SPDX-License-Identifier: BSD-3-Clause
# AudioReach topology for the OnePlus 15: the microphones on the WCD9395, and
# the two TFA9865 speaker amplifiers
# on the primary MI2S, data line SD1, 32-bit slots, protected by NXP's
# SpeakerBoost modules on the ADSP and followed by the vendor's
# post-processing module, as on stock. The amplifiers send their current and
# voltage back on SD0; the TX module takes them and hands them to the RX
# module over a control link, in the same graph as the playback. Built with
# the audioreach-topology macros into a configuration the phone completes
# from its own ACDB and calibration; see ../README.md. OnePlus-15-nosb.m4 is the same without protection.
include(`audioreach/audioreach.m4')
include(`audioreach/stream-subgraph.m4')
include(`audioreach/device-subgraph.m4')
include(`util/route.m4')
include(`util/mixer.m4')
include(`audioreach/tokens.m4')
include(`speaker-protection.m4')
#
# Stream SubGraph for MultiMedia Playback
#
#  ______________________________________________
# |               Sub Graph 1                    |
# | [WR_SH] -> [PCM DEC] -> [PCM CONV] -> [LOG]  |- Kcontrol
# |______________________________________________|
#
dnl Playback MultiMedia1
STREAM_SG_PCM_ADD(audioreach/subgraph-stream-vol-playback.m4, FRONTEND_DAI_MULTIMEDIA1,
	`S16_LE', 48000, 48000, 2, 2,
	0x00004001, 0x00004001, 0x00006001, `110000')
#
# Stream SubGraph for MultiMedia Capture
#
#  _______________________________________________
# |               Sub Graph 3                     |
# | [LOG] -> [PCM CONV] -> [PCM ENC] -> [RD_SH]   |- Kcontrol
# |_______________________________________________|
#
dnl Capture MultiMedia3: the microphones
STREAM_SG_PCM_ADD(audioreach/subgraph-stream-capture.m4, FRONTEND_DAI_MULTIMEDIA3,
	`S16_LE', 48000, 48000, 1, 2,
	0x00004003, 0x00004003, 0x00006020, `110000')
#
# Device SubGraphs for the Primary MI2S playback backend, one graph
#
#         ______________________________________________________
#        |                     Sub Graph 2                      |
# Mixer -| [LOG] -> [MFC] -> [TFADSP_RX] -> [NLC] -> [I2S SD1]  |
#        |______________________________________________________|
#                                 ^ control link
#         ________________________|_____________________________
#        |                     Sub Graph 3                      |
#        | [I2S SD0] -> [TFADSP_TX]                             |
#        |______________________________________________________|
#
dnl Primary MI2S Playback: top amplifier on the left slot, bottom on the right;
dnl their sense data comes back on SD0
DEVICE_SG_ADD(subgraph-device-i2s-sb-playback.m4, `Primary', PRIMARY_MI2S_RX,
	`S32_LE', 48000, 48000, 2, 2,
	LPAIF_INTF_TYPE_LPAIF, I2S_INTF_TYPE_PRIMARY, SD_LINE_IDX_I2S_SD1, DATA_FORMAT_FIXED_POINT,
	0x00004006, 0x00004006, 0x00006060, `PRIMARY_MI2S_RX')

STREAM_DEVICE_PLAYBACK_MIXER(PRIMARY_MI2S_RX, ``PRIMARY_MI2S_RX'', ``MultiMedia1'')

STREAM_DEVICE_PLAYBACK_ROUTE(PRIMARY_MI2S_RX, ``PRIMARY_MI2S_RX Audio Mixer'', ``MultiMedia1, stream0.logger1'')

#
# Device SubGraph for the microphones: the WCD9395 on the TX macro
#
#             ___________________________
#             |   Sub Graph              |
# [KControl]->| [CODEC DMA] <- [LOG]     |
#             |__________________________|
#
dnl TX_CODEC_DMA_TX_3 Capture: the WCD9395's analog microphones
DEVICE_SG_ADD(audioreach/subgraph-device-codec-dma-capture.m4, `TX_CODEC_DMA_TX_3', TX_CODEC_DMA_TX_3,
	`S16_LE', 48000, 48000, 1, 2,
	LPAIF_INTF_TYPE_RXTX, CODEC_INTF_IDX_TX3, 0, DATA_FORMAT_FIXED_POINT,
	0x00004009, 0x00004009, 0x00006090)

STREAM_DEVICE_CAPTURE_MIXER(FRONTEND_DAI_MULTIMEDIA3, ``TX_CODEC_DMA_TX_3'')

STREAM_DEVICE_CAPTURE_ROUTE(FRONTEND_DAI_MULTIMEDIA3, ``MultiMedia3 Mixer'', ``TX_CODEC_DMA_TX_3, device120.logger1'')
