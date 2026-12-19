import Darwin
import Foundation

public enum KillRefusal: Error, Equatable, Sendable {
    case system
    case ownProcess
    case otherUser
    /// O PID sumiu ou já pertence a outro processo.
    case gone
}

public enum KillGuard {
    static let protectedNames: Set<String> = ["kernel_task", "launchd", "WindowServer", "loginwindow"]

    public static func refusal(for target: ProcessIdentity, ownPID: pid_t, currentUID: uid_t) -> KillRefusal? {
        if target.pid == ownPID { return .ownProcess }
        if target.pid <= 1 || protectedNames.contains((target.path as NSString).lastPathComponent) { return .system }
        if target.uid != currentUID { return .otherUser }
        return nil
    }

    /// Confere as regras e a identidade atual antes de mandar o sinal.
    public static func signal(_ target: ProcessIdentity, force: Bool) throws(KillRefusal) {
        if let refusal = refusal(for: target, ownPID: getpid(), currentUID: getuid()) { throw refusal }
        guard ProcessProbe.sample(pid: target.pid)?.identity == target else { throw KillRefusal.gone }
        guard kill(target.pid, force ? SIGKILL : SIGTERM) == 0 else { throw KillRefusal.gone }
    }
}
