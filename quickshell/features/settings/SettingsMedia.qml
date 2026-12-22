import qs.core
import qs.features.media
import QtQuick

Column {
    id: root
    width: parent ? parent.width : 0
    spacing: Theme.settingsGroupGap

    readonly property var visModes: ["off", "hover", "always"]
    readonly property var sources: Media.sources.indexOf(Theme.mediaSource) < 0 && Theme.mediaSource !== ""
        ? Media.sources.concat([Theme.mediaSource]) : Media.sources

    SettingsGroup {
        SettingsRow {
            label: "source"
            token: "mediaSource"

            SettingsSegmented {
                options: ["auto"].concat(root.sources)
                current: Theme.mediaSource === "" ? 0 : root.sources.indexOf(Theme.mediaSource) + 1
                onPicked: i => {
                    Cfg.set("mediaSource", i === 0 ? "" : root.sources[i - 1])
                    Cfg.flush()
                }
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "artwork background"
            token: "mediaCover"

            SettingsToggle {
                checked: Theme.mediaCover
                onToggled: on => {
                    Cfg.set("mediaCover", on)
                    Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "white text"
            token: "mediaWhiteText"
            off: Theme.paper ? "off in paper mode" : ""

            SettingsToggle {
                checked: Theme.mediaWhiteText
                onToggled: on => {
                    Cfg.set("mediaWhiteText", on)
                    Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "scrolling title"
            token: "mediaScroll"

            SettingsToggle {
                checked: Theme.mediaScroll
                onToggled: on => {
                    Cfg.set("mediaScroll", on)
                    Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "elapsed and remaining time"
            token: "mediaTimes"

            SettingsToggle {
                checked: Theme.mediaTimes
                onToggled: on => {
                    Cfg.set("mediaTimes", on)
                    Cfg.flush()
                }
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "card width"
            token: "mediaPillW"
            value: Theme.mediaPillW + " px"

            SettingsSlider {
                from: 240
                to: 440
                step: 2
                value: Theme.mediaPillW
                onMoved: v => Cfg.set("mediaPillW", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "album art size"
            token: "artS"
            value: Theme.artS + " px"

            SettingsSlider {
                from: 56
                to: 120
                step: 2
                value: Theme.artS
                onMoved: v => Cfg.set("artS", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }
    }

    SettingsGroup {
        SettingsRow {
            label: "visualizer"
            token: "visIdle"
            off: Theme.wide ? "off in wide mode" : ""

            SettingsSegmented {
                options: root.visModes
                current: Math.max(0, root.visModes.indexOf(Theme.visIdle))
                onPicked: i => {
                    Cfg.set("visIdle", root.visModes[i])
                    Cfg.flush()
                }
            }
        }

        SettingsRow {
            label: "bars"
            token: "visBars"
            value: Theme.visBars + ""
            off: Theme.wide ? "off in wide mode" : ""

            SettingsSlider {
                from: 3
                to: Theme.visBarsMax
                step: 1
                value: Theme.visBars
                onMoved: v => Cfg.set("visBars", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "bar width"
            token: "visBarW"
            value: Theme.visBarW + " px"
            off: Theme.wide ? "off in wide mode" : ""

            SettingsSlider {
                from: 1
                to: 8
                step: 1
                value: Theme.visBarW
                onMoved: v => Cfg.set("visBarW", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "peak height"
            token: "visMaxH"
            value: Theme.visMaxH + " px"
            off: Theme.wide ? "off in wide mode" : ""

            SettingsSlider {
                from: 6
                to: 32
                step: 1
                value: Theme.visMaxH
                onMoved: v => Cfg.set("visMaxH", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }

        SettingsRow {
            label: "frame rate"
            token: "visFps"
            value: Theme.visFps + " fps"
            off: Theme.wide ? "off in wide mode" : ""

            SettingsSlider {
                from: 24
                to: 144
                step: 1
                value: Theme.visFps
                onMoved: v => Cfg.set("visFps", Math.round(v))
                onCommitted: Cfg.flush()
            }
        }
    }
}
