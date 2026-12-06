# SPDX-License-Identifier: BSD-3-Clause
# AudioReach topology for the OnePlus 15: the microphones on the WCD9395, and
# the two TFA9865 speaker amplifiers
# on the primary MI2S, data line SD1, 32-bit slots. Built with the
# audioreach-topology macros; see ../README.md.
include(`audioreach/audioreach.m4')
include(`audioreach/stream-subgraph.m4')
include(`audioreach/device-subgraph.m4')
include(`util/route.m4')
include(`util/mixer.m4')
include(`audioreach/tokens.m4')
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
# Device SubGraph for the Primary MI2S backend
#
#         _________________________
#        |       Sub Graph 2       |
# Mixer -| [LOG] -> [MFC] -> [I2S] |
#        |_________________________|
#
dnl Primary MI2S Playback: top amplifier on the left slot, bottom on the right
DEVICE_SG_ADD(audioreach/subgraph-device-i2s-mfc-playback.m4, `Primary', PRIMARY_MI2S_RX,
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
