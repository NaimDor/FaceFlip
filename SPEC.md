# Face-guessing game: v1 spec

Working title: **FaceFlip** (placeholder). Do not use "Guess Who" in the app name, UI or metadata; it is a Hasbro trademark.

## Goal

Two people play a guess-the-person game on one iPhone, using 24 people the owner knows. The app fills the board from Contacts, then from the photo library.

v1 answers one question: is this fun with real friends' faces?

## Out of scope for v1

- Accounts, backend, analytics, ads, purchases
- Two-phone play and group invite links
- Instagram or Facebook integration
- AI opponent or in-app question list

## Stack

- Swift, SwiftUI, SwiftData
- iOS 18 minimum, iPhone, portrait
- Apple frameworks only: Contacts, ContactsUI, PhotosUI, Vision
- No network calls

## Flow

1. **Home**: New board, saved boards, Play.
2. **Build board**: choose 12, 16 or 24 people (default 24), then "Fill from Contacts" or "Add from Photos".
3. **Review**: grid of the picked people. Swap, remove, rename or re-crop any of them. Play unlocks when every slot has a photo and a name.
4. **Game**: pass-and-play (rules below).
5. **Result**: winner, both secret people revealed, Rematch (same board, new secrets).

## Filling from Contacts

- Explain why access is needed before showing the system prompt. Set `NSContactsUsageDescription`.
- Handle every authorization status: not determined, authorized, limited, denied, restricted.
- **Limited:** use the shared contacts and offer the system contact access picker to add more.
- **Denied or restricted:** continue with Photos. Never block the user.
- Fetch only name fields and image fields, off the main thread.
- Eligible contact: has image data and a non-empty name.
- Prefer contacts where Vision finds a face, since some images are logos or pets. Use the others only if slots remain.
- Pick randomly from the eligible contacts. Swap draws an unused one.
- If there are too few, show "Found 9 of 24" and offer Photos for the rest or a smaller board.

## Filling from Photos

- Use `PhotosPicker` with multiple selection. It needs no photo library permission.
- Detect faces with Vision. Respect image orientation and convert Vision's normalized, lower-left-origin coordinates correctly.
- Crop a square around each face with about 40% padding, clamped to the image bounds.
- Several faces in one photo: let the user choose which to add.
- No face found: offer a manual crop.
- Ask for a name for each face. Do not try to identify anyone.

## Game rules

- Each player gets an independently random secret person from the board. Both may get the same one.
- Each player has their own flipped-card state.
- On a turn, the player sees their board and can press and hold to peek at their own secret person.
- They ask one yes/no question out loud, flip cards by tapping, then tap End turn. Tapping a flipped card restores it.
- Instead of asking, they may make a final guess, with a confirmation step. Correct wins; wrong loses.
- Between turns, a full-screen "Pass the phone to <name>" cover hides everything until tapped.
- The first player is random. Card order is shuffled separately for each player.

## Data model

- `Board`: id, name, createdAt, size, people
- `Person`: id, displayName, imageData (external storage), source (contacts or photos)
- `Game`: boardID, two player states (name, secretPersonID, flippedIDs, cardOrder), currentPlayer, winner

Keep game rules in a plain Swift type with no SwiftUI or SwiftData imports, and with injectable randomness. Save an in-progress game so it survives the app closing.

Store resized copies (about 600 px square), not references to contacts, so boards still work if access is removed.

## UI

- 24 cards in a 4 x 6 grid, all visible without scrolling on every supported iPhone
- Card: photo with first name below. For duplicate first names, add a last initial.
- 3D flip animation with a light haptic; respect Reduce Motion
- Flipped cards must be distinguishable without relying on color
- VoiceOver label: name and up/down state
- Put all strings in a String Catalog. Support Hebrew, including right-to-left layout, and English.

## Privacy

- Everything stays on the device. Say so on the permission screen.
- Deleting a board deletes its images.
- Hide game content in the app switcher so secrets do not leak.

## Build order

Stop after each milestone so it can be tested on a device.

1. Game engine with unit tests, plus a debug board of 24 generated initials avatars
2. Full pass-and-play UI on the debug board
3. Contacts import and Review screen
4. Photos import with face cropping
5. Saved boards, Hebrew, accessibility, polish

## Done when

- [ ] A full game works on one phone, and neither player sees the other's secret by accident
- [ ] With Contacts denied, a board can still be built from Photos alone
- [ ] Limited Contacts access works, and more contacts can be added later
- [ ] A board can mix people from Contacts and Photos
- [ ] Force-quitting mid-game and reopening restores the game
- [ ] Tests cover correct guess, wrong guess, flip and restore, turn order, secret selection and rematch

## Later

- Two phones: share a board file over AirDrop, then live play
- Group link: each friend adds their own selfie and name
