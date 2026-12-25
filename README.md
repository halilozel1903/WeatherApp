# Weather App

[![CI](https://github.com/halilozel1903/WeatherApp/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/WeatherApp/actions/workflows/ci.yml)

The weather now and in the next days for any city. Written in SwiftUI with async/await.

| Weather in a city |
| :---: |
| <img src="docs/screenshots/weather.png" width="220" alt="Weather in a city"> |

The screenshot shows live data.

## How it works

- [`WeatherService.swift`](WeatherApp/WeatherService.swift) finds the city and reads its weather from [Open-Meteo](https://open-meteo.com). The service is free for non-commercial use and needs no key.
- [`Forecast.swift`](WeatherApp/Forecast.swift) has the models and turns WMO weather codes into a text and an SF Symbol.
- [`WeatherView.swift`](WeatherApp/WeatherView.swift) is the screen. Pull down to refresh. The app remembers the last city.

[SimpleWeatherApp](https://github.com/halilozel1903/SimpleWeatherApp) does something similar with UIKit.

## Build

Open `WeatherApp.xcodeproj` in Xcode 27 and run the app on iOS 17 or later. There are no dependencies.

## Support

If this project helps you, you can [buy me a coffee](https://www.buymeacoffee.com/halilozel1903).

## License

[MIT](LICENSE). Weather data by [Open-Meteo.com](https://open-meteo.com), licensed under CC BY 4.0.
