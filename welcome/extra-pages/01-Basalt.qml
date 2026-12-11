import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.welcome

GenericPage {
    heading: "Welcome to Basalt Linux"
    description: "<p>Basalt Linux is an Atomic Workflow workstation: "
        + "the system is immutable, updates are safe, and rollback is always one reboot away.</p>"
        + "<p>It is built agent-ready — your AI coding agents and development tools, "
        + "wired up from the first boot, with your own credentials.</p>"
        + "<p>Learn more at <a href=\"https://basaltlinux.gitlab.io/\">basaltlinux.gitlab.io</a></p>"

    Kirigami.Icon {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: Kirigami.Units.gridUnit * 8
        implicitHeight: Kirigami.Units.gridUnit * 8
        source: "basalt-logo"
    }
}
