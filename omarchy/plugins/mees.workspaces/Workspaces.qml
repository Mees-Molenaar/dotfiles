import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "omarchy.workspaces"

  // Match Omarchy's monitor-workspaces.lua: each display owns ten global IDs.
  readonly property int slots: 10
  readonly property int permanentSlots: 9
  readonly property var monitor: {
    var window = root.QsWindow.window
    return window && window.screen ? Hyprland.monitorFor(window.screen) : Hyprland.focusedMonitor
  }
  readonly property string monitorName: monitor ? monitor.name : ""
  readonly property int activeId: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : -1
  property var blocks: ({})
  readonly property int block: blocks[monitorName] ?? (activeId > 0 ? blockOf(activeId) : 0)

  FileView {
    path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/omarchy/monitors/workspaces"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoadFailed: root.blocks = ({})
    onLoaded: {
      var next = {}
      for (var line of text().split("\n")) {
        var fields = line.split("\t")
        if (fields.length >= 3 && fields[1]) next[fields[1]] = parseInt(fields[0], 10)
      }
      root.blocks = next
    }
  }

  // Quickshell can miss changes on the other display when workspaces move.
  Connections {
    target: Hyprland
    function onRawEvent(event) {
      var name = event ? event.name : ""
      if ((name === "workspacev2" && root.monitor && root.monitor.focused) ||
          name === "moveworkspacev2" || name === "changeworkspaceid") {
        Hyprland.refreshMonitors()
        Hyprland.refreshWorkspaces()
      }
    }
  }

  function blockOf(id) { return Math.floor((id - 1) / root.slots) }
  function slotOf(id) { return (id - 1) % root.slots + 1 }

  function workspaceById(id) {
    var values = Hyprland.workspaces.values
    for (var i = 0; i < values.length; i++) {
      if (values[i].id === id) return values[i]
    }

    return null
  }

  function workspaceIds() {
    var ids = []
    var guests = []
    for (var slot = 1; slot <= root.permanentSlots; slot++) ids.push(root.block * root.slots + slot)
    var values = Hyprland.workspaces.values

    for (var i = 0; i < values.length; i++) {
      var id = values[i].id
      if (id <= 0) continue
      if (root.blockOf(id) === root.block) {
        if (ids.indexOf(id) === -1) ids.push(id)
      } else if (values[i].monitor && values[i].monitor.name === root.monitorName) {
        guests.push(id)
      }
    }

    guests.sort(function(left, right) { return left - right })
    return ids.concat(guests)
  }

  function focusWorkspace(id) {
    if (root.blockOf(id) === root.block) {
      Hyprland.dispatch("o.workspaces.focus(" + root.slotOf(id) + ", \"" + root.monitorName + "\")")
    } else {
      Hyprland.dispatch("hl.dsp.focus({ workspace = \"" + id + "\" })")
    }
  }

  readonly property real trailingGap: root.vertical ? 0 : Style.spaceReal(1.5)

  implicitWidth: grid.implicitWidth + trailingGap
  implicitHeight: grid.implicitHeight

  GridLayout {
    id: grid
    anchors.fill: parent
    anchors.rightMargin: root.trailingGap
    columns: root.vertical ? 1 : root.workspaceIds().length
    columnSpacing: root.vertical ? 0 : Style.space(1)
    rowSpacing: root.vertical ? Style.space(2) : 0

    Repeater {
      model: root.workspaceIds()

      WidgetButton {
        required property int modelData

        readonly property var workspace: root.workspaceById(modelData)
        readonly property bool occupied: workspace !== null && workspace.toplevels.values.length > 0
        readonly property bool focused: root.activeId === modelData
        readonly property int slot: root.slotOf(modelData)
        required property int index
        readonly property bool firstGuest: root.blockOf(modelData) !== root.block && root.blockOf(root.workspaceIds()[index - 1]) === root.block
        Layout.leftMargin: firstGuest && !root.vertical ? Style.space(6) : 0
        Layout.topMargin: firstGuest && root.vertical ? Style.space(6) : 0

        bar: root.bar
        text: focused ? "\uDB85\uDCFB" : (slot === root.slots ? "0" : String(slot))
        opacity: occupied || focused ? 1 : 0.5
        horizontalMargin: 6
        verticalPadding: 6
        fixedWidth: root.vertical ? root.barSize : Style.space(20)
        fixedHeight: root.barSize
        onPressed: function() { root.focusWorkspace(modelData) }
      }
    }
  }
}
