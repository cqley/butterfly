pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root
    readonly property int at: ["ja", "zh"].indexOf(Theme.language)
    readonly property bool on: root.at >= 0
    readonly property bool chinese: Theme.language === "zh"
    readonly property string days: ["smtwtfs", "日月火水木金土", "日一二三四五六"][root.at + 1]
    readonly property string hanFont: ["Noto Sans CJK SC", "Noto Sans SC", "Source Han Sans SC"].find(f => Qt.fontFamilies().indexOf(f) >= 0) || ""

    readonly property var words: ({
        // common
        "on": ["オン", "开"],
        "off": ["オフ", "关"],
        "auto": ["自動", "自动"],
        "left": ["左", "左"],
        "right": ["右", "右"],
        "only": ["単独", "单独"],
        "hover": ["ホバー時", "悬停时"],
        "always": ["常時", "始终"],
        "width": ["幅", "宽度"],
        "height": ["高さ", "高度"],
        "spacing": ["間隔", "间距"],
        "style": ["スタイル", "样式"],
        "system": ["システム", "系统"],
        "unsupported": ["非対応", "不支持"],
        "password": ["パスワード", "密码"],
        "password:": ["パスワード:", "密码:"],
        "username": ["ユーザー名", "用户名"],
        "name": ["名前", "名称"],
        "search": ["検索", "搜索"],
        "no results": ["見つかりません", "无结果"],
        "loading…": ["読み込み中…", "加载中…"],
        "‹ back": ["‹ 戻る", "‹ 返回"],
        "microphone": ["マイク", "麦克风"],
        "caps lock": ["caps lock", "大写锁定"],

        // menus
        "no backend": ["撮影ツールなし", "无截图工具"],
        "no wallpapers": ["壁紙がありません", "没有壁纸"],
        "no tray icons": ["トレイアイコンなし", "没有托盘图标"],
        "nothing playing": ["再生中のメディアなし", "未在播放"],
        "no output": ["出力なし", "无输出"],
        "no input": ["入力なし", "无输入"],
        "no networks": ["ネットワークなし", "没有网络"],
        "no devices": ["デバイスなし", "没有设备"],
        "wifi not available": ["wifi を利用できません", "wifi 不可用"],
        "wifi off": ["wifi オフ", "wifi 已关闭"],
        "wifi on": ["wifi オン", "wifi 已开启"],
        "wifi unavailable": ["wifi を利用できません", "wifi 不可用"],
        "couldn't turn wifi on": ["wifi をオンにできませんでした", "无法开启 wifi"],
        "couldn't turn wifi off": ["wifi をオフにできませんでした", "无法关闭 wifi"],
        "nmcli not found": ["nmcli が見つかりません", "未找到 nmcli"],
        "no wifi device": ["wifi デバイスがありません", "没有 wifi 设备"],
        "bluetooth not available": ["bluetooth を利用できません", "蓝牙不可用"],
        "bluetooth blocked": ["bluetooth がブロックされています", "蓝牙已被禁用"],
        "bluetooth unavailable": ["bluetooth を利用できません", "蓝牙不可用"],
        "blocked by hardware": ["ハードウェアで無効になっています", "已被硬件禁用"],
        "no adapter found": ["アダプターが見つかりません", "未找到适配器"],
        "turning on…": ["オンにしています…", "正在开启…"],
        "turning off…": ["オフにしています…", "正在关闭…"],
        "hidden network…": ["非公開ネットワーク…", "隐藏的网络…"],
        "unknown device": ["不明なデバイス", "未知设备"],
        "connecting…": ["接続中…", "正在连接…"],
        "disconnecting…": ["切断中…", "正在断开…"],
        "pairing…": ["ペアリング中…", "正在配对…"],
        "wrong password": ["パスワードが正しくありません", "密码错误"],
        "couldn't forget": ["削除できませんでした", "无法忽略"],
        "couldn't pair": ["ペアリングできませんでした", "无法配对"],
        "couldn't connect": ["接続できませんでした", "无法连接"],
        "couldn't disconnect": ["切断できませんでした", "无法断开连接"],
        "timed out": ["タイムアウトしました", "已超时"],
        "authentication required": ["認証が必要です", "需要认证"],
        "authentication failed, try again": ["認証に失敗しました。もう一度お試しください", "认证失败，请重试"],

        // notifications
        "do not disturb on": ["おやすみモード オン", "勿扰模式已开启"],
        "do not disturb off": ["おやすみモード オフ", "勿扰模式已关闭"],
        "bluetooth on": ["bluetooth オン", "蓝牙已开启"],
        "bluetooth off": ["bluetooth オフ", "蓝牙已关闭"],
        "connected": ["接続しました", "已连接"],
        "disconnected": ["切断しました", "已断开连接"],
        "usb connected": ["usb デバイスを接続しました", "usb 设备已连接"],
        "usb disconnected": ["usb デバイスを取り外しました", "usb 设备已断开"],
        "output changed": ["出力先を切り替えました", "输出设备已切换"],
        "charger connected": ["充電器を接続しました", "充电器已连接"],
        "charger disconnected": ["充電器を取り外しました", "充电器已断开"],
        "battery full": ["バッテリーは満充電です", "电池已充满"],
        "battery charging": ["バッテリーを充電中", "电池正在充电"],
        "running on battery": ["バッテリーで動作中", "正在使用电池供电"],
        "charging complete": ["充電完了", "充电完成"],
        "screenshot saved": ["スクリーンショットを保存しました", "截图已保存"],
        "screenshot failed": ["スクリーンショットを撮影できませんでした", "截图失败"],
        "screenshot skipped": ["スクリーンショットをスキップしました", "已跳过截图"],
        "screenshot unavailable": ["スクリーンショットを利用できません", "无法截图"],
        "copied to clipboard": ["クリップボードにコピーしました", "已复制到剪贴板"],
        "clipboard unavailable": ["クリップボードを利用できません", "剪贴板不可用"],
        "grim not found": ["grim が見つかりません", "未找到 grim"],
        "no active window": ["アクティブなウィンドウがありません", "没有活动窗口"],
        "no window to capture": ["撮影できるウィンドウがありません", "没有可截取的窗口"],
        "previous capture still running": ["前回の撮影がまだ終わっていません", "上一次截图尚未完成"],
        "no output file": ["ファイルが作成されませんでした", "未生成文件"],
        "recording saved": ["録画を保存しました", "录屏已保存"],
        "recording failed": ["録画に失敗しました", "录屏失败"],
        "recording unavailable": ["録画を利用できません", "无法录屏"],
        "no recorder found": ["録画ツールが見つかりません", "未找到录屏工具"],
        "recordBackend required": ["recordBackend の設定が必要です", "需要设置 recordBackend"],
        "portal requires gsr": ["portal には gsr が必要です", "portal 需要 gsr"],

        // settings
        "colours": ["カラー", "颜色"],
        "motion": ["アニメーション", "动画"],
        "bar": ["バー", "状态栏"],
        "icons": ["アイコン", "图标"],
        "clock & calendar": ["時計とカレンダー", "时钟与日历"],
        "workspaces": ["ワークスペース", "工作区"],
        "dashboard": ["ダッシュボード", "仪表盘"],
        "media": ["メディア", "媒体"],
        "mixer": ["ミキサー", "混音器"],
        "launcher": ["ランチャー", "启动器"],
        "notifications": ["通知", "通知"],
        "recording": ["録画", "录屏"],
        "off in wide mode": ["ワイドモードでは無効", "宽栏模式下不可用"],
        "off in retro mode": ["レトロモードでは無効", "复古模式下不可用"],
        "off in paper mode": ["ペーパーモードでは無効", "纸张模式下不可用"],
        "off in notch mode": ["ノッチモードでは無効", "刘海模式下不可用"],

        // style
        "retro": ["レトロ", "复古"],
        "dark border": ["暗い枠線", "深色边框"],
        "paper": ["ペーパー", "纸张"],
        "glass": ["ガラス", "玻璃"],
        "glass tint": ["ガラスの色の濃さ", "玻璃着色"],
        "corner rounding": ["角の丸み", "圆角"],
        "font size": ["文字サイズ", "字体大小"],
        "drop shadow": ["ドロップシャドウ", "投影"],
        "shadow strength": ["影の濃さ", "阴影强度"],
        "shadow blur": ["影のぼかし", "阴影模糊"],
        "shadow spread": ["影の広がり", "阴影扩展"],
        "shadow lift": ["影の下方向のずれ", "阴影下移"],
        "edge shadow": ["縁の影", "边缘阴影"],

        // colours
        "primary colour": ["メインカラー", "主色"],
        "accent colour": ["アクセントカラー", "强调色"],
        "custom colour": ["カスタムカラー", "自定义颜色"],
        "white clock": ["時計を白にする", "白色时钟"],
        "white knobs": ["つまみを白にする", "白色滑块"],
        "white settings text": ["設定の文字を白にする", "设置文字使用白色"],
        "wallpaper folder": ["壁紙フォルダー", "壁纸文件夹"],

        // motion
        "spring response": ["スプリングの応答時間", "弹簧响应时间"],
        "spring damping": ["スプリングの減衰", "弹簧阻尼"],
        "transition": ["切り替えの時間", "过渡时长"],
        "micro-transition": ["細かな動きの時間", "微过渡时长"],
        "bounce": ["バウンス", "回弹"],
        "bounce speed": ["バウンスの速さ", "回弹速度"],
        "bounce damping": ["バウンスの減衰", "回弹阻尼"],
        "overshoot limit": ["行き過ぎ量の上限", "过冲上限"],
        "close dip": ["閉じるときの沈み込み", "关闭时的下沉"],
        "dip when switching menus": ["メニュー切り替え時の沈み込み", "切换菜单时下沉"],
        "dashboard bounce speed": ["ダッシュボードのバウンスの速さ", "仪表盘回弹速度"],
        "dashboard bounce damping": ["ダッシュボードのバウンスの減衰", "仪表盘回弹阻尼"],
        "workspace long jump easing": ["離れたワークスペースへの移動の緩急", "工作区远距离切换缓动"],
        "workspace layout change": ["ワークスペース配置の切り替え時間", "工作区布局切换时长"],
        "blur reveal": ["ぼかしながら表示", "模糊显现"],

        // bar
        "wide bar": ["ワイドバー", "宽栏"],
        "notch mode": ["ノッチモード", "刘海模式"],
        "text edge distance": ["文字と端の間隔", "文字与边缘的距离"],
        "side padding": ["左右の余白", "左右边距"],
        "gap from the screen edge": ["画面の端との間隔", "与屏幕边缘的距离"],
        "pop-out width": ["ポップアウトの幅", "弹出宽度"],
        "pop-out height": ["ポップアウトの高さ", "弹出高度"],
        "pop-out drop": ["ポップアウト時の下降量", "弹出下移距离"],
        "hover target growth": ["ホバー範囲の拡大", "悬停区域扩展"],

        // icons
        "wifi side": ["wifi の位置", "wifi 位置"],
        "battery": ["バッテリー", "电池"],
        "battery side": ["バッテリーの位置", "电池位置"],
        "charge ring": ["充電残量リング", "电量环"],
        "mic in use dot": ["マイク使用中の表示", "麦克风使用指示点"],
        "mic in use side": ["マイク使用中の表示位置", "麦克风使用指示点位置"],
        "muted mic side": ["マイクミュートの表示位置", "麦克风静音图标位置"],
        "recording dot side": ["録画中の表示位置", "录屏指示点位置"],

        // clock
        "time format": ["時刻の形式", "时间格式"],
        "24-hour": ["24時間", "24 小时"],
        "12-hour": ["12時間", "12 小时"],
        "clock size": ["時計のサイズ", "时钟大小"],
        "gap to the side modules": ["左右の項目との間隔", "与两侧项目的间距"],
        "days in the week strip": ["週表示の日数", "周视图天数"],
        "today highlight": ["今日の強調表示", "今日高亮"],
        "other-month days": ["前後の月の日付", "非本月日期"],

        // workspaces
        "show workspaces": ["ワークスペースを表示", "显示工作区"],
        "placement": ["位置", "位置"],
        "gap to the clock": ["時計との間隔", "与时钟的间距"],
        "breathing room in the pill": ["バー内の余白", "栏内留白"],
        "dots": ["ドット", "圆点"],
        "bars": ["バー", "条形"],
        "visible workspaces": ["ワークスペースの表示数", "显示的工作区数量"],
        "click to switch": ["クリックで切り替え", "点击切换"],
        "show briefly when switching": ["切り替え時に一時表示", "切换时短暂显示"],
        "accent the active workspace": ["アクティブなワークスペースを強調", "突出显示当前工作区"],
        "dot size": ["ドットのサイズ", "圆点大小"],
        "active width": ["アクティブなドットの幅", "当前圆点宽度"],
        "active thickness": ["アクティブなドットの太さ", "当前圆点粗细"],
        "bar width": ["バーの幅", "条形宽度"],
        "bar height": ["バーの高さ", "条形高度"],
        "active bar width": ["アクティブなバーの幅", "当前条形宽度"],
        "active bar height": ["アクティブなバーの高さ", "当前条形高度"],
        "empty workspace opacity": ["空のワークスペースの不透明度", "空工作区不透明度"],
        "workspace with windows opacity": ["使用中のワークスペースの不透明度", "有窗口的工作区不透明度"],

        // dashboard
        "show the date": ["日付を表示", "显示日期"],
        "show the weekday": ["曜日を表示", "显示星期"],
        "show notifications": ["通知を表示", "显示通知"],
        "show wifi": ["wifi を表示", "显示 wifi"],
        "show bluetooth": ["bluetooth を表示", "显示蓝牙"],
        "show volume": ["音量を表示", "显示音量"],
        "show battery": ["バッテリーを表示", "显示电池"],
        "breathing room at the edges": ["端の余白", "边缘留白"],
        "gap between status icons": ["ステータスアイコンの間隔", "状态图标间距"],

        // media
        "source": ["再生元", "播放来源"],
        "artwork background": ["アートワークを背景に表示", "封面背景"],
        "white text": ["文字を白にする", "白色文字"],
        "scrolling title": ["曲名をスクロール", "滚动标题"],
        "elapsed and remaining time": ["経過時間と残り時間", "已播放和剩余时间"],
        "card width": ["カードの幅", "卡片宽度"],
        "album art size": ["アートワークのサイズ", "封面大小"],
        "visualizer": ["ビジュアライザー", "音频可视化"],
        "peak height": ["最大の高さ", "最大高度"],
        "frame rate": ["フレームレート", "帧率"],

        // mixer
        "show percentages": ["パーセントを表示", "显示百分比"],
        "show per-app streams": ["アプリごとの音量を表示", "显示各应用音量"],
        "show device labels": ["デバイス名を表示", "显示设备名称"],
        "scroll step": ["スクロール時の変化量", "滚动步长"],
        "track height": ["スライダーの高さ", "滑轨高度"],

        // launcher
        "rows shown": ["表示する行数", "显示行数"],
        "row height": ["行の高さ", "行高"],

        // notification settings
        "popup width": ["ポップアップの幅", "弹窗宽度"],
        "popup body lines": ["ポップアップの本文の行数", "弹窗正文行数"],
        "popup time": ["ポップアップの表示時間", "弹窗显示时间"],
        "popup time (critical)": ["ポップアップの表示時間 (緊急)", "弹窗显示时间 (紧急)"],
        "device battery": ["デバイスのバッテリー", "设备电量"],
        "ring": ["リング", "圆环"],
        "percent": ["パーセント", "百分比"],
        "rows in the center": ["通知センターの行数", "通知中心行数"],
        "history kept": ["履歴の保存件数", "历史记录保留数量"],

        // recording settings
        "desktop audio": ["デスクトップ音声", "桌面音频"],
        "show cursor": ["カーソルを表示", "显示光标"],
        "recorder": ["録画ツール", "录屏工具"],
        "folder": ["フォルダー", "文件夹"],

        // system
        "display": ["ディスプレイ", "显示"],
        "monitor": ["モニター", "显示器"],
        "language": ["言語", "语言"],
        "reset": ["リセット", "重置"],
        "reset everything to defaults": ["すべての設定を初期値に戻す", "将所有设置恢复为默认值"],
        "nothing changed": ["変更なし", "无更改"]
    })

    readonly property var shapes: [
        [/^(\d+) changed$/, "$1件の変更", "已更改 $1 项"],
        [/^exited (.+)$/, "終了コード $1", "退出码 $1"],
        [/^active window capture needs (.+)$/, "アクティブウィンドウの撮影には $1 が必要です", "截取活动窗口需要 $1"],
        [/^window capture needs (.+)$/, "ウィンドウの撮影には $1 が必要です", "截取窗口需要 $1"]
    ]

    function word(text) {
        if (root.words.hasOwnProperty(text))
            return root.words[text][root.at]
        const hit = root.shapes.find(s => s[0].test(text))
        return hit ? text.replace(hit[0], hit[1 + root.at]) : text
    }

    function say(text) {
        const s = String(text)
        return root.on ? s.split(" · ").map(root.word).join(" · ") : s
    }

    function face(text, base) {
        return root.chinese && root.hanFont !== "" && /[\u3400-\u9fff]/.test(text) ? root.hanFont : base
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
            const full = root.chinese ? "星期" + w : w + "曜日"
            const brief = root.chinese ? " 周" + w : " (" + w + ")"
            return !day ? weekday ? full : "" : weekday ? d + brief : d
        }
        const w = weekday ? Qt.formatDate(date, Theme.dashWeekdayFormat).toLowerCase() : ""
        const d = day ? Qt.formatDate(date, Theme.dashDateFormat).toLowerCase() : ""
        return w !== "" && d !== "" ? w + ", " + d : w + d
    }
}
