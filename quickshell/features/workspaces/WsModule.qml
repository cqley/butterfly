import qs.core
import QtQuick

WorkspaceStrip {
    vert: Theme.wsVertical
    layoutFade: Workspaces.layoutFade
    index: Workspaces.index
    count: Workspaces.count
    total: Workspaces.total
    filled: Workspaces.filled
    urgent: Workspaces.urgent
}
