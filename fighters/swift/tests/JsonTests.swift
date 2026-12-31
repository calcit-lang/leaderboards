import Testing
@testable import arena

@Test func jsonAnswers() throws {
    #expect(try json(1, 20) == 0xf791ede3)
    #expect(try json(9, 20) == 0x3b2fa895)
    #expect(try json(2026, 20) == 0x23ed4cba)
}
