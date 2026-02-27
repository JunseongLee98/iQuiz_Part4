# iQuiz Part 2 — Written Answers

## Extra Credit: Discoverability (1 point)

**Question:** Swiping right or left isn't "discoverable" easily; how would you tell the user that this functionality is present?

**Answer:**

This implementation uses three approaches to make swipe gestures discoverable:

1. **First-time alert (onboarding):** When a user selects their first quiz topic, a one-time alert appears with the title "Swipe Gestures" and the message: *"Swipe right to submit or go to next. Swipe left to quit the quiz and return to topics."* This introduces the feature right when the user enters a quiz, without requiring them to hunt for it.

2. **Persistent hint labels:** On both the Question and Answer scenes, a small caption is always visible below the main action button:
   - Question scene: *"→ Swipe right to submit • ← Swipe left to quit"*
   - Answer scene: *"→ Swipe right for next • ← Swipe left to quit"*
   
   These labels stay visible throughout the quiz, so users who didn’t see or recall the first alert can still discover the gestures.

3. **Clear, consistent affordances:** The hints use arrow symbols (→ and ←) to suggest direction and are placed near the primary buttons, reinforcing that swipe is an alternative way to perform the same actions.

**Alternative approaches considered:** An info button in the navigation bar, a "Tips" section in Settings, or a short tutorial overlay. The chosen mix of a one-time alert and persistent hints balances discoverability with minimal intrusion into the quiz flow.
