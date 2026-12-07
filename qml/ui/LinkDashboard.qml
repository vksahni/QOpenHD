/****************************************************************************
 * OpenHD - Link Dashboard
 *
 * Licensed under the GNU General Public License (GPL) Version 3.
 * This software is provided "as-is", without warranty of any kind.
 * See LICENSE for details.
 ****************************************************************************/

import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12

Item {
    id: root
    visible: false
    focus: visible
    z: 100

    signal closeRequested()

    readonly property color pageColor: "#071321"
    readonly property color panelColor: "#102235"
    readonly property color raisedColor: "#152b40"
    readonly property color borderColor: "#294158"
    readonly property color primaryText: "#f1f6fb"
    readonly property color secondaryText: "#9db0c2"
    readonly property color accentColor: "#39a4ff"
    readonly property color goodColor: "#42d392"
    readonly property color warnColor: "#ffbf5b"
    readonly property color badColor: "#ff6475"

    readonly property bool airOnline: _ohdSystemAir.is_alive
    readonly property bool groundOnline: _ohdSystemGround.is_alive
    readonly property bool linkOnline: airOnline && groundOnline
    readonly property int rssi: _ohdSystemGround.current_rx_rssi
    readonly property int signalQuality: _ohdSystemGround.current_rx_signal_quality
    readonly property int packetLoss: _ohdSystemGround.curr_rx_packet_loss_perc
    readonly property int channelMhz: _ohdSystemAir.curr_channel_mhz
    readonly property int channelWidth: _ohdSystemAir.curr_channel_width_mhz
    readonly property int mcsIndex: _ohdSystemAir.curr_mcs_index
    readonly property var receivedRate: _ohdSystemGround.received_link_bitrate_bps

    function open() {
        visible = true
        forceActiveFocus()
    }

    function close() {
        visible = false
        closeRequested()
    }

    function validDbm(value) {
        return Number(value) > -127
    }

    function dbmText(value) {
        return validDbm(value) ? Number(value) + " dBm" : "N/A"
    }

    function snrText(value) {
        return validDbm(value) ? Number(value) + " dB" : "N/A"
    }

    function percentText(value) {
        return Number(value) >= 0 ? Math.max(0, Math.min(100, Number(value))) + "%" : "N/A"
    }

    function rateText(value) {
        var rate = Number(value)
        if (!isFinite(rate) || rate < 0) return "N/A"
        if (rate >= 1000000) return (rate / 1000000).toFixed(1) + " Mbit/s"
        if (rate >= 1000) return (rate / 1000).toFixed(0) + " kbit/s"
        return rate.toFixed(0) + " bit/s"
    }

    function frequencyText(value) {
        var frequency = Number(value)
        return frequency > 0 ? (frequency / 1000).toFixed(3) + " GHz" : "N/A"
    }

    function cardForIndex(index) {
        if (index === 0) return _wifi_card_gnd0
        if (index === 1) return _wifi_card_gnd1
        if (index === 2) return _wifi_card_gnd2
        return _wifi_card_gnd3
    }

    Keys.onPressed: {
        if (event.key === Qt.Key_Escape || event.key === Qt.Key_Back) {
            close()
            event.accepted = true
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.pageColor
    }

    // Consume background input so the HUD cannot be operated through this page.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onClicked: mouse.accepted = true
        onPressed: mouse.accepted = true
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 76
            color: "#0b1b2b"
            border.color: root.borderColor
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 24
                anchors.rightMargin: 22
                spacing: 16

                Rectangle {
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 42
                    radius: 12
                    color: "#173b5d"
                    Text {
                        anchors.centerIn: parent
                        text: "↗"
                        color: root.accentColor
                        font.pixelSize: 26
                        font.bold: true
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: qsTr("LINK DASHBOARD")
                        color: root.primaryText
                        font.pixelSize: 20
                        font.bold: true
                    }
                    Text {
                        text: qsTr("Live radio link status and receiver diagnostics")
                        color: root.secondaryText
                        font.pixelSize: 12
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 132
                    Layout.preferredHeight: 34
                    radius: 17
                    color: root.linkOnline ? "#123d35" : "#49331c"
                    border.color: root.linkOnline ? root.goodColor : root.warnColor
                    Row {
                        anchors.centerIn: parent
                        spacing: 8
                        Rectangle {
                            width: 8; height: 8; radius: 4
                            anchors.verticalCenter: parent.verticalCenter
                            color: root.linkOnline ? root.goodColor : root.warnColor
                        }
                        Text {
                            text: root.linkOnline ? qsTr("LINK ONLINE") : qsTr("LINK WAITING")
                            color: root.linkOnline ? root.goodColor : root.warnColor
                            font.pixelSize: 11
                            font.bold: true
                        }
                    }
                }

                Button {
                    id: closeButton
                    text: qsTr("CLOSE")
                    Layout.preferredWidth: 84
                    Layout.preferredHeight: 38
                    onClicked: root.close()
                    background: Rectangle {
                        radius: 8
                        color: parent.down ? "#28435c" : "#1a3045"
                        border.color: root.borderColor
                    }
                    contentItem: Text {
                        text: closeButton.text
                        color: root.primaryText
                        font.pixelSize: 12
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        ScrollView {
            id: dashboardScroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            ColumnLayout {
                id: dashboardContent
                width: Math.max(0, dashboardScroll.availableWidth - 40)
                x: 20
                spacing: 16

                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 18
                    spacing: 8
                    Text {
                        text: qsTr("PRIMARY LINK")
                        color: root.primaryText
                        font.pixelSize: 14
                        font.bold: true
                    }
                    Rectangle { Layout.fillWidth: true; height: 1; color: root.borderColor }
                    Text {
                        text: qsTr("AIR  ↔  GROUND")
                        color: root.secondaryText
                        font.pixelSize: 10
                        font.bold: true
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: dashboardScroll.availableWidth >= 1120 ? 3 : (dashboardScroll.availableWidth >= 720 ? 2 : 1)
                    columnSpacing: 14
                    rowSpacing: 14

                    // Signal quality / receiver status
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 178
                        radius: 12
                        color: root.panelColor
                        border.color: root.borderColor
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 8
                            Text { text: qsTr("RECEIVER SIGNAL"); color: root.secondaryText; font.pixelSize: 11; font.bold: true }
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 16
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text { text: root.groundOnline ? root.dbmText(root.rssi) : "N/A"; color: root.primaryText; font.pixelSize: 28; font.bold: true }
                                    Text { text: qsTr("RSSI"); color: root.secondaryText; font.pixelSize: 11 }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text { text: root.groundOnline ? root.percentText(root.signalQuality) : "N/A"; color: root.primaryText; font.pixelSize: 28; font.bold: true }
                                    Text { text: qsTr("SIGNAL QUALITY"); color: root.secondaryText; font.pixelSize: 11 }
                                }
                            }
                            Rectangle {
                                Layout.fillWidth: true
                                height: 7
                                radius: 4
                                color: "#24394c"
                                Rectangle {
                                    width: parent.width * (root.groundOnline && root.signalQuality >= 0 ? Math.max(0, Math.min(100, root.signalQuality)) / 100 : 0)
                                    height: parent.height
                                    radius: 4
                                    color: root.signalQuality >= 65 ? root.goodColor : (root.signalQuality >= 35 ? root.warnColor : root.badColor)
                                }
                            }
                            Text {
                                text: qsTr("Packet loss: %1").arg(root.groundOnline ? root.percentText(root.packetLoss) : "N/A")
                                color: root.secondaryText
                                font.pixelSize: 12
                            }
                        }
                    }

                    // Radio configuration
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 178
                        radius: 12
                        color: root.panelColor
                        border.color: root.borderColor
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 9
                            Text { text: qsTr("RADIO CONFIGURATION"); color: root.secondaryText; font.pixelSize: 11; font.bold: true }
                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: 14
                                rowSpacing: 12
                                Text { text: qsTr("Frequency"); color: root.secondaryText; font.pixelSize: 12 }
                                Text { text: root.frequencyText(root.channelMhz); color: root.primaryText; font.pixelSize: 14; font.bold: true }
                                Text { text: qsTr("Channel width"); color: root.secondaryText; font.pixelSize: 12 }
                                Text { text: root.channelWidth > 0 ? root.channelWidth + " MHz" : "N/A"; color: root.primaryText; font.pixelSize: 14; font.bold: true }
                                Text { text: qsTr("MCS index"); color: root.secondaryText; font.pixelSize: 12 }
                                Text { text: root.mcsIndex >= 0 ? "MCS " + root.mcsIndex : "N/A"; color: root.primaryText; font.pixelSize: 14; font.bold: true }
                            }
                            Rectangle { Layout.fillWidth: true; height: 1; color: root.borderColor }
                            Text { text: qsTr("Air radio temperature: %1").arg(root.airOnline ? _ohdSystemAir.radio_temperature_display_text : "N/A"); color: root.secondaryText; font.pixelSize: 12 }
                        }
                    }

                    // Traffic and counters
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 178
                        radius: 12
                        color: root.panelColor
                        border.color: root.borderColor
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 9
                            Text { text: qsTr("LINK TRAFFIC & ERRORS"); color: root.secondaryText; font.pixelSize: 11; font.bold: true }
                            RowLayout {
                                Layout.fillWidth: true
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 1
                                    Text { text: root.groundOnline ? root.rateText(root.receivedRate) : "N/A"; color: root.primaryText; font.pixelSize: 22; font.bold: true }
                                    Text { text: qsTr("RX LINK RATE"); color: root.secondaryText; font.pixelSize: 10 }
                                }
                            }
                            Rectangle { Layout.fillWidth: true; height: 1; color: root.borderColor }
                            RowLayout {
                                Layout.fillWidth: true
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Text { text: String(_ohdSystemAir.count_tx_inj_error_hint); color: root.primaryText; font.pixelSize: 16; font.bold: true }
                                    Text { text: qsTr("TX HINT ERRORS"); color: root.secondaryText; font.pixelSize: 9 }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Text { text: String(_ohdSystemAir.count_tx_dropped_packets); color: root.primaryText; font.pixelSize: 16; font.bold: true }
                                    Text { text: qsTr("TX DROPS"); color: root.secondaryText; font.pixelSize: 9 }
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text { text: qsTr("GROUND RECEIVER CARDS"); color: root.primaryText; font.pixelSize: 14; font.bold: true }
                    Rectangle { Layout.fillWidth: true; height: 1; color: root.borderColor }
                    Text { text: qsTr("UP TO 4 RADIOS"); color: root.secondaryText; font.pixelSize: 10; font.bold: true }
                }

                GridLayout {
                    id: receiverGrid
                    Layout.fillWidth: true
                    columns: dashboardScroll.availableWidth >= 1080 ? 4 : (dashboardScroll.availableWidth >= 650 ? 2 : 1)
                    columnSpacing: 12
                    rowSpacing: 12

                    Repeater {
                        model: 4
                        delegate: Rectangle {
                            property var radio: root.cardForIndex(index)
                            Layout.fillWidth: true
                            Layout.preferredHeight: 142
                            radius: 10
                            color: root.panelColor
                            border.color: radio.alive ? "#285b54" : root.borderColor

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 13
                                spacing: 7
                                RowLayout {
                                    Layout.fillWidth: true
                                    Text { text: qsTr("GROUND RX %1").arg(index + 1); color: root.primaryText; font.pixelSize: 12; font.bold: true; Layout.fillWidth: true }
                                    Rectangle {
                                        width: 8; height: 8; radius: 4
                                        color: radio.alive ? root.goodColor : "#718294"
                                    }
                                    Text { text: radio.alive ? qsTr("ONLINE") : qsTr("OFFLINE"); color: radio.alive ? root.goodColor : root.secondaryText; font.pixelSize: 9; font.bold: true }
                                }
                                Text {
                                    text: radio.card_type_as_string !== "N/A" ? radio.card_type_as_string : qsTr("Radio type unavailable")
                                    color: root.secondaryText
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                }
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 12
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text { text: radio.alive ? root.dbmText(radio.curr_rx_rssi_dbm) : "N/A"; color: root.primaryText; font.pixelSize: 18; font.bold: true }
                                        Text { text: qsTr("RSSI"); color: root.secondaryText; font.pixelSize: 9 }
                                    }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text { text: radio.alive ? root.percentText(radio.packet_loss_perc) : "N/A"; color: root.primaryText; font.pixelSize: 18; font.bold: true }
                                        Text { text: qsTr("PACKET LOSS"); color: root.secondaryText; font.pixelSize: 9 }
                                    }
                                }
                                Text {
                                    text: qsTr("SNR A1 / A2: %1 / %2").arg(radio.alive ? root.snrText(radio.rx_snr_antenna1) : "N/A").arg(radio.alive ? root.snrText(radio.rx_snr_antenna2) : "N/A")
                                    color: root.secondaryText
                                    font.pixelSize: 10
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text { text: qsTr("AIR RADIO"); color: root.primaryText; font.pixelSize: 14; font.bold: true }
                    Rectangle { Layout.fillWidth: true; height: 1; color: root.borderColor }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 90
                    radius: 10
                    color: root.panelColor
                    border.color: _wifi_card_air.alive ? "#285b54" : root.borderColor
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 18
                        Rectangle {
                            width: 10; height: 10; radius: 5
                            color: _wifi_card_air.alive ? root.goodColor : "#718294"
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 3
                            Text { text: _wifi_card_air.alive ? qsTr("AIR RADIO ONLINE") : qsTr("AIR RADIO OFFLINE"); color: root.primaryText; font.pixelSize: 13; font.bold: true }
                            Text { text: _wifi_card_air.card_type_as_string; color: root.secondaryText; font.pixelSize: 11 }
                        }
                        ColumnLayout {
                            spacing: 2
                            Text { text: _wifi_card_air.alive ? root.dbmText(_wifi_card_air.curr_rx_rssi_dbm) : "N/A"; color: root.primaryText; font.pixelSize: 17; font.bold: true }
                            Text { text: qsTr("RSSI"); color: root.secondaryText; font.pixelSize: 9 }
                        }
                        ColumnLayout {
                            spacing: 2
                            Text { text: _wifi_card_air.alive ? root.percentText(_wifi_card_air.packet_loss_perc) : "N/A"; color: root.primaryText; font.pixelSize: 17; font.bold: true }
                            Text { text: qsTr("PACKET LOSS"); color: root.secondaryText; font.pixelSize: 9 }
                        }
                        ColumnLayout {
                            spacing: 2
                            Text { text: _wifi_card_air.alive ? _wifi_card_air.card_temperature_status : "N/A"; color: root.primaryText; font.pixelSize: 13; font.bold: true }
                            Text { text: qsTr("TEMPERATURE"); color: root.secondaryText; font.pixelSize: 9 }
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    Layout.bottomMargin: 20
                    text: qsTr("All values are read from live OpenHD telemetry. N/A indicates that a valid value has not been received.")
                    color: root.secondaryText
                    font.pixelSize: 10
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
