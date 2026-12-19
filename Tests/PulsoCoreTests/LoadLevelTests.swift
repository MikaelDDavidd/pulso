import Testing
@testable import PulsoCore

@Test(arguments: [
    (0.59, LoadLevel.Resource.cpu, LoadLevel.normal),
    (0.60, .cpu, .high),
    (0.85, .gpu, .critical),
    (0.74, .memory, .normal),
    (0.90, .memory, .critical),
    (0.85, .disk, .high)
])
func usageBecomesALevel(fraction: Double, resource: LoadLevel.Resource, expected: LoadLevel) {
    #expect(LoadLevel(fraction, of: resource) == expected)
}
