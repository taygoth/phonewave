dnl SPDX-License-Identifier: BSD-3-Clause
dnl Tokens the OnePlus 15 SpeakerBoost sub-graphs need beyond the shared
dnl audioreach_tokens table: a module's second output link and control links.
dnl The numbers are the kernel's (include/uapi/sound/snd_ar_tokens.h).
SectionVendorTokens."op15_sb_tokens" {
        AR_TKN_U32_CONTROL_LINK_IID "50"
        AR_TKN_U32_CONTROL_LINK_PEER1_MOD_IID "51"
        AR_TKN_U32_CONTROL_LINK_PEER1_MOD_PORT_ID "52"
        AR_TKN_U32_CONTROL_LINK_PEER2_MOD_IID "53"
        AR_TKN_U32_CONTROL_LINK_PEER2_MOD_PORT_ID "54"
        AR_TKN_U32_CONTROL_LINK_INTENT0 "55"
        AR_TKN_U32_MODULE_ID "200"
        AR_TKN_U32_MODULE_INSTANCE_ID "201"
        AR_TKN_U32_MODULE_MAX_IP_PORTS "202"
        AR_TKN_U32_MODULE_MAX_OP_PORTS "203"
        AR_TKN_U32_MODULE_SRC_OP_PORT_ID "206"
        AR_TKN_U32_MODULE_DST_IN_PORT_ID "207"
        AR_TKN_U32_MODULE_SRC_INSTANCE_ID "208"
        AR_TKN_U32_MODULE_DST_INSTANCE_ID "209"
        AR_TKN_U32_MODULE_SRC_OP_PORT_ID1 "210"
        AR_TKN_U32_MODULE_DST_IN_PORT_ID1 "211"
        AR_TKN_U32_MODULE_DST_INSTANCE_ID1 "212"
}

dnl The RX and TX modules talk over their control ports 0x80000000 with the
dnl intent 0x08001231, as in the stock ACDB. Each sub-graph declares the link,
dnl as the ACDB does; the DSP makes it when the second graph opens.
dnl OP15_SB_CONTROL_LINK(name, link-iid)
define(`OP15_SB_CONTROL_LINK',
`SectionVendorTuples."$1_tuples" {
        tokens "op15_sb_tokens"

        tuples."word.u32_data" {
                AR_TKN_U32_CONTROL_LINK_IID "$2"
                AR_TKN_U32_CONTROL_LINK_PEER1_MOD_IID "0x00004032"
                AR_TKN_U32_CONTROL_LINK_PEER1_MOD_PORT_ID "0x80000000"
                AR_TKN_U32_CONTROL_LINK_PEER2_MOD_IID "0x000040CC"
                AR_TKN_U32_CONTROL_LINK_PEER2_MOD_PORT_ID "0x80000000"
                AR_TKN_U32_CONTROL_LINK_INTENT0 "0x08001231"
        }
}

SectionData."$1_data" {
        tuples "$1_tuples"
}') dnl
dnl
dnl AMDB_CMD_REGISTER_MODULES payloads of the vendor's modules, one each, as
dnl the stock ACDB registers them: ADSP, CAPI v3, generic. Each module's
dnl widget registers its own.
dnl OP15_SB_AMDB_RX(name): libtfadsp_sb5_5_rx.so, entry point capi_tfadsp_rx
define(`OP15_SB_AMDB_RX',
`SectionData."$1" {
        words "0x00000054,0x0100101e,0x00000000,0x00000000,
0x00000002,0x00000001,0x00000001,0x00030002,
0x00000002,0x1700b911,0x000e0015,0x00000000,
0x7462696c,0x73646166,0x62735f70,0x5f355f35,
0x732e7872,0x7061636f,0x66745f69,0x70736461,
0x0078725f"
}') dnl
dnl OP15_SB_AMDB_TX(name): libtfadsp_sb5_5_tx.so, entry point capi_tfadsp_tx
define(`OP15_SB_AMDB_TX',
`SectionData."$1" {
        words "0x00000054,0x0100101e,0x00000000,0x00000000,
0x00000002,0x00000001,0x00000001,0x00030002,
0x00000002,0x1700b912,0x000e0015,0x00000000,
0x7462696c,0x73646166,0x62735f70,0x5f355f35,
0x732e7874,0x7061636f,0x66745f69,0x70736461,
0x0078745f"
}') dnl
dnl OP15_SB_AMDB_NLC(name): nlc_bgth_v1_5.so, entry point nlc
define(`OP15_SB_AMDB_NLC',
`SectionData."$1" {
        words "0x00000044,0x0100101e,0x00000000,0x00000000,
0x00000002,0x00000001,0x00000001,0x00030002,
0x00000002,0x11000000,0x00030010,0x00000000,
0x5f636c6e,0x68746762,0x5f31765f,0x6f732e35,
0x00636c6e"
}') dnl
