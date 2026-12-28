import QtQuick
import Quickshell.Io
import qs.Ui

// Solo se ve mientras ecoder graba. Un clic termina la grabación, igual que F10.
BarWidget {
  id: root
  moduleName: "ecoder.grabando"

  property bool recording: false

  visible: recording
  implicitWidth: recording ? button.implicitWidth : 0
  implicitHeight: recording ? button.implicitHeight : 0

  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: if (!status.running) status.running = true
  }

  Process {
    id: status
    command: ["sh", "-c", "exec \"$HOME/.local/bin/ecoder\" estado"]
    onExited: function(exitCode) { root.recording = exitCode === 0 }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰑊"
    active: true
    tooltipText: "Grabando reunión (clic para terminar)"
    onPressed: function() {
      if (!root.bar) return
      // Se apaga ya: otro clic empezaría una grabación nueva.
      root.recording = false
      root.bar.run("$HOME/.local/bin/ecoder")
    }
  }
}
