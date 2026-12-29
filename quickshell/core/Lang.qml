pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root
    readonly property bool on: Theme.japanese
    readonly property string days: root.on ? "日月火水木金土" : "smtwtfs"

    readonly property var words: ({
        // common
        "on": "オン",
        "off": "オフ",
        "auto": "自動",
        "left": "左",
        "right": "右",
        "only": "のみ",
        "hover": "ホバー時",
        "always": "常時",
        "width": "幅",
        "height": "高さ",
        "spacing": "間隔",
        "style": "スタイル",
        "system": "システム",
        "unsupported": "非対応",
        "password": "パスワード",
        "password:": "パスワード:",
        "username": "ユーザー名",
        "name": "名前",
        "search": "検索",
        "no results": "見つかりません",
        "loading…": "読み込み中…",
        "‹ back": "‹ 戻る",
        "microphone": "マイク",
        "caps lock": "caps lock",

        // menus
        "no backend": "撮影ツールなし",
        "no wallpapers": "壁紙がありません",
        "no tray icons": "トレイは空です",
        "nothing playing": "再生していません",
        "no output": "出力なし",
        "no input": "入力なし",
        "no networks": "ネットワークなし",
        "no devices": "デバイスなし",
        "wifi not available": "wifi を使えません",
        "wifi off": "wifi オフ",
        "wifi on": "wifi オン",
        "wifi unavailable": "wifi を使えません",
        "couldn't turn wifi on": "wifi をオンにできませんでした",
        "couldn't turn wifi off": "wifi をオフにできませんでした",
        "nmcli not found": "nmcli が見つかりません",
        "no wifi device": "wifi デバイスがありません",
        "bluetooth not available": "bluetooth を使えません",
        "bluetooth blocked": "bluetooth はブロック中",
        "bluetooth unavailable": "bluetooth を使えません",
        "blocked by hardware": "ハードウェアで無効になっています",
        "no adapter found": "アダプターが見つかりません",
        "turning on…": "オンにしています…",
        "turning off…": "オフにしています…",
        "hidden network…": "非公開ネットワーク…",
        "unknown device": "不明なデバイス",
        "connecting…": "接続中…",
        "disconnecting…": "切断中…",
        "pairing…": "ペアリング中…",
        "wrong password": "パスワードが違います",
        "couldn't forget": "削除できませんでした",
        "couldn't pair": "ペアリングできませんでした",
        "couldn't connect": "接続できませんでした",
        "couldn't disconnect": "切断できませんでした",
        "timed out": "時間切れ",
        "authentication required": "認証が必要です",
        "authentication failed, try again": "認証に失敗しました。もう一度どうぞ",

        // notifications
        "do not disturb on": "おやすみモード オン",
        "do not disturb off": "おやすみモード オフ",
        "bluetooth on": "bluetooth オン",
        "bluetooth off": "bluetooth オフ",
        "connected": "接続しました",
        "disconnected": "切断しました",
        "usb connected": "usb を接続しました",
        "usb disconnected": "usb を取り外しました",
        "output changed": "出力先が変わりました",
        "charger connected": "充電器を接続しました",
        "charger disconnected": "充電器を外しました",
        "battery full": "満充電です",
        "battery charging": "充電中",
        "running on battery": "バッテリー駆動中",
        "charging complete": "充電完了",
        "screenshot saved": "スクリーンショットを保存しました",
        "screenshot failed": "スクリーンショットに失敗しました",
        "screenshot skipped": "スクリーンショットを省略しました",
        "screenshot unavailable": "スクリーンショットを撮れません",
        "copied to clipboard": "コピーしました",
        "clipboard unavailable": "コピーできません",
        "grim not found": "grim が見つかりません",
        "no active window": "アクティブなウィンドウがありません",
        "no window to capture": "撮影するウィンドウがありません",
        "previous capture still running": "前の撮影が終わっていません",
        "no output file": "ファイルが作られませんでした",
        "recording saved": "録画を保存しました",
        "recording failed": "録画に失敗しました",
        "recording unavailable": "録画できません",
        "no recorder found": "録画ツールが見つかりません",
        "recordBackend required": "recordBackend が必要です",
        "portal requires gsr": "portal には gsr が必要です",

        // settings
        "colours": "色",
        "motion": "動き",
        "bar": "バー",
        "icons": "アイコン",
        "clock & calendar": "時計とカレンダー",
        "workspaces": "ワークスペース",
        "dashboard": "ダッシュボード",
        "media": "メディア",
        "mixer": "ミキサー",
        "launcher": "ランチャー",
        "notifications": "通知",
        "recording": "録画",
        "off in wide mode": "ワイドでは無効",
        "off in retro mode": "レトロでは無効",
        "off in paper mode": "ペーパーでは無効",
        "off in notch mode": "ノッチでは無効",

        // style
        "retro": "レトロ",
        "dark border": "暗い枠線",
        "paper": "ペーパー",
        "glass": "ガラス",
        "glass tint": "ガラスの濃さ",
        "corner rounding": "角の丸み",
        "font size": "文字の大きさ",
        "drop shadow": "影",
        "shadow strength": "影の濃さ",
        "shadow blur": "影のぼかし",
        "shadow spread": "影の広がり",
        "shadow lift": "影の高さ",
        "edge shadow": "縁の影",

        // colours
        "primary colour": "メインカラー",
        "accent colour": "アクセントカラー",
        "custom colour": "カスタムカラー",
        "white clock": "白い時計",
        "white knobs": "白いつまみ",
        "white settings text": "設定の文字を白に",
        "wallpaper folder": "壁紙フォルダー",

        // motion
        "spring response": "ばねの速さ",
        "spring damping": "ばねの減衰",
        "transition": "切り替え時間",
        "micro-transition": "細かな切り替え時間",
        "bounce": "バウンド",
        "bounce speed": "バウンドの速さ",
        "bounce damping": "バウンドの減衰",
        "overshoot limit": "行き過ぎの上限",
        "close dip": "閉じるときの沈み",
        "dip when switching menus": "メニュー切り替え時の沈み",
        "dashboard bounce speed": "ダッシュボードの速さ",
        "dashboard bounce damping": "ダッシュボードの減衰",
        "workspace long jump easing": "遠いワークスペースへの緩急",
        "workspace layout change": "ワークスペース配置の切り替え",
        "blur reveal": "ぼかし表示",

        // bar
        "wide bar": "ワイドバー",
        "notch mode": "ノッチモード",
        "text edge distance": "文字と端の距離",
        "side padding": "左右の余白",
        "gap from the screen edge": "画面端からの距離",
        "pop-out width": "ポップアウトの幅",
        "pop-out height": "ポップアウトの高さ",
        "pop-out drop": "ポップアウトの下がり",
        "hover target growth": "ホバー範囲の広がり",

        // icons
        "wifi": "wifi",
        "wifi side": "wifi の位置",
        "battery": "バッテリー",
        "battery side": "バッテリーの位置",
        "charge ring": "充電リング",
        "mic in use dot": "マイク使用中の点",
        "mic in use side": "マイク使用中の点の位置",
        "muted mic side": "ミュート表示の位置",
        "recording dot side": "録画の点の位置",

        // clock
        "time format": "時刻の形式",
        "24-hour": "24時間",
        "12-hour": "12時間",
        "clock size": "時計の大きさ",
        "gap to the side modules": "左右の項目との間隔",
        "days in the week strip": "週表示の日数",
        "today highlight": "今日の強調",
        "other-month days": "前後の月の日付",

        // workspaces
        "show workspaces": "ワークスペースを表示",
        "placement": "位置",
        "gap to the clock": "時計との間隔",
        "breathing room in the pill": "ピル内の余白",
        "dots": "点",
        "bars": "棒",
        "visible workspaces": "表示する数",
        "click to switch": "クリックで切り替え",
        "show briefly when switching": "切り替え時に一時表示",
        "accent the active workspace": "現在地を強調",
        "dot size": "点の大きさ",
        "active width": "現在地の幅",
        "active thickness": "現在地の太さ",
        "bar width": "棒の幅",
        "bar height": "棒の高さ",
        "active bar width": "現在地の棒の幅",
        "active bar height": "現在地の棒の高さ",
        "empty workspace opacity": "空のときの濃さ",
        "workspace with windows opacity": "使用中の濃さ",

        // dashboard
        "show the date": "日付を表示",
        "show the weekday": "曜日を表示",
        "show notifications": "通知を表示",
        "show wifi": "wifi を表示",
        "show bluetooth": "bluetooth を表示",
        "show volume": "音量を表示",
        "show battery": "バッテリーを表示",
        "breathing room at the edges": "端の余白",
        "gap between status icons": "アイコンの間隔",

        // media
        "source": "ソース",
        "artwork background": "ジャケットを背景に",
        "white text": "白い文字",
        "scrolling title": "曲名をスクロール",
        "elapsed and remaining time": "経過時間と残り時間",
        "card width": "カードの幅",
        "album art size": "ジャケットの大きさ",
        "visualizer": "ビジュアライザー",
        "peak height": "最大の高さ",
        "frame rate": "フレームレート",

        // mixer
        "show percentages": "パーセントを表示",
        "show per-app streams": "アプリごとに表示",
        "show device labels": "デバイス名を表示",
        "scroll step": "スクロールの刻み",
        "track height": "トラックの高さ",

        // launcher
        "rows shown": "表示する行数",
        "row height": "行の高さ",

        // notification settings
        "popup width": "通知の幅",
        "popup body lines": "本文の行数",
        "popup time": "表示時間",
        "popup time (critical)": "表示時間 (重要)",
        "device battery": "デバイスの電池",
        "ring": "リング",
        "percent": "パーセント",
        "rows in the center": "通知センターの行数",
        "history kept": "履歴の件数",

        // recording settings
        "desktop audio": "デスクトップ音声",
        "show cursor": "カーソルを表示",
        "recorder": "録画ツール",
        "folder": "フォルダー",

        // system
        "display": "ディスプレイ",
        "monitor": "モニター",
        "reset": "リセット",
        "reset everything to defaults": "すべて初期設定に戻す",
        "nothing changed": "変更なし"
    })

    readonly property var shapes: [
        [/^(\d+) changed$/, "$1件変更"],
        [/^exited (.+)$/, "終了コード $1"],
        [/^active window capture needs (.+)$/, "アクティブウィンドウの撮影には $1 が必要です"],
        [/^window capture needs (.+)$/, "ウィンドウの撮影には $1 が必要です"]
    ]

    function word(text) {
        if (root.words.hasOwnProperty(text))
            return root.words[text]
        const hit = root.shapes.find(s => s[0].test(text))
        return hit ? text.replace(hit[0], hit[1]) : text
    }

    function say(text) {
        const s = String(text)
        return root.on ? s.split(" · ").map(root.word).join(" · ") : s
    }

    function summary(n) {
        return n.system ? root.say(n.summary) : n.summary
    }

    function body(n) {
        const named = ["net", "bluetooth", "usb", "audio"].indexOf(n.kind) >= 0 && !n.critical && n.urgency !== NotificationUrgency.Critical
        return n.system && !named ? root.say(n.body) : n.body
    }

    function month(date) {
        return root.on ? date.getFullYear() + "年" + (date.getMonth() + 1) + "月"
                       : Qt.formatDate(date, "MMMM yyyy").toLowerCase()
    }

    function date(date, weekday, day) {
        if (root.on) {
            const w = root.days[date.getDay()]
            const d = (date.getMonth() + 1) + "月" + date.getDate() + "日"
            return !day ? weekday ? w + "曜日" : "" : weekday ? d + " (" + w + ")" : d
        }
        const w = weekday ? Qt.formatDate(date, Theme.dashWeekdayFormat).toLowerCase() : ""
        const d = day ? Qt.formatDate(date, Theme.dashDateFormat).toLowerCase() : ""
        return w !== "" && d !== "" ? w + ", " + d : w + d
    }
}
