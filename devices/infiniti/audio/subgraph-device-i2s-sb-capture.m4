# SPDX-License-Identifier: BSD-3-Clause
dnl Device sub-graph for the OnePlus 15 speaker sense capture with the NXP TFA
dnl DSP TX module. Based on the audioreach-topology
dnl subgraph-device-i2s-capture.m4 (Linaro, BSD-3-Clause); the module chain
dnl follows the stock ACDB sub-graph 0xB00000D5 without the vendor's monitor
dnl module:
dnl
dnl   [I2S_SOURCE] -> [SPLITTER] -1-> [LOG] -> stream (raw sense words)
dnl                              -3-> [TFADSP_TX 0x4032] (sink)
dnl
dnl The TX module keeps its stock instance ID, which its ACDB configuration
dnl and the control link to the RX module name.
include(`audioreach/audioreach.m4') dnl
include(`util/pcm.m4') dnl
include(`audioreach/subgraph.m4') dnl
include(`audioreach/container.m4') dnl
include(`audioreach/module_log.m4') dnl
include(`audioreach/module_i2s.m4') dnl
include(`util/mixer.m4') dnl
dnl
undefine(`I2S_MODULE_IID') dnl
undefine(`LOG_MODULE_IID') dnl
undefine(`SPLITTER_MODULE_IID') dnl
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
define(`CONT_SENARIO_ID', APM_SUB_GRAPH_SID_AUDIO_RECORD) dnl
define(`CONT_CAP', `ifelse(LPASS_VER_COMPAT, 110000, APM_CONTAINER_TYPE_ID_GC, APM_CONTAINER_CAP_ID_EP)') dnl
define(`CONT_POSITION', APM_CONT_GRAPH_POS_GLOBAL_DEV) dnl
define(`DEVICE_DOMAIN_ID', APM_PROC_DOMAIN_ID_ADSP) dnl
define(`CONT_STACK_SIZE', 8192) dnl
dnl
define(`I2S_MODULE_IID', MOD_IID_START) dnl
define(`LOG_MODULE_IID', eval(MOD_IID_START + 1)) dnl
define(`SPLITTER_MODULE_IID', eval(MOD_IID_START + 2)) dnl
define(`TFADSP_TX_MODULE_IID', 16434) dnl 0x4032
define(`SG_INDEX', 1) dnl
define(`CONTAINER_INDEX', 1) dnl
define(`MOD_INDEX', 1) dnl
dnl
AR_SUBGRAPH(SG_INDEX, DEVICE_DAI_ID, SG_IID_START, DEVICE_PERF_MODE, DEVICE_DIRECTION, CONT_SENARIO_ID)

AR_CONTAINER(CONTAINER_INDEX, CONT_IID_START, CONT_CAP, CONT_STACK_SIZE, CONT_POSITION, DEVICE_DOMAIN_ID)

AR_MODULE_I2S_TX(MOD_INDEX, SG_INDEX, CONTAINER_INDEX, I2S_MODULE_IID, 0, 1, 1, 2, DEVICE_INTF_TYPE, DEVICE_INTF_INDEX, DEVICE_DATA_FORMAT, DEVICE_SD_LINE_IDX, `DEVICE_NAME', SPLITTER_MODULE_IID)

AR_MODULE_LOG(MOD_INDEX, SG_INDEX, CONTAINER_INDEX, LOG_MODULE_IID, 1, 1, 1, 2, 0x000019ab, 1, 0, NONE_IID)

SectionVendorTuples."NAME_PREFIX.splitter1_tuples" {
        tokens "op15_sb_tokens"

        tuples."word.u32_data" {
                AR_TKN_U32_MODULE_INSTANCE_ID STR(SPLITTER_MODULE_IID)
                AR_TKN_U32_MODULE_ID "0x07001011"
                AR_TKN_U32_MODULE_MAX_IP_PORTS "1"
                AR_TKN_U32_MODULE_MAX_OP_PORTS "2"
                AR_TKN_U32_MODULE_SRC_INSTANCE_ID STR(SPLITTER_MODULE_IID)
                AR_TKN_U32_MODULE_SRC_OP_PORT_ID "1"
                AR_TKN_U32_MODULE_DST_IN_PORT_ID "2"
                AR_TKN_U32_MODULE_DST_INSTANCE_ID STR(LOG_MODULE_IID)
                AR_TKN_U32_MODULE_SRC_OP_PORT_ID1 "3"
                AR_TKN_U32_MODULE_DST_IN_PORT_ID1 "2"
                AR_TKN_U32_MODULE_DST_INSTANCE_ID1 STR(TFADSP_TX_MODULE_IID)
        }
}

SectionData."NAME_PREFIX.splitter1_data" {
        tuples "NAME_PREFIX.splitter1_tuples"
}

SectionWidget."NAME_PREFIX.splitter1" {
        index STR(MOD_INDEX)
        type "buffer"
        no_pm "true"
        subseq "10"
        data [
                "NAME_PREFIX.sub_graph1_data"
                "NAME_PREFIX.container1_data"
                "NAME_PREFIX.splitter1_data"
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

OP15_SB_CONTROL_LINK(`NAME_PREFIX.tfadsp_tx1_ctl', 0x00006090)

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
                "NAME_PREFIX.sub_graph1_data"
                "NAME_PREFIX.container1_data"
                "NAME_PREFIX.tfadsp_tx1_data"
                "NAME_PREFIX.tfadsp_tx1_ctl_data"
                "NAME_PREFIX.tfadsp_tx1_amdb"
                "NAME_PREFIX.tfadsp_tx1_cfg"
        ]
}

DEVICE_CAPTURE_MIXER(SG_INDEX, `MIXER_PREFIX')

SectionGraph."NAME_PREFIX.1 DEVICE_NAME Graph" {
        index STR(MOD_INDEX)
        lines [
                "NAME_PREFIX.i2s_tx1, , DEVICE_NAME MI2S Capture"
                "NAME_PREFIX.splitter1, , NAME_PREFIX.i2s_tx1"
                "NAME_PREFIX.logger1, , NAME_PREFIX.splitter1"
                "NAME_PREFIX.tfadsp_tx1, , NAME_PREFIX.splitter1"
        ]
}
