# Trivia

![Trivia artwork with purple answer tiles and a lime checkmark](docs/readme-header.jpg)

<img src="Trivia/Assets.xcassets/AppIcon.appiconset/TriviaIcon.png" alt="Trivia app icon with a checked lime answer on a purple background" width="96" height="96">

A SwiftUI trivia game I built in 2022 as one of my first iOS projects. About four years later, I refactored the code and refreshed the interface, expanding the original cartoon trivia game to support more topics and round settings.

Players choose the number of questions, category, question type, and difficulty. Each round loads questions from Open Trivia DB, shuffles the answers, and shows the final score.

## Screenshots

Round setup at the default and largest accessibility text sizes, followed by answer feedback in a sample round.

<img src="Screenshots/setup-dark.png" alt="Trivia setup with the editable round length and presets in a row" width="240"> <img src="Screenshots/setup-accessibility.png" alt="Trivia setup at the largest accessibility text size, with round length presets stacked vertically" width="240"> <img src="Screenshots/answer-feedback.png" alt="A selected wrong answer marked with an X and the correct answer marked with a check" width="240">

## Run the app

1. Open `Trivia.xcodeproj` in Xcode.
2. Choose the `Trivia` scheme and an iPhone or iPad simulator.
3. Run the app. The app target uses Xcode’s recommended iOS deployment target (`RECOMMENDED_IPHONEOS_DEPLOYMENT_TARGET`), which can vary with the installed Xcode version. Choose a simulator supported by that target. An internet connection is required to load categories and questions.

For a physical device, select your signing team in the app target's Signing & Capabilities settings. No API key or third-party dependencies are needed.

## Project layout

- `Trivia/Models`: decoded questions, answer choices, categories, and game settings.
- `Trivia/Services`: the Open Trivia DB request, response checks, and request errors.
- `Trivia/TriviaManager.swift`: loading, answer selection, scoring, and question progress. Changes to game state run on the main actor.
- `Trivia/CategoryStore.swift`: category loading and retry state for the setup screen.
- `Trivia/Views`: the splash screen, home screen, game, and results.
- `Trivia/Components`: answer buttons, primary button labels, and the progress bar.
- `Trivia/Text+TriviaStyle.swift`: shared text styles.
- `Tests/TriviaCoreTests`: game state and network response tests.

The Xcode project compiles the app directly. `Package.swift` makes the models, service, and game state available to tests on macOS without an iOS simulator.

## Game behavior

The setup screen accepts a whole number from 1 to 50, with shortcuts for 10, 20, 30, and 50 questions. Tap the count field or its pencil icon to enter a custom count. Categories open in a searchable sheet. Format and difficulty use selection buttons. The play button stays disabled for empty, invalid, or out-of-range input. Categories load from the API and include an All categories option. If category loading fails, players can retry or play with all categories.

Question types are Mixed, Multiple choice, and True or false. Difficulty can be Any difficulty, Easy, Medium, or Hard. A new setup starts with 30 questions, all categories, mixed types, and medium difficulty. Choosing an unrestricted option omits that filter from the request.

Questions load when a game starts. A loading indicator appears during the request. If too few questions match, **Change settings** takes the player back to setup with their selections. Other load failures can offer **Try again**.

Each question accepts one answer and awards one point for a correct choice. A check marks the correct choice and an X marks an incorrect choice the player picked. The app shows and announces the result to VoiceOver, including the correct answer after a miss. **Next question** opens the next prompt at the top of the screen. **Play again** requests a new round with the same settings and resets the score once it loads. **Build a different round** returns to setup.

Some category, type, and difficulty combinations have fewer questions than requested. The app reports this and suggests reducing the count or changing the filters. It does not silently change the requested round. Requests use Base64 encoding so punctuation and Unicode appear as plain text. Open Trivia DB limits question requests to one per IP address every five seconds. A retry during that window can show a rate-limit message. See the [API documentation](https://opentdb.com/api_config.php) for response codes and request options, and the [category endpoint](https://opentdb.com/api_category.php) for available categories.

Scores are kept for the current game only. There is no offline question bank or saved game history.

## Check changes

Run the core tests from the repository root:

```sh
swift test
```

The tests use local responses and do not call the live API. They cover count validation, request filters, category loading and retry, both question formats, scoring, answer selection, progress, replay settings, cancellation, text decoding, HTTP failures, API rate limits, and unavailable question combinations.

Build for the iOS simulator without device signing:

```sh
xcodebuild -project Trivia.xcodeproj -scheme Trivia \
  -configuration Debug -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO build
```

For a manual check, try counts of 1 and 50, then empty text, 0, and 51. Choose a category and true/false questions, finish a round, replay, and return to change settings. Try loading with the network disconnected. Also check large text sizes, a narrow screen, VoiceOver answer selection, and Reduce Motion during the splash screen.

## Credits

Questions come from [Open Trivia DB](https://opentdb.com/) under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).

The [Cartoon Trivia README](docs/cartoon-trivia/README.md) shows the original welcome screen and explains how to run the 2022 version.

[Original game recording](https://user-images.githubusercontent.com/105057858/201753633-d30b3acb-2619-4cd9-9b70-b7c50ce67d3d.mov)
