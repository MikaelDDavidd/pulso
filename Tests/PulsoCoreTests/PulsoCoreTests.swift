import Darwin
import Testing
@testable import PulsoCore

private func sample(_ pid: pid_t, _ path: String, usage: (owner: pid_t, memory: UInt64)) -> ProcessSample {
    ProcessSample(
        identity: ProcessIdentity(pid: pid, startTime: 1, path: path, uid: 501),
        name: "p\(pid)", lineage: (1, usage.owner), usage: (usage.memory, 0)
    )
}

@Test func helpersJoinTheOwnerApp() {
    let groups = AppGrouper.group([
        sample(10, "/Applications/Nav.app/Contents/MacOS/Nav", usage: (10, 100)),
        sample(11, "/Applications/Nav.app/Contents/Frameworks/H.app/Contents/MacOS/H", usage: (10, 50)),
        sample(12, "/usr/libexec/web", usage: (10, 25)),
        sample(20, "/opt/bin/node", usage: (20, 500))
    ], cpu: [11: 0.5], by: .memory)
    #expect(groups.map(\.name) == ["node", "Nav"])
    #expect(groups[1].memory == 175)
    #expect(groups[1].processes.count == 3)
    #expect(groups[1].cpu == 0.5)
}

@Test func downloadedToolJoinsTheInstalledApp() {
    func child(_ pid: pid_t, _ path: String, lineage: (parent: pid_t, responsible: pid_t)) -> ProcessSample {
        ProcessSample(
            identity: ProcessIdentity(pid: pid, startTime: 1, path: path, uid: 501),
            name: "p", lineage: lineage, usage: (1, 0)
        )
    }
    let groups = AppGrouper.group([
        child(2, "/Applications/Claude.app/Contents/MacOS/Claude", lineage: (1, 2)),
        child(3, "/Applications/Claude.app/Contents/Helpers/disclaimer", lineage: (2, 2)),
        child(4, "/Users/x/Library/Application Support/Claude/a/claude.app/Contents/MacOS/claude", lineage: (3, 4)),
        child(5, "/opt/homebrew/bin/node", lineage: (4, 4))
    ], cpu: [:], by: .memory)
    #expect(groups.map(\.name) == ["Claude"])
}

@Test func simulatorProcessesBecomeOneGroup() {
    let groups = AppGrouper.group([
        sample(30, "/Library/Developer/PrivateFrameworks/CoreSimulator.framework/X/SimulatorTrampoline", usage: (30, 1)),
        sample(31, "/Library/Developer/CoreSimulator/Volumes/iOS/RuntimeRoot/usr/libexec/d", usage: (30, 1)),
        sample(32, "/Users/x/Library/Developer/CoreSimulator/Devices/A/data/Runner.app/Runner", usage: (32, 1))
    ], cpu: [:], by: .memory)
    #expect(groups.map(\.name) == ["Simulador de iOS"])
    #expect(groups[0].isSimulator)
}

@Test func toolsGetTheirOwnLineEvenWhenAnAppOpenedThem() {
    let groups = AppGrouper.group([
        sample(40, "/Applications/Claude.app/Contents/MacOS/Claude", usage: (40, 4)),
        sample(41, "/Users/x/fvm/versions/3.44.4/bin/cache/dart-sdk/bin/dartvm", usage: (40, 3)),
        sample(42, "/Applications/OrbStack.app/Contents/Frameworks/H.app/Contents/MacOS/H", usage: (42, 2)),
        sample(43, "/Users/x/Library/Android/sdk/emulator/qemu/darwin-aarch64/qemu-system-aarch64", usage: (40, 1))
    ], cpu: [:], by: .memory)
    #expect(groups.map(\.name) == ["Claude", "Flutter e Dart", "Docker (OrbStack)", "Android (emulador e Gradle)"])
    #expect(groups.map(\.isSimulator) == [false, false, false, false])
}

@Test func outermostBundleWins() {
    #expect(AppGrouper.bundlePath(of: "/A/X.app/Contents/Y.app/Contents/MacOS/y") == "/A/X.app")
    #expect(AppGrouper.bundlePath(of: "/usr/bin/ssh") == nil)
}

@Test(arguments: [
    (ProcessIdentity(pid: 1, startTime: 0, path: "/sbin/launchd", uid: 0), KillRefusal.system),
    (ProcessIdentity(pid: 90, startTime: 0, path: "/S/WindowServer", uid: 501), .system),
    (ProcessIdentity(pid: 91, startTime: 0, path: "/a", uid: 0), .otherUser),
    (ProcessIdentity(pid: 7, startTime: 0, path: "/a", uid: 501), .ownProcess)
])
func protectedProcessesAreRefused(target: ProcessIdentity, expected: KillRefusal) {
    #expect(KillGuard.refusal(for: target, ownPID: 7, currentUID: 501) == expected)
}

@Test func reusedPIDIsNotSignalled() {
    let stale = ProcessIdentity(pid: 99_999, startTime: 1, path: "/nada", uid: getuid())
    #expect(throws: KillRefusal.gone) { try KillGuard.signal(stale, force: true) }
}

@Test func cpuTicksSurviveCounterWrap() {
    let before = CPUTicks(user: .max - 4, system: 0, idle: 0, nice: 0)
    let after = CPUTicks(user: 5, system: 0, idle: 10, nice: 0)
    #expect(after.usage(since: before) == 0.5)
}

@Test func realReadingsMakeSense() throws {
    let memory = try #require(SystemProbe.memory())
    #expect(memory.used > 0 && memory.used < memory.total)
    #expect(ProcessProbe.sample().contains { $0.identity.pid == getpid() && $0.memory > 0 })
}
