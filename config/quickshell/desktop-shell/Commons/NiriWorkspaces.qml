pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root

    readonly property string socketPath: Quickshell.env("NIRI_SOCKET")
    readonly property bool available: socketPath !== ""
    property var workspaces: []
    readonly property string focusedOutput: workspaces.find(workspace => workspace.is_focused)?.output ?? ""

    function handleEvent(line) {
        let event
        try {
            event = JSON.parse(line)
        } catch (error) {
            return
        }

        if (event.WorkspacesChanged) {
            workspaces = event.WorkspacesChanged.workspaces
        } else if (event.WorkspaceActivated) {
            const activation = event.WorkspaceActivated
            const workspace = workspaces.find(candidate => candidate.id === activation.id)
            if (!workspace) return

            workspaces = workspaces.map(candidate => ({
                ...candidate,
                is_active: candidate.output === workspace.output
                    ? candidate.id === activation.id : candidate.is_active,
                is_focused: activation.focused ? candidate.id === activation.id : candidate.is_focused
            }))
        } else if (event.WorkspaceActiveWindowChanged) {
            const change = event.WorkspaceActiveWindowChanged
            workspaces = workspaces.map(workspace => workspace.id === change.workspace_id
                ? { ...workspace, active_window_id: change.active_window_id } : workspace)
        }
    }

    function focus(id) {
        if (!available || !Number.isSafeInteger(id)) return
        const request = JSON.stringify({ Action: { FocusWorkspace: { reference: { Id: id } } } })
        Quickshell.execDetached(["sh", "-c", 'printf "%s\\n" "$1" | niri msg raw-request', "sh", request])
    }

    property Socket stream: Socket {
        path: root.socketPath
        connected: root.available
        parser: SplitParser {
            onRead: line => root.handleEvent(line)
        }
        onError: if (root.available) reconnect.restart()
        onConnectedChanged: {
            if (connected) {
                root.workspaces = []
                write('"EventStream"\n')
                flush()
            } else if (root.available) {
                reconnect.restart()
            }
        }
    }

    property Timer retryTimer: Timer {
        id: reconnect
        interval: 1000
        onTriggered: if (!root.stream.connected) root.stream.connected = true
    }
}
