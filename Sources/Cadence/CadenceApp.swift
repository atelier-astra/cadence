import AppKit
import SwiftUI

final class CadenceAppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        if CommandLine.arguments.contains("--export-screenshots") {
            NSApp.setActivationPolicy(.accessory)
            return
        }
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            for window in sender.windows where window.canBecomeMain {
                window.makeKeyAndOrderFront(nil)
            }
        }
        sender.activate(ignoringOtherApps: true)
        return true
    }
}

@main
struct CadenceApp: App {
    @NSApplicationDelegateAdaptor(CadenceAppDelegate.self) private var appDelegate
    @State private var vm = TypingViewModel()

    var body: some Scene {
        WindowGroup("Cadence", id: "main") {
            MainView(vm: vm)
                .frame(minWidth: 860, minHeight: 600)
                .onAppear {
                    _ = ScreenshotExporter.runIfRequested(vm: vm)
                }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 960, height: 660)
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button("Studio Preferences…") {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        vm.selectedTab = vm.selectedTab == .settings ? .type : .settings
                    }
                }
                .keyboardShortcut(",", modifiers: .command)
            }

            CommandMenu("Cadence") {
                Button("Restart Test") {
                    vm.selectedTab = .type
                    vm.restartTest()
                }
                .keyboardShortcut("r", modifiers: .command)

                Button("Repeat Same Words") {
                    vm.selectedTab = .type
                    vm.repeatSameTest()
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])

                Divider()

                Button(vm.isSoundEnabled ? "Mute Switch Audio" : "Unmute Switch Audio") {
                    vm.isSoundEnabled.toggle()
                }
                .keyboardShortcut("m", modifiers: .command)

                Button("Toggle Translucent Glass") {
                    vm.toggleTranslucentGlass()
                }
                .keyboardShortcut("g", modifiers: .command)

                Divider()

                ForEach(Array(CadenceTab.allCases.enumerated()), id: \.element.id) { idx, tab in
                    Button("Show \(tab.title)") {
                        vm.selectedTab = tab
                    }
                    .keyboardShortcut(KeyEquivalent(Character("\(idx + 1)")), modifiers: .command)
                }
            }
        }
    }
}
