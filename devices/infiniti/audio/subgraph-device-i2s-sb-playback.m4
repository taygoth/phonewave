# SPDX-License-Identifier: BSD-3-Clause
dnl Device sub-graph for the OnePlus 15 speakers with the NXP TFA DSP RX module.
dnl Based on the audioreach-topology
dnl subgraph-device-i2s-mfc-playback.m4 (Linaro, BSD-3-Clause); the RX module
dnl sits before the I2S sink as in the stock ACDB sub-graph 0xB0000002, which
dnl also has a limiter, a vendor post-processing module and a splitter that
dnl this one leaves out:
dnl
dnl   Mixer -> [LOG] -> [MFC] -> [TFADSP_RX 0x40CC] -> [I2S_SINK]
dnl
dnl The RX module keeps its stock instance ID, which its ACDB configuration
dnl and the control link to the TX module name.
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
                AR_TKN_U32_MODULE_DST_INSTANCE_ID STR(I2S_MODULE_IID)
        }
}

SectionData."NAME_PREFIX.tfadsp_rx1_data" {
        tuples "NAME_PREFIX.tfadsp_rx1_tuples"
}

OP15_SB_CONTROL_LINK(`NAME_PREFIX.tfadsp_rx1_ctl', 0x00006091)

OP15_SB_AMDB(`NAME_PREFIX.tfadsp_rx1_amdb')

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

SectionGraph."NAME_PREFIX.1 MIXER_PREFIX Graph" {
        index STR(MOD_INDEX)
        lines [
                "NAME_PREFIX.logger1, , MIXER_PREFIX Audio Mixer"
                "NAME_PREFIX.mfc1, , NAME_PREFIX.logger1"
                "NAME_PREFIX.tfadsp_rx1, , NAME_PREFIX.mfc1"
                "NAME_PREFIX.i2s_rx1, , NAME_PREFIX.tfadsp_rx1"
                "DEVICE_NAME MI2S Playback, , NAME_PREFIX.i2s_rx1"
        ]
}
