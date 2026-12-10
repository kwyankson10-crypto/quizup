# QuizUp — quiz game

Vibrant violet multiple-choice quiz.

## Features
- 4 categories (General Knowledge, Science, Technology, Africa), 12 questions each
- Each round: 10 random questions, shuffled answers, 20-second timer per question
- Instant correct/wrong feedback with haptics
- Results screen with score, personal-best badge and full answer review
- Play again or return home; best scores and games played saved locally

Questions live in `lib/questions.dart` — easy to extend.

## Run
```
flutter pub get
flutter run
flutter test
flutter build apk --release
```
