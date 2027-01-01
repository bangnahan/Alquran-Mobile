import SwiftUI
import WebKit
import UserNotifications
import CoreLocation

@main
struct QuranShalatApp: App {
    var body: some Scene {
        WindowGroup {
            Layar().ignoresSafeArea()
        }
    }
}

/// Menampilkan halaman aplikasi (folder www) dan menyambungkannya ke fitur iPhone.
struct Layar: UIViewRepresentable {
    func makeCoordinator() -> Jembatan { Jembatan() }

    func makeUIView(context: Context) -> WKWebView {
        let konfigurasi = WKWebViewConfiguration()
        konfigurasi.setURLSchemeHandler(BerkasLokal(), forURLScheme: "quran")
        konfigurasi.userContentController.add(context.coordinator, name: "hp")

        let web = WKWebView(frame: .zero, configuration: konfigurasi)
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.isOpaque = false
        web.backgroundColor = UIColor(named: "Latar")
        web.scrollView.backgroundColor = UIColor(named: "Latar")
        #if DEBUG
        if #available(iOS 16.4, *) { web.isInspectable = true }
        #endif
        context.coordinator.web = web
        web.navigationDelegate = context.coordinator
        if let alamat = URL(string: "quran://app/index.html") {
            web.load(URLRequest(url: alamat))
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

/// Menyajikan berkas di folder www lewat alamat quran://app/...
final class BerkasLokal: NSObject, WKURLSchemeHandler {
    private let jenis = [
        "html": "text/html; charset=utf-8",
        "js": "text/javascript; charset=utf-8",
        "json": "application/json; charset=utf-8",
        "woff2": "font/woff2",
        "ttf": "font/ttf"
    ]

    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url, let akar = Bundle.main.resourceURL else {
            urlSchemeTask.didFailWithError(URLError(.badURL))
            return
        }
        let berkas = akar.appendingPathComponent("www").appendingPathComponent(url.lastPathComponent)
        guard let isi = try? Data(contentsOf: berkas) else {
            urlSchemeTask.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        let kepala = [
            "Content-Type": jenis[berkas.pathExtension] ?? "application/octet-stream",
            "Content-Length": String(isi.count)
        ]
        guard let jawaban = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: kepala) else {
            urlSchemeTask.didFailWithError(URLError(.badServerResponse))
            return
        }
        urlSchemeTask.didReceive(jawaban)
        urlSchemeTask.didReceive(isi)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {}
}

/// Menerima perintah dari halaman: izin, jadwal, tes, lokasi.
final class Jembatan: NSObject, WKScriptMessageHandler, WKNavigationDelegate, UNUserNotificationCenterDelegate, CLLocationManagerDelegate {
    weak var web: WKWebView?
    private let pusat = UNUserNotificationCenter.current()
    private let gps = CLLocationManager()
    private var menungguLokasi: [Int] = []

    override init() {
        super.init()
        pusat.delegate = self
        gps.delegate = self
        gps.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let pesan = message.body as? [String: Any],
              let nomor = pesan["nomor"] as? Int,
              let aksi = pesan["aksi"] as? String else { return }
        switch aksi {
        case "izin":
            pusat.requestAuthorization(options: [.alert, .sound]) { boleh, _ in
                self.jawab(nomor, ["ok": boleh])
            }
        case "jadwal":
            pasang(pesan["daftar"] as? [[String: Any]] ?? [], nomor: nomor)
        case "tes":
            let pemicu = UNTimeIntervalNotificationTrigger(timeInterval: 10, repeats: false)
            pusat.add(UNNotificationRequest(identifier: "tes", content: isi(pesan), trigger: pemicu)) { galat in
                self.jawab(nomor, ["ok": galat == nil])
            }
        case "lokasi":
            menungguLokasi.append(nomor)
            mintaLokasi()
        default:
            jawab(nomor, ["ok": false])
        }
    }

    /// Tautan event dan donasi dibuka di Safari, bukan di dalam aplikasi.
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard let url = navigationAction.request.url, url.scheme == "https" else { return .allow }
        _ = await UIApplication.shared.open(url)
        return .cancel
    }

    // MARK: Notifikasi

    private func isi(_ data: [String: Any]) -> UNMutableNotificationContent {
        let konten = UNMutableNotificationContent()
        konten.title = data["judul"] as? String ?? ""
        konten.body = data["isi"] as? String ?? ""
        // Untuk suara adzan sendiri: tambahkan adzan.caf (di bawah 30 detik) ke proyek Xcode.
        if Bundle.main.url(forResource: "adzan", withExtension: "caf") != nil {
            konten.sound = UNNotificationSound(named: UNNotificationSoundName("adzan.caf"))
        } else {
            konten.sound = .default
        }
        return konten
    }

    /// iOS hanya menyimpan 64 notifikasi terjadwal, jadi halaman mengirim 12 hari ke depan.
    private func pasang(_ daftar: [[String: Any]], nomor: Int) {
        pusat.removeAllPendingNotificationRequests()
        var kalender = Calendar(identifier: .gregorian)
        kalender.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        for data in daftar.prefix(60) {
            guard let kunci = data["kunci"] as? String, let milidetik = data["t"] as? Double else { continue }
            let saat = Date(timeIntervalSince1970: milidetik / 1000)
            if saat <= Date() { continue }
            var komponen = kalender.dateComponents([.year, .month, .day, .hour, .minute, .second], from: saat)
            komponen.calendar = kalender
            komponen.timeZone = kalender.timeZone
            let pemicu = UNCalendarNotificationTrigger(dateMatching: komponen, repeats: false)
            pusat.add(UNNotificationRequest(identifier: kunci, content: isi(data), trigger: pemicu))
        }
        pusat.getPendingNotificationRequests { terpasang in
            let jumlah = terpasang.count
            self.jawab(nomor, ["ok": true, "jumlah": jumlah])
        }
    }

    /// Tetap tampil walau aplikasi sedang dibuka.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }

    // MARK: Lokasi

    private func mintaLokasi() {
        switch gps.authorizationStatus {
        case .notDetermined: gps.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: gps.requestLocation()
        default: selesaiLokasi(["ok": false])
        }
    }

    private func selesaiLokasi(_ hasil: [String: Any]) {
        let antre = menungguLokasi
        menungguLokasi = []
        for nomor in antre { jawab(nomor, hasil) }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if !menungguLokasi.isEmpty && manager.authorizationStatus != .notDetermined { mintaLokasi() }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let titik = locations.last?.coordinate else { return }
        selesaiLokasi(["ok": true, "la": titik.latitude, "lo": titik.longitude])
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        selesaiLokasi(["ok": false])
    }

    // MARK: Jawaban ke halaman

    nonisolated private func jawab(_ nomor: Int, _ hasil: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: hasil),
              let teks = String(data: data, encoding: .utf8) else { return }
        DispatchQueue.main.async {
            self.web?.evaluateJavaScript("window.hpJawab(\(nomor), \(teks))", completionHandler: nil)
        }
    }
}
