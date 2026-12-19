/// Faixa de uso que vira cor: verde, amarelo ou vermelho.
public enum LoadLevel: Sendable, Equatable {
    case normal
    case high
    case critical

    public enum Resource: Sendable {
        case cpu, memory, gpu, disk

        /// A partir de quanto é amarelo e vermelho. Memória e disco vivem cheios no macOS.
        var limits: (high: Double, critical: Double) {
            switch self {
            case .cpu, .gpu: (0.60, 0.85)
            case .memory: (0.75, 0.90)
            case .disk: (0.80, 0.92)
            }
        }
    }

    public init(_ fraction: Double, of resource: Resource) {
        let limits = resource.limits
        self = fraction >= limits.critical ? .critical : fraction >= limits.high ? .high : .normal
    }
}
