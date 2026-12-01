import AppKit
import OrbitaCore
import OrbitaUI
import SwiftUI

// Developer tool. Not shipped inside the app.
//
//   swift run orbita-dev icon <file.png>       render the 1024px app icon
//   swift run orbita-dev snapshots <directory> render every panel state
//   swift run orbita-dev fetch                 read live usage and print it

@MainActor
enum Tool {
    static func run(_ arguments: [String]) async -> Int32 {
        switch (arguments.first, arguments.dropFirst().first) {
        case ("icon", let path?):
            return renderIcon(to: URL(fileURLWithPath: path))
        case ("snapshots", let path?):
            return renderSnapshots(to: URL(fileURLWithPath: path, isDirectory: true))
        case ("fetch", nil):
            return await fetch()
        default:
            print("usage: orbita-dev icon <file.png> | snapshots <directory> | fetch")
            return 64
        }
    }

    // MARK: Icon

    static func renderIcon(to url: URL) -> Int32 {
        let renderer = ImageRenderer(content: AppIconView())
        renderer.scale = 1
        guard let image = renderer.cgImage else { return fail("could not render the icon") }
        return write(NSBitmapImageRep(cgImage: image), to: url)
    }

    // MARK: Snapshots

    static func renderSnapshots(to directory: URL) -> Int32 {
        _ = NSApplication.shared
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            return fail("could not create \(directory.path)")
        }

        let now = Date()
        for scenario in PreviewScenario.allCases {
            for scheme in [ColorScheme.dark, .light] {
                let view = PopoverView(
                    store: .preview(scenario, now: now),
                    loginItem: .unavailable(),
                    now: now
                )
                let name = "\(scenario.rawValue)-\(scheme == .dark ? "dark" : "light").png"
                let status = snapshot(view, scheme: scheme, to: directory.appendingPathComponent(name))
                guard status == 0 else { return status }
            }
        }

        for (name, progress) in [("menubar-empty", nil), ("menubar-9", 0.09), ("menubar-46", 0.46), ("menubar-93", 0.93)] as [(String, Double?)] {
            let icon = MenuBarIcon.image(progress: progress)
            let view = Image(nsImage: icon)
                .renderingMode(.template)
                .foregroundStyle(.white)
                .scaleEffect(4)
                .frame(width: 96, height: 96)
                .background(Color.black)
            let status = snapshot(view, scheme: .dark, to: directory.appendingPathComponent("\(name).png"))
            guard status == 0 else { return status }
        }
        return 0
    }

    /// Renders through a real (off-screen) window so AppKit-backed controls
    /// such as menus and spinners are drawn too.
    static func snapshot(_ view: some View, scheme: ColorScheme, to url: URL) -> Int32 {
        let appearance = NSAppearance(named: scheme == .dark ? .darkAqua : .aqua)
        let host = NSHostingView(rootView: view.environment(\.colorScheme, scheme))
        host.appearance = appearance
        host.frame = CGRect(origin: .zero, size: host.fittingSize)

        let window = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.appearance = appearance
        window.contentView = host
        host.layoutSubtreeIfNeeded()
        // Let SwiftUI finish its first pass (tasks, timeline, canvas).
        RunLoop.main.run(until: Date().addingTimeInterval(0.4))
        host.frame = CGRect(origin: .zero, size: host.fittingSize)
        host.layoutSubtreeIfNeeded()

        let scale = 2
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(host.bounds.width) * scale,
            pixelsHigh: Int(host.bounds.height) * scale,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return fail("could not allocate a bitmap") }
        rep.size = host.bounds.size
        host.cacheDisplay(in: host.bounds, to: rep)
        return write(rep, to: url)
    }

    // MARK: Live fetch

    static func fetch() async -> Int32 {
        let client = AnthropicUsageClient(
            credentials: ClaudeCodeCredentialProvider(),
            configuration: .init(userAgent: AppInfo.userAgent)
        )
        do {
            let snapshot = try await client.fetchUsage()
            print("plan: \(snapshot.plan ?? "-")")
            for limit in snapshot.limits {
                let reset = limit.resetsAt?.formatted(date: .abbreviated, time: .shortened) ?? "no active window"
                print("\(limit.id): \(Int(limit.usedPercent))% used, resets \(reset)")
            }
            return 0
        } catch {
            return fail("fetch failed: \(error)")
        }
    }

    // MARK: Helpers

    static func write(_ rep: NSBitmapImageRep, to url: URL) -> Int32 {
        guard let data = rep.representation(using: .png, properties: [:]) else {
            return fail("could not encode \(url.lastPathComponent)")
        }
        do {
            try data.write(to: url)
            print("wrote \(url.path)")
            return 0
        } catch {
            return fail("could not write \(url.path)")
        }
    }

    static func fail(_ message: String) -> Int32 {
        FileHandle.standardError.write(Data("error: \(message)\n".utf8))
        return 1
    }
}

exit(await Tool.run(Array(CommandLine.arguments.dropFirst())))
