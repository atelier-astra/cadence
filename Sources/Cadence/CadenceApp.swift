import AppKit
import CadenceCore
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
                .frame(minWidth: 960, minHeight: 640)
                .onAppear {
                    _ = ScreenshotExporter.runIfRequested(vm: vm)
                }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1000, height: 700)
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button("Preferences…") {
                    withAnimation(.easeOut(duration: 0.16)) {
                        vm.isShowingSettings.toggle()
                    }
                }
                .keyboardShortcut(",", modifiers: .command)
            }

            CommandGroup(replacing: .undoRedo) {
                Button("Undo Clear History") {
                    vm.undoClearHistory()
                }
                .keyboardShortcut("z", modifiers: .command)
                .disabled(!vm.canUndoClearHistory)
            }

            CommandMenu("Studio") {
                Button("Command Palette…") {
                    withAnimation(.easeOut(duration: 0.14)) {
                        vm.isShowingCommandPalette.toggle()
                    }
                }
                .keyboardShortcut("k", modifiers: .command)

                Button(vm.isSidebarCollapsed ? "Expand Sidebar" : "Collapse Sidebar") {
                    vm.toggleSidebar()
                }
                .keyboardShortcut("\\", modifiers: .command)

                Button("Toggle Paper / Blackboard") {
                    let dark = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                    let currentlyDark = switch vm.surfaceMode {
                    case .blackboard: true
                    case .paper: false
                    case .system: dark
                    }
                    vm.toggleSurfaceMode(currentlyDark: currentlyDark)
                }
                .keyboardShortcut("t", modifiers: [.option, .command])

                Button("Toggle Frosted Surface") {
                    vm.toggleTranslucentGlass()
                }
                .keyboardShortcut("g", modifiers: .command)

                Divider()

                Button("Restart Test") {
                    vm.isShowingSettings = false
                    vm.selectedTab = .type
                    vm.restartTest()
                }
                .keyboardShortcut("r", modifiers: .command)

                Button("Repeat Same Words") {
                    vm.isShowingSettings = false
                    vm.selectedTab = .type
                    vm.repeatSameTest()
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])

                Button(vm.isSoundEnabled ? "Mute Switch Audio" : "Unmute Switch Audio") {
                    vm.isSoundEnabled.toggle()
                }
                .keyboardShortcut("m", modifiers: .command)

                Divider()

                Button("Type") {
                    vm.isShowingSettings = false
                    vm.selectedTab = .type
                }
                .keyboardShortcut("1", modifiers: .command)

                Button("History") {
                    vm.isShowingSettings = false
                    vm.selectedTab = .history
                }
                .keyboardShortcut("2", modifiers: .command)

                Button("Preferences") {
                    vm.isShowingSettings = true
                }
                .keyboardShortcut("3", modifiers: .command)

                Divider()

                Button("Replay Welcome Setup…") {
                    vm.replayOnboarding()
                }
            }
        }
    }
}
