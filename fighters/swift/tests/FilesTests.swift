import Testing
@testable import arena

@Test func filesAnswers() throws {
    #expect(try files(1, 20) == 0x8540c784)
    #expect(try files(9, 20) == 0x49280aa7)
    #expect(try files(2026, 20) == 0xf8275eee)
}
