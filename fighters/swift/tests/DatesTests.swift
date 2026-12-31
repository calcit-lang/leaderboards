import Testing
@testable import arena

@Test func datesAnswers() throws {
    #expect(try dates(1, 20) == 0xcf77366d)
    #expect(try dates(9, 20) == 0x10e41e19)
    #expect(try dates(2026, 20) == 0x02a64521)
}
