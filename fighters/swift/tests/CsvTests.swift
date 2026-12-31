import Testing
@testable import arena

@Test func csvAnswers() throws {
    #expect(try csv(1, 20) == 0x1ab336bb)
    #expect(try csv(9, 20) == 0x0bbafe57)
    #expect(try csv(2026, 20) == 0x17b9509d)
}
