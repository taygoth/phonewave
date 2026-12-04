# SPDX-License-Identifier: BSD-3-Clause
dnl Device sub-graphs for the OnePlus 15 speakers with NXP's SpeakerBoost.
dnl Based on the audioreach-topology subgraph-device-i2s-mfc-playback.m4
dnl (Linaro, BSD-3-Clause). The first carries the playback: the RX module and
dnl the vendor's post-processing module sit before the I2S sink as in the
dnl stock ACDB sub-graph 0xB0000002, which also has a limiter and a splitter
dnl that this one leaves out. The second takes the amplifiers' current and
dnl voltage from SD0 into the TX module, as the stock sub-graph 0xB00000D5
dnl does without its vendor monitor and splitter:
dnl
dnl   Mixer -> [LOG] -> [MFC] -> [TFADSP_RX 0x40CC] -> [NLC 0x44FA] -> [I2S_SINK SD1]
dnl                                     ^ control link
dnl            [I2S_SOURCE SD0] -> [TFADSP_TX 0x4032]
dnl
dnl Both sub-graphs belong to the playback backend's graph, so the DSP opens
dnl and starts the sense path with every playback on the speakers, as stock
dnl does; nothing has to hold a capture open. The modules keep their stock
dnl instance IDs, which their ACDB configuration and the control link name.
include(`audioreach/audioreach.m4') dnl
include(`util/pcm.m4') dnl
include(`audioreach/subgraph.m4') dnl
include(`audioreach/container.m4') dnl
include(`audioreach/module_log.m4') dnl
include(`audioreach/module_mfc.m4') dnl
include(`audioreach/module_i2s.m4') dnl
include(`util/mixer.m4') dnl
dnl
undefine(`LOG_MODULE_IID') dnl
undefine(`I2S_MODULE_IID') dnl
undefine(`MFC_MODULE_IID') dnl
undefine(`TFADSP_RX_MODULE_IID') dnl
undefine(`NLC_MODULE_IID') dnl
undefine(`I2S_TX_MODULE_IID') dnl
undefine(`TFADSP_TX_MODULE_IID') dnl
undefine(`SG_INDEX') dnl
undefine(`CONTAINER_INDEX') dnl
undefine(`MOD_INDEX') dnl
undefine(`DEVICE_PERF_MODE') dnl
undefine(`DEVICE_DIRECTION') dnl
undefine(`CONT_SENARIO_ID') dnl
undefine(`CONT_CAP') dnl
undefine(`CONT_POSITION') dnl
undefine(`DEVICE_DOMAIN_ID') dnl
undefine(`CONT_STACK_SIZE') dnl
define(`DEVICE_PERF_MODE', APM_SG_PERF_MODE_LOW_LATENCY) dnl
define(`DEVICE_DIRECTION', APM_SUB_GRAPH_DIRECTION_TX) dnl
define(`CONT_SENARIO_ID', APM_SUB_GRAPH_SID_AUDIO_PLAYBACK) dnl
define(`CONT_CAP', `ifelse(LPASS_VER_COMPAT, 110000, APM_CONTAINER_TYPE_ID_GC, APM_CONTAINER_CAP_ID_EP)') dnl
define(`CONT_POSITION', APM_CONT_GRAPH_POS_STREAM) dnl
define(`DEVICE_DOMAIN_ID', APM_PROC_DOMAIN_ID_ADSP) dnl
define(`CONT_STACK_SIZE', 8192) dnl
dnl
define(`LOG_MODULE_IID', MOD_IID_START) dnl
define(`MFC_MODULE_IID', eval(MOD_IID_START + 1)) dnl
define(`I2S_MODULE_IID', eval(MOD_IID_START + 2)) dnl
define(`TFADSP_RX_MODULE_IID', 16588) dnl 0x40CC
define(`NLC_MODULE_IID', 17658) dnl 0x44FA
define(`I2S_TX_MODULE_IID', eval(MOD_IID_START + 3)) dnl
define(`TFADSP_TX_MODULE_IID', 16434) dnl 0x4032
define(`SG_INDEX', 1) dnl
define(`CONTAINER_INDEX', 1) dnl
define(`MOD_INDEX', 1) dnl
dnl
AR_SUBGRAPH(SG_INDEX, DEVICE_DAI_ID, SG_IID_START, DEVICE_PERF_MODE, DEVICE_DIRECTION, CONT_SENARIO_ID)
AR_CONTAINER(CONTAINER_INDEX, CONT_IID_START, CONT_CAP, CONT_STACK_SIZE, CONT_POSITION, DEVICE_DOMAIN_ID)

AR_MODULE_LOG(MOD_INDEX, SG_INDEX, CONTAINER_INDEX, LOG_MODULE_IID, 1, 1, 1, 2, 0x000019ab, 1, 0, MFC_MODULE_IID)
AR_MODULE_MFC(MOD_INDEX, SG_INDEX, CONTAINER_INDEX, MFC_MODULE_IID, 1, 1, 1, 2, TFADSP_RX_MODULE_IID)
AR_MODULE_I2S_RX(MOD_INDEX, SG_INDEX, CONTAINER_INDEX, I2S_MODULE_IID, 1, 0, 1, 0, DEVICE_INTF_TYPE, DEVICE_INTF_INDEX, DEVICE_DATA_FORMAT, DEVICE_SD_LINE_IDX, `DEVICE_NAME', NONE_IID)

SectionVendorTuples."NAME_PREFIX.tfadsp_rx1_tuples" {
        tokens "audioreach_tokens"

        tuples."word.u32_data" {
                AR_TKN_U32_MODULE_INSTANCE_ID STR(TFADSP_RX_MODULE_IID)
                AR_TKN_U32_MODULE_ID "0x1700B911"
                AR_TKN_U32_MODULE_MAX_IP_PORTS "1"
                AR_TKN_U32_MODULE_MAX_OP_PORTS "1"
                AR_TKN_U32_MODULE_SRC_OP_PORT_ID "1"
                AR_TKN_U32_MODULE_DST_IN_PORT_ID "2"
                AR_TKN_U32_MODULE_SRC_INSTANCE_ID STR(TFADSP_RX_MODULE_IID)
                AR_TKN_U32_MODULE_DST_INSTANCE_ID STR(NLC_MODULE_IID)
        }
}

SectionData."NAME_PREFIX.tfadsp_rx1_data" {
        tuples "NAME_PREFIX.tfadsp_rx1_tuples"
}

OP15_SB_CONTROL_LINK(`NAME_PREFIX.tfadsp_rx1_ctl', 0x00006091)

OP15_SB_AMDB_RX(`NAME_PREFIX.tfadsp_rx1_amdb')

dnl The RX module's configuration, from the phone's own ACDB and factory
dnl calibration: speaker-topology fills it in on the phone.
SectionData."NAME_PREFIX.tfadsp_rx1_cfg" {
        words "@TFADSP_RX_CFG@"
}

SectionWidget."NAME_PREFIX.tfadsp_rx1" {
        index STR(MOD_INDEX)
        type "buffer"
        no_pm "true"
        subseq "10"
        data [
                "NAME_PREFIX.sub_graph1_data"
                "NAME_PREFIX.container1_data"
                "NAME_PREFIX.tfadsp_rx1_data"
                "NAME_PREFIX.tfadsp_rx1_ctl_data"
                "NAME_PREFIX.tfadsp_rx1_amdb"
                "NAME_PREFIX.tfadsp_rx1_cfg"
        ]
}

SectionVendorTuples."NAME_PREFIX.nlc1_tuples" {
        tokens "audioreach_tokens"

        tuples."word.u32_data" {
                AR_TKN_U32_MODULE_INSTANCE_ID STR(NLC_MODULE_IID)
                AR_TKN_U32_MODULE_ID "0x11000000"
                AR_TKN_U32_MODULE_MAX_IP_PORTS "1"
                AR_TKN_U32_MODULE_MAX_OP_PORTS "1"
                AR_TKN_U32_MODULE_SRC_OP_PORT_ID "1"
                AR_TKN_U32_MODULE_DST_IN_PORT_ID "2"
                AR_TKN_U32_MODULE_SRC_INSTANCE_ID STR(NLC_MODULE_IID)
                AR_TKN_U32_MODULE_DST_INSTANCE_ID STR(I2S_MODULE_IID)
        }
}

SectionData."NAME_PREFIX.nlc1_data" {
        tuples "NAME_PREFIX.nlc1_tuples"
}

OP15_SB_AMDB_NLC(`NAME_PREFIX.nlc1_amdb')

dnl The post-processing module's configuration, from the phone's own ACDB:
dnl speaker-topology fills it in on the phone.
SectionData."NAME_PREFIX.nlc1_cfg" {
        words "@NLC_CFG@"
}

SectionWidget."NAME_PREFIX.nlc1" {
        index STR(MOD_INDEX)
        type "buffer"
        no_pm "true"
        subseq "10"
        data [
                "NAME_PREFIX.sub_graph1_data"
                "NAME_PREFIX.container1_data"
                "NAME_PREFIX.nlc1_data"
                "NAME_PREFIX.nlc1_amdb"
                "NAME_PREFIX.nlc1_cfg"
        ]
}

dnl Set and query the RX module's parameters while it runs (TLV bytes control,
dnl kernel SND_SOC_AR_TPLG_MODULE_PARAM_CTL): the TFA DSP messages go through
dnl 0x1800B921 and their replies come back from 0x1800B922.
SectionVendorTuples."NAME_PREFIX.tfadsp_rx1_param_tuples" {
        tokens "audioreach_tokens"

        tuples."word.u32_data" {
                AR_TKN_U32_MODULE_INSTANCE_ID STR(TFADSP_RX_MODULE_IID)
        }
}

SectionData."NAME_PREFIX.tfadsp_rx1_param_data" {
        tuples "NAME_PREFIX.tfadsp_rx1_param_tuples"
}

SectionControlBytes."TFA DSP RX Params" {
        index STR(MOD_INDEX)
        base "0"
        num_regs "4096"
        mask "0xff"
        max "4096"
        access [
                tlv_read
                tlv_write
                tlv_callback
        ]
        ops."ctl" {
                info "bytes"
                get "258"
                put "258"
        }
        extops."extctl" {
                get "258"
                put "258"
        }
        data [
                "NAME_PREFIX.tfadsp_rx1_param_data"
        ]
}

dnl The sense path: its own sub-graph and container in the same graph.
AR_SUBGRAPH(2, DEVICE_DAI_ID, eval(SG_IID_START + 2), DEVICE_PERF_MODE, APM_SUB_GRAPH_DIRECTION_TX, APM_SUB_GRAPH_SID_AUDIO_RECORD)
AR_CONTAINER(2, eval(CONT_IID_START + 2), CONT_CAP, CONT_STACK_SIZE, APM_CONT_GRAPH_POS_GLOBAL_DEV, DEVICE_DOMAIN_ID)

dnl The I2S source is no capture endpoint of its own: a buffer widget the
dnl playback graph carries.
SectionVendorTuples."NAME_PREFIX.i2s_tx1_tuples" {
        tokens "audioreach_tokens"

        tuples."word.u32_data" {
                AR_TKN_U32_MODULE_INSTANCE_ID STR(I2S_TX_MODULE_IID)
                AR_TKN_U32_MODULE_ID STR(MODULE_ID_I2S_SOURCE)
                AR_TKN_U32_MODULE_MAX_IP_PORTS "0"
                AR_TKN_U32_MODULE_MAX_OP_PORTS "1"
                AR_TKN_U32_MODULE_SRC_OP_PORT_ID "1"
                AR_TKN_U32_MODULE_DST_IN_PORT_ID "2"
                AR_TKN_U32_MODULE_SRC_INSTANCE_ID STR(I2S_TX_MODULE_IID)
                AR_TKN_U32_MODULE_DST_INSTANCE_ID STR(TFADSP_TX_MODULE_IID)
                AR_TKN_U32_MODULE_HW_IF_TYPE STR(DEVICE_INTF_TYPE)
                AR_TKN_U32_MODULE_HW_IF_IDX STR(DEVICE_INTF_INDEX)
                AR_TKN_U32_MODULE_FMT_DATA STR(DEVICE_DATA_FORMAT)
                AR_TKN_U32_MODULE_SD_LINE_IDX STR(SD_LINE_IDX_I2S_SD0)
        }
}

SectionData."NAME_PREFIX.i2s_tx1_data" {
        tuples "NAME_PREFIX.i2s_tx1_tuples"
}

SectionWidget."NAME_PREFIX.i2s_tx1" {
        index STR(MOD_INDEX)
        type "buffer"
        no_pm "true"
        subseq "10"
        data [
                "NAME_PREFIX.sub_graph2_data"
                "NAME_PREFIX.container2_data"
                "NAME_PREFIX.i2s_tx1_data"
        ]
}

SectionVendorTuples."NAME_PREFIX.tfadsp_tx1_tuples" {
        tokens "audioreach_tokens"

        tuples."word.u32_data" {
                AR_TKN_U32_MODULE_INSTANCE_ID STR(TFADSP_TX_MODULE_IID)
                AR_TKN_U32_MODULE_ID "0x1700B912"
                AR_TKN_U32_MODULE_MAX_IP_PORTS "1"
                AR_TKN_U32_MODULE_MAX_OP_PORTS "0"
                AR_TKN_U32_MODULE_SRC_INSTANCE_ID STR(TFADSP_TX_MODULE_IID)
        }
}

SectionData."NAME_PREFIX.tfadsp_tx1_data" {
        tuples "NAME_PREFIX.tfadsp_tx1_tuples"
}

OP15_SB_AMDB_TX(`NAME_PREFIX.tfadsp_tx1_amdb')

dnl The TX module's configuration, from the phone's own ACDB: speaker-topology
dnl fills it in on the phone.
SectionData."NAME_PREFIX.tfadsp_tx1_cfg" {
        words "@TFADSP_TX_CFG@"
}

SectionWidget."NAME_PREFIX.tfadsp_tx1" {
        index STR(MOD_INDEX)
        type "buffer"
        no_pm "true"
        subseq "10"
        data [
                "NAME_PREFIX.sub_graph2_data"
                "NAME_PREFIX.container2_data"
                "NAME_PREFIX.tfadsp_tx1_data"
                "NAME_PREFIX.tfadsp_tx1_amdb"
                "NAME_PREFIX.tfadsp_tx1_cfg"
        ]
}

SectionGraph."NAME_PREFIX.1 MIXER_PREFIX Graph" {
        index STR(MOD_INDEX)
        lines [
                "NAME_PREFIX.logger1, , MIXER_PREFIX Audio Mixer"
                "NAME_PREFIX.mfc1, , NAME_PREFIX.logger1"
                "NAME_PREFIX.tfadsp_rx1, , NAME_PREFIX.mfc1"
                "NAME_PREFIX.nlc1, , NAME_PREFIX.tfadsp_rx1"
                "NAME_PREFIX.i2s_rx1, , NAME_PREFIX.nlc1"
                "DEVICE_NAME MI2S Playback, , NAME_PREFIX.i2s_rx1"
                "NAME_PREFIX.tfadsp_tx1, , NAME_PREFIX.i2s_tx1"
        ]
}
