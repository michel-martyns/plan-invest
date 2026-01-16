import XCTest
@testable import PlanInvest

final class DoubleExtensionsTests: XCTestCase {

    func testCurrencyFormatted() {
        let value = 1234.56
        let formatted = value.currencyFormatted

        XCTAssertTrue(formatted.contains("1.234") || formatted.contains("1,234"))
        XCTAssertTrue(formatted.contains("R$") || formatted.contains("BRL"))
    }

    func testPercentFormatted() {
        XCTAssertEqual((12.345).percentFormatted, "12.35%")
        XCTAssertEqual((0.5).percentFormatted, "0.50%")
        XCTAssertEqual((-5.0).percentFormatted, "-5.00%")
    }

    func testSignedPercentFormatted() {
        XCTAssertEqual((12.345).signedPercentFormatted, "+12.35%")
        XCTAssertEqual((-5.0).signedPercentFormatted, "-5.00%")
        XCTAssertEqual((0.0).signedPercentFormatted, "+0.00%")
    }

    func testCompactFormatted() {
        XCTAssertEqual((1500000000.0).compactFormatted, "1.5B")
        XCTAssertEqual((2500000.0).compactFormatted, "2.5M")
        XCTAssertEqual((3500.0).compactFormatted, "3.5K")
        XCTAssertEqual((123.45).compactFormatted, "123.45")
    }

    func testRoundedToPlaces() {
        XCTAssertEqual((3.14159).rounded(toPlaces: 2), 3.14, accuracy: 0.001)
        XCTAssertEqual((3.14159).rounded(toPlaces: 4), 3.1416, accuracy: 0.00001)
        XCTAssertEqual((100.0).rounded(toPlaces: 0), 100, accuracy: 0.1)
    }
}

final class StringExtensionsTests: XCTestCase {

    func testTrimmed() {
        XCTAssertEqual("  test  ".trimmed, "test")
        XCTAssertEqual("\n\ttest\n\t".trimmed, "test")
        XCTAssertEqual("test".trimmed, "test")
    }

    func testIsValidTicker() {
        XCTAssertTrue("ITUB4".isValidTicker)
        XCTAssertTrue("PETR3".isValidTicker)
        XCTAssertTrue("HGLG11".isValidTicker)
        XCTAssertFalse("ITU4".isValidTicker) // Too short
        XCTAssertFalse("ITUB".isValidTicker) // No number
        XCTAssertFalse("itub4".isValidTicker) // Lowercase
        XCTAssertFalse("ITUB4.SA".isValidTicker) // With suffix
    }

    func testBrazilianTicker() {
        XCTAssertEqual("ITUB4".brazilianTicker, "ITUB4.SA")
        XCTAssertEqual("ITUB4.SA".brazilianTicker, "ITUB4.SA")
        XCTAssertEqual("itub4".brazilianTicker, "ITUB4.SA")
    }

    func testWithoutSuffix() {
        XCTAssertEqual("ITUB4.SA".withoutSuffix, "ITUB4")
        XCTAssertEqual("ITUB4".withoutSuffix, "ITUB4")
    }
}

final class DateExtensionsTests: XCTestCase {

    func testIsToday() {
        XCTAssertTrue(Date().isToday)
        XCTAssertFalse(Date().adding(days: -1).isToday)
        XCTAssertFalse(Date().adding(days: 1).isToday)
    }

    func testIsYesterday() {
        XCTAssertFalse(Date().isYesterday)
        XCTAssertTrue(Date().adding(days: -1).isYesterday)
    }

    func testStartOfDay() {
        let date = Date()
        let startOfDay = date.startOfDay

        let calendar = Calendar.current
        XCTAssertEqual(calendar.component(.hour, from: startOfDay), 0)
        XCTAssertEqual(calendar.component(.minute, from: startOfDay), 0)
        XCTAssertEqual(calendar.component(.second, from: startOfDay), 0)
    }

    func testAddingDays() {
        let today = Date()
        let tomorrow = today.adding(days: 1)
        let yesterday = today.adding(days: -1)

        let calendar = Calendar.current
        let dayDiff = calendar.dateComponents([.day], from: today, to: tomorrow).day
        XCTAssertEqual(dayDiff, 1)

        let dayDiffYesterday = calendar.dateComponents([.day], from: today, to: yesterday).day
        XCTAssertEqual(dayDiffYesterday, -1)
    }
}

final class CollectionExtensionsTests: XCTestCase {

    func testIsNotEmpty() {
        XCTAssertTrue([1, 2, 3].isNotEmpty)
        XCTAssertFalse([Int]().isNotEmpty)
    }

    func testChunked() {
        let array = [1, 2, 3, 4, 5, 6, 7]
        let chunks = array.chunked(into: 3)

        XCTAssertEqual(chunks.count, 3)
        XCTAssertEqual(chunks[0], [1, 2, 3])
        XCTAssertEqual(chunks[1], [4, 5, 6])
        XCTAssertEqual(chunks[2], [7])
    }

    func testSafeSubscript() {
        let array = [1, 2, 3]

        XCTAssertEqual(array[safe: 0], 1)
        XCTAssertEqual(array[safe: 2], 3)
        XCTAssertNil(array[safe: 5])
        XCTAssertNil(array[safe: -1])
    }
}

final class OptionalExtensionsTests: XCTestCase {

    func testStringOrEmpty() {
        let nilString: String? = nil
        let someString: String? = "test"

        XCTAssertEqual(nilString.orEmpty, "")
        XCTAssertEqual(someString.orEmpty, "test")
    }

    func testIsNilOrEmpty() {
        let nilString: String? = nil
        let emptyString: String? = ""
        let someString: String? = "test"

        XCTAssertTrue(nilString.isNilOrEmpty)
        XCTAssertTrue(emptyString.isNilOrEmpty)
        XCTAssertFalse(someString.isNilOrEmpty)
    }

    func testDoubleOrZero() {
        let nilDouble: Double? = nil
        let someDouble: Double? = 42.5

        XCTAssertEqual(nilDouble.orZero, 0)
        XCTAssertEqual(someDouble.orZero, 42.5)
    }

    func testFormattedOrNA() {
        let nilDouble: Double? = nil
        let someDouble: Double? = 42.567

        XCTAssertEqual(nilDouble.formattedOrNA, "N/A")
        XCTAssertEqual(someDouble.formattedOrNA, "42.57")
    }
}
