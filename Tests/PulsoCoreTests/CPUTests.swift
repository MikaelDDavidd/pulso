import Darwin
import Testing
@testable import PulsoCore

private let second: UInt64 = 1_000_000_000

private func process(_ pid: pid_t, parent: pid_t = 1, started: UInt64 = 1, spent: (own: UInt64, children: UInt64)) -> ProcessSample {
    ProcessSample(
        identity: ProcessIdentity(pid: pid, startTime: started, path: "/a", uid: 501),
        name: "p", lineage: (parent, pid), usage: (0, spent.own * second), childTime: spent.children * second
    )
}

@Test func cpuIsTheDifferenceBetweenReadings() {
    let baseline = CPUBaseline([process(1, spent: (1, 0))])
    #expect(baseline.cpu(of: [process(1, spent: (2, 0))], elapsed: 2) == [1: 0.5])
}

@Test func processNeverSeenIsCountedOnTheParent() {
    let baseline = CPUBaseline([process(1, spent: (1, 0))])
    #expect(baseline.cpu(of: [process(1, spent: (1, 3))], elapsed: 2) == [1: 1.5])
}

@Test func childAlreadyShownIsNotCountedAgain() {
    let baseline = CPUBaseline([process(1, spent: (1, 0)), process(2, parent: 1, spent: (4, 0))])
    #expect(baseline.cpu(of: [process(1, spent: (1, 5))], elapsed: 1) == [1: 1])
}

@Test func goneGrandchildIsDiscountedFromTheLivingAncestor() {
    let before = [process(1, spent: (0, 0)), process(2, parent: 1, spent: (2, 0)), process(3, parent: 2, spent: (3, 0))]
    #expect(CPUBaseline(before).cpu(of: [process(1, spent: (0, 6))], elapsed: 1) == [1: 1])
}

@Test func reusedPIDStartsFromZero() {
    let baseline = CPUBaseline([process(7, spent: (50, 0))])
    #expect(baseline.cpu(of: [process(7, started: 2, spent: (1, 0))], elapsed: 1) == [7: 1])
}

@Test func psLinesAreParsed() {
    let readings = OtherProcesses.parse("  341  15:53.18 /usr/libexec/logd\n    9   0:01.50 /A/Screen Time\nlixo\n")
    #expect(readings == [
        OtherReading(pid: 341, seconds: 953.18, path: "/usr/libexec/logd"),
        OtherReading(pid: 9, seconds: 1.5, path: "/A/Screen Time")
    ])
}

@Test func systemListSkipsTheAppsAndSortsByUse() {
    let readings = OtherProcesses.parse("1 0:02.00 /sbin/launchd\n2 0:09.00 /s/WindowServer\n3 0:05.00 /a/meu\n")
    let usage = OtherProcesses.usage(of: readings, since: [1: 1, 2: 5, 3: 0], scale: ([3], 10))
    #expect(usage.map(\.name) == ["WindowServer", "launchd"])
    #expect(usage.map(\.cpu) == [0.4, 0.1])
}

@Test func realSystemReadingSeesRootProcesses() {
    #expect(OtherProcesses.read().contains { $0.pid == 1 && $0.seconds > 0 })
}
