import Cocoa
import FlutterMacOS
import PDFKit

/// The window of the app, and printing with the Mac's own print window.
class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let c = FlutterViewController()
    contentViewController = c
    title = "KJT Family Agenda"
    minSize = NSSize(width: 380, height: 560)
    let room = (screen ?? NSScreen.main)?.visibleFrame.size ?? NSSize(width: 1280, height: 860)
    setContentSize(NSSize(width: min(1060, room.width * 0.9), height: min(820, room.height * 0.9)))
    center()
    setFrameAutosaveName("FamilyAgenda")
    RegisterGeneratedPlugins(registry: c)
    FlutterMethodChannel(name: "today.knowingjesus/agenda", binaryMessenger: c.engine.binaryMessenger).setMethodCallHandler { [weak self] call, result in
      let a = call.arguments as? [String: Any] ?? [:]
      guard call.method == "print" else { return result(FlutterMethodNotImplemented) }
      guard let w = self, let d = PDFDocument(url: URL(fileURLWithPath: a["path"] as? String ?? "")) else { return result(false) }
      let i = NSPrintInfo.shared.copy() as! NSPrintInfo
      i.topMargin = 0
      i.bottomMargin = 0
      i.leftMargin = 0
      i.rightMargin = 0
      guard let o = d.printOperation(for: i, scalingMode: .pageScaleToFit, autoRotate: false) else { return result(false) }
      o.jobTitle = a["name"] as? String
      // On the window, so the app goes on.
      o.runModal(for: w, delegate: nil, didRun: nil, contextInfo: nil)
      result(true)
    }
    super.awakeFromNib()
  }
}
