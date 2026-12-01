SOUND EFFECTS (alignment #2 — incorrect-answer SFX)
====================================================

The game screens (Word Scramble and Memory Match) play:

  wrong.mp3   - short "incorrect / error" buzz (source: wrong_5.mp3)

This file is included and wired via audioplayers. Playback is wrapped in a
try/catch, so a missing or unplayable asset will never crash the app — the
shake + SnackBar feedback still works.

Optional future SFX (not yet wired up):
  correct.mp3 - positive chime for correct answers
  complete.mp3 - level-complete fanfare
