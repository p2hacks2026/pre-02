void loadAppleReactionAssets() {
  loadExplosionAssets();
  loadFallPitAssets();
  loadVanishAssets();
  loadWashAssets();
  loadDoorReactionAssets();
}

void handleAppleReactionKey(char pressedKey) {
  char reactionKey = Character.toUpperCase(pressedKey);
  if (reactionKey != 'A' && reactionKey != 'B' && reactionKey != 'C' && reactionKey != 'E' && reactionKey != 'D' && reactionKey != 'F' && reactionKey != 'V' && reactionKey != 'O' && reactionKey != 'G' && reactionKey != 'H' && reactionKey != 'J' && reactionKey != 'K' && reactionKey != 'L' && reactionKey != 'P' && reactionKey != 'R' && reactionKey != 'S' && reactionKey != 'T' && reactionKey != 'U' && reactionKey != 'W' && reactionKey != 'X' && reactionKey != 'Y') {
    return;
  }
  if (!beginGameAction()) {
    return;
  }

  if (reactionKey == 'A') {
    appleIsAngry = true;
  } else if (reactionKey == 'B') {
    appleColorImage = blueAppleImage;
  } else if (reactionKey == 'C') {
    startAppleCuttingMode();
  } else if (reactionKey == 'E') {
    appleHasEyes = true;
    appleEyeRotation = atan2(gameMouseY() - height / 2.0, gameMouseX() - width / 2.0);
  } else if (reactionKey == 'D') {
    startFallPitAnimation();
  } else if (reactionKey == 'F') {
    startAppleFlyAnimation();
  } else if (reactionKey == 'V') {
    startVanishAnimation();
  } else if (reactionKey == 'O') {
    startDoorReaction();
  } else if (reactionKey == 'P') {
    appleColorImage = pixelAppleImage;
  } else if (reactionKey == 'G') {
    appleColorImage = greenAppleImage;
  } else if (reactionKey == 'H') {
    appleIsCut = true;
  } else if (reactionKey == 'R') {
    appleIsRabbit = true;
  } else if (reactionKey == 'J') {
    startAppleJumpAnimation();
  } else if (reactionKey == 'T') {
    startAppleRotationAnimation();
  } else if (reactionKey == 'U') {
    startAppleShakeAnimation();
  } else if (reactionKey == 'K') {
    appleHasCrown = true;
    appleHasBeard = true;
    appleHasStaticEyes = true;
  } else if (reactionKey == 'L') {
    startHeartReaction();
  } else if (reactionKey == 'S') {
    appleHasSmile = true;
    appleHasStaticEyes = true;
  } else if (reactionKey == 'W') {
    startWashAnimation();
  } else if (reactionKey == 'X') {
    appleHasSantaHat = true;
  } else if (reactionKey == 'Y') {
    appleColorImage = yellowAppleImage;
  }
}

void handleQuarterAppleKeyPressed() {
  if (appleIsQuarter) {
    appleQuarterReverseVisible = !appleQuarterReverseVisible;
    return;
  }
  if (!beginGameAction()) {
    return;
  }
  appleIsQuarter = true;
}

void handleAppleReactionMousePressed() {
  handleDoorReactionMousePressed();
}

void updateAppleReaction() {
  if (appleHasEyes) {
    appleEyeRotation = atan2(gameMouseY() - height / 2.0, gameMouseX() - width / 2.0);
  }
}
