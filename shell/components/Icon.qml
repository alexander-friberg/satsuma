import QtQuick
import Quickshell.Io
import qs.theme

// A bundled Lucide icon, tinted to a Theme color. Draws no outline or fill of its
// own; Pill, IconButton and later components use it for their glyphs.
Item {
    id: root

    // Lucide name, e.g. "wifi" (see tokens.md, Icons).
    property string name
    property int size: Theme.iconBar
    property color color: Theme.text
    // Lucide units. Component glyphs pass Theme.lucideStroke(Theme.stroke, size).
    property real strokeWidth: Theme.iconStroke
    // Fill the outline with the same colour: a solid glyph (the charging bolt, #114).
    property bool filled: false

    implicitWidth: size
    implicitHeight: size

    function render(): void {
        if (!file.hasText)
            return;
        let svg = file.text()
            .replace(/stroke-width="[^"]*"/, `stroke-width="${root.strokeWidth}"`);
        if (root.filled)
            svg = svg.replace(/fill="none"/, `fill="currentColor"`);
        svg = svg.replace(/currentColor/g, Qt.rgba(root.color.r, root.color.g, root.color.b, 1).toString());
        image.source = "data:image/svg+xml;utf8," + encodeURIComponent(svg);
    }

    onColorChanged: render()
    onFilledChanged: render()
    onStrokeWidthChanged: render()

    FileView {
        id: file

        // True once the current path's text has been read.
        property bool hasText: false

        path: root.name ? Theme.icon(root.name) : ""
        onPathChanged: hasText = false
        onLoaded: {
            hasText = true;
            root.render();
        }
    }

    Image {
        id: image

        anchors.fill: parent
        sourceSize: Qt.size(root.size, root.size)
        // SVG reads #AARRGGBB differently from Qt: tint opaque, apply alpha here.
        opacity: root.color.a
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
}
