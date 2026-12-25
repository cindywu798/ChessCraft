# ChessCraft — Warm Wooden Chess Academy for iPad & iOS

A native **SwiftUI** English chess learning app crafted first for **iPad** (landscape & portrait split-view coaching desks) with full **iPhone** support (`iOS 16.0+`). Zero third-party dependencies, full FIDE chess rules engine, custom vector Staunton chess pieces, warm wooden board acoustics, and automated **GitHub Actions + Apple Cloud Signing → TestFlight** deployment.

- **Display Name**: `ChessCraft`
- **Bundle Identifier**: `com.cindy.ChessCraft`
- **Apple Team ID**: `G52H23284U`
- **Target Devices**: iPad & iPhone (`iOS 16.0+`, Universal `"1,2"`)
- **Entry Point**: `ChessCraft.xcodeproj` (Scheme: `ChessCraft`)

## Highlights

- **Structured Academy Curriculum — 6 Chapters, 30 Interactive Lessons (64 Board Drills)**:
  1. **Meet the Pieces** — Rook, Bishop, Queen, King, Knight, and Pawn movement & capture mastery.
  2. **Special Rules & Check** — C-B-R check defense, Checkmate vs. Stalemate, Kingside & Queenside Castling, En Passant, and Pawn Promotion.
  3. **Essential Checkmates** — Back-Rank Mate, Helper-King Queen Mate, Two-Rook Ladder Mate, Philidor Smothered Mate, and Scholar's Mate defense.
  4. **Core Tactics** — Knight Forks, Royal Pins, Skewers, Discovered Checks, Removing the Defender, and Deflection & Decoy.
  5. **Opening Mastery** — Center Control, Knights Before Bishops, Early Castling & Connected Rooks, and Punishing Early Queen Raids.
  6. **Winning Endgames** — Rule of the Square, King & Pawn Opposition, Rook Behind the Passed Pawn (Tarrasch), and Simplifying Ahead a Piece.
- **Tactical Puzzle Trainer — 36 FIDE-Verified Puzzles**:
  - 6 categories (**Mate in 1**, **Mate in 2**, **Forks**, **Pins & Skewers**, **Discovered Attacks**, **Endgame Tactics**) plus a **Daily Puzzle**, Elo rating tracker, streak counter, 2-stage progressive hints, and automatic opponent replies on multi-move tactics.
- **Interactive Opening Explorer — 8 Classic Repertoires**:
  - **White**: Italian Game, London System, Queen's Gambit, Ruy Lopez.
  - **Black**: Sicilian Defense, French Defense, Caro-Kann Defense, King's Indian Defense.
  - Switch seamlessly between **Guided Study** (move-by-move Coach Arthur annotations + arrows) and **Practice Drill** (rehearse from memory!).
- **Coach-Assisted AI Sparring Studio**:
  - 4 distinct AI personalities (**Pip 650**, **Clara 1050**, **Coach Arthur 1400**, **Master Elena 1750**) powered by an alpha-beta minimax engine with piece-square tables, quiescence search, and opening book.
  - Includes 4 built-in **Endgame Drills**, vertical **Evaluation Bar**, **Live Coach Hint** with plain-English explanations & board arrows, optional **Blunder Alerts**, **Hanging-Piece Threat Highlights**, Undo, Flip Board, and **SAN Move Notation**.
- **Warm Woodcraft Aesthetic & Compliance**:
  - Custom high-DPI vector Staunton pieces, 3 selectable wooden board themes (**Walnut & Maple**, **Tournament Green**, **Olive & Birch**), synthesized `AVAudioEngine` wooden acoustics, haptics, `PrivacyInfo.xcprivacy` (`Data Not Collected`), and `ITSAppUsesNonExemptEncryption = false`.

## Interactive Web Preview

Open [`WebPreview/index.html`](WebPreview/index.html) in any browser to try all 30 lessons, 36 puzzles, 8 openings, and live AI sparring with Coach Arthur.

## Automated TestFlight Deployment (GitHub Actions)

This repository includes [`.github/workflows/testflight.yml`](.github/workflows/testflight.yml), [`.github/workflows/asc-maintenance.yml`](.github/workflows/asc-maintenance.yml), [`ExportOptions.plist`](ExportOptions.plist), and [`scripts/asc_helper.py`](scripts/asc_helper.py) using **GitHub Actions (`macos-26`) + Apple Cloud Signing**. Pushing to `main` automatically registers the Bundle ID, archives an iOS/iPadOS Release build, Cloud-Signs via App Store Connect API, and uploads straight to TestFlight once the App record exists.

## Running Locally in Xcode

1. Clone the repository and open `ChessCraft.xcodeproj` in Xcode 15+.
2. Select an iPad or iPhone simulator/device and press **Run** (`Cmd+R`), or press `Cmd+U` to run `ChessCraftTests`.
