import AppKit
import AppTestKit
import SwiftUI

/// Pictures of the pages with a made-up device (tools/snap.sh). Nothing real is read or changed.
@MainActor
enum Snapshot {
    /// True when this run is only for pictures.
    static func run(_ model: AppModel) -> Bool {
        guard let run = SnapshotRun.requested() else { return false }
        Task {
            await run.start(mainFrame: NSRect(x: 80, y: 80, width: 1060, height: 900))
            await run.shootPages(["welcome", "connect", "choose"]) { page in
                switch page {
                case "connect":
                    model.device = nil
                    model.goConnect()
                case "choose":
                    model.device = device
                    model.choose = ChooseModel(app: model, device: device)
                    model.page = .choose
                default:
                    model.device = nil
                    model.page = .welcome
                }
            }
            await run.shootSettings(tabs: ["general"], open: {
                // The Settings… item of the app menu, by its shortcut.
                guard let menu = NSApp.mainMenu?.items.first?.submenu,
                      let i = menu.items.firstIndex(where: { $0.keyEquivalent == "," }) else { return }
                menu.performActionForItem(at: i)
            }, select: { _ in })
            run.finish()
        }
        return true
    }

    static let device: PhoneDevice = {
        var d = PhoneDevice(serial: "DEMO0000000000")
        d.manufacturer = "Xiaomi"; d.brand = "Redmi"; d.model = "Note 14 Pro"; d.serialNo = "DEMO"
        d.androidVersion = "16"; d.sdk = 36; d.ramMb = 7800; d.homePackage = "com.miui.home"; d.setupComplete = true
        d.storageTotalMb = 244000; d.storageFreeMb = 121500
        d.enabled = [
            "com.google.android.feedback", "com.android.traceur", "com.android.egg", "com.google.android.partnersetup",
            "com.miui.analytics", "com.miui.msa.global", "com.miui.daemon", "com.xiaomi.mipicks", "com.xiaomi.glgm",
            "com.miui.android.fashiongallery", "com.mi.globalbrowser", "com.miui.videoplayer", "com.miui.player",
            "com.facebook.appmanager", "com.facebook.services", "com.facebook.system", "com.miui.weather2",
            "com.google.android.apps.photos", "com.google.android.apps.maps", "com.google.android.youtube", "com.miui.home",
        ]
        return d
    }()
}
