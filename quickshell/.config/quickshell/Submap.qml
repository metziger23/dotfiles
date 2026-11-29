import QtQuick

import Quickshell
import Quickshell.Io

StyledText {
    readonly property string defaultActiveBorderColor:
        `hl.config({ general = { col = { active_border = { colors = {\
        'rgba(33ccffee)', 'rgba(00ff99ee)' }, angle = 45 } } } })`

    readonly property string resizeActiveBorderColor:
        `hl.config({ general = { col = { active_border = { colors = {\
        'rgba(ff0000ee)', 'rgba(ff4500ee)' }, angle = 45 } } } })`

    height: parent.height
    visible: text !== ""
    color: Colors.red

    function updateSubmap(data) {
        const activeBorderColor = data === "resize"
            ? resizeActiveBorderColor
            : defaultActiveBorderColor

        if (data === "") {
            text = data;
        } else {
            text = "submap: " + data;
        }

        Quickshell.execDetached(["hyprctl", "eval",
            activeBorderColor
        ])
    }
}
