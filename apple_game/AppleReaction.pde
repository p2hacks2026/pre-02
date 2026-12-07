void loadAppleReactionAssets() {
  loadFallPitAssets();
  loadVanishAssets();
  loadDoorReactionAssets();
}

void handleAppleReactionKey(char pressedKey) {
  char reactionKey = Character.toUpperCase(pressedKey);
  if (reactionKey != 'A' && reactionKey != 'B' && reactionKey != 'E' && reactionKey != 'D' && reactionKey != 'V' && reactionKey != 'O') {
    return;
  }
  if (!beginGameAction()) {
    return;
  }

  if (reactionKey == 'A') {
    appleIsAngry = true;
  } else if (reactionKey == 'B') {
    appleIsBlue = true;
  } else if (reactionKey == 'E') {
    appleHasEyes = true;
    appleEyeRotation = atan2(mouseY - height / 2.0, mouseX - width / 2.0);
  } else if (reactionKey == 'D') {
    startFallPitAnimation();
  } else if (reactionKey == 'V') {
    startVanishAnimation();
  } else if (reactionKey == 'O') {
    startDoorReaction();
  }
}

void handleAppleReactionMousePressed() {
  handleDoorReactionMousePressed();
}

void updateAppleReaction() {
  if (appleHasEyes) {
    appleEyeRotation = atan2(mouseY - height / 2.0, mouseX - width / 2.0);
  }
}
