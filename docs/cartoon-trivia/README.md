# Cartoon Trivia

I built this SwiftUI game in 2022. It opens with an animated splash and a cartoon-themed welcome screen, then plays a round of 30 medium-difficulty questions from Open Trivia DB’s Cartoon & Animations category. The [current Trivia app](../../README.md) adds round settings and more categories.

## Screenshot

<img src="welcome.png" width="280" alt="Original Cartoon Trivia welcome screen with Tom and Jerry artwork and a Let’s Begin button">

## Run locally

Clone the repository and check out [`legacy/cartoon-trivia`](https://github.com/GetRighhttt/TriviaGame/tree/legacy/cartoon-trivia). Open `Trivia/Trivia.xcodeproj` in Xcode and run the `Trivia` scheme on an iPhone or iPad simulator running iOS 16.1 or later. An internet connection is required to load questions. No API key is needed. Select your own signing team to run on a physical device.

## Game behavior

Questions start loading when the welcome screen creates `TriviaManager`. Tap **Let’s Begin!** to open the round, choose an answer, and continue through the questions. The final screen shows the score and has a **Try Again?** button that requests another round.

The question count, category, and difficulty are fixed in `TriviaManager.swift`. The app keeps scores for the current round. Check the Xcode console if questions fail to load. An HTTP error can close the app.

## Project layout

- `Trivia/Trivia/Views`: splash, welcome, question, and results screens.
- `Trivia/Trivia/TriviaManager.swift`: network request, current question, answer selection, progress, and scoring.
- `Trivia/Trivia/Models`: decoded questions and shuffled answer choices.
- `Trivia/Trivia/Component`: answer buttons, progress bar, and shared button label.

[Original game recording](https://user-images.githubusercontent.com/105057858/201753633-d30b3acb-2619-4cd9-9b70-b7c50ce67d3d.mov)
