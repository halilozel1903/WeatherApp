import XCTest

final class WeatherTests: AppTestCase {
    /// Uses the live weather service.
    func testShowsTheWeatherOfACity() throws {
        let field = app.searchFields["City"]
        waitFor(field, timeout: 30)
        field.tap()
        field.typeText("Ankara\n")
        waitFor(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Ankara, '")).firstMatch, timeout: 30)
        waitFor(app.staticTexts["Next days"])
        sleep(1)
        try screenshot("weather")
    }

    func testReportsAnUnknownCity() {
        let field = app.searchFields["City"]
        waitFor(field, timeout: 30)
        field.tap()
        field.typeText("Qqqqxyzzy\n")
        waitFor(app.staticTexts["No place is called \"Qqqqxyzzy\"."], timeout: 30)
    }
}
