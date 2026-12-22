import qs.core
import QtQuick

Sheet {
    width: Theme.paperTapeW
    height: Theme.paperTapeH
    rotation: Theme.paperTapeTurn
    origin: Qt.point(300, 40)
    face: Theme.paperTape
    tear: Qt.vector2d(Theme.paperTear, 0)
    throwBy: Qt.vector2d(0.5, 1)
    soft: 2
    crease: 0.12
}
