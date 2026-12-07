final int GAME_APPLE_WIDTH = 560;
final int GAME_APPLE_HEIGHT = 420;

void drawGameScreen() {
  if (isAppleMoveMode) {
    updateAppleMoveMode();
  }
  updateAppleReaction();
  if (doorReactionStage != DOOR_REACTION_NONE) {
    drawDoorReaction();
  } else if (isFallPitAnimationPlaying) {
    drawFallPitAnimation();
  } else if (isVanishAnimationPlaying) {
    drawVanishAnimation();
  } else if (appleIsVisible) {
    drawApple();
  }

  boolean canShowResetHint = (isGameInputLocked || isAppleMoveMode)
    && !isFallPitAnimationPlaying
    && !isVanishAnimationPlaying
    && (isAppleMoveMode
      || doorReactionStage == DOOR_REACTION_NONE
      || doorReactionStage == DOOR_REACTION_WAITING_FOR_CLICK
      || doorReactionStage == DOOR_REACTION_COMPLETE);
  if (canShowResetHint) {
    pushStyle();
    textAlign(CENTER, CENTER);
    textSize(24);
    fill(35);
    if (doorReactionStage == DOOR_REACTION_WAITING_FOR_CLICK || doorReactionStage == DOOR_REACTION_COMPLETE) {
      text("Push more apple", width / 2.0, height * 0.82);
    }
    text("Ctrl+Rでリセット", width / 2.0, height * 0.875);
    popStyle();
  }

  if (isAppleMoveMode) {
    drawAppleMoveKeyboard();
  }
}

void drawAppleMoveKeyboard() {
  float keySize = 36;
  float keyGap = 6;
  float firstKeyX = 18 + keySize / 2.0;
  float bottomRowY = height - 18 - keySize / 2.0;
  float keyStep = keySize + keyGap;
  drawAppleMoveKey("W", firstKeyX + keyStep, bottomRowY - keyStep, isMoveUpPressed);
  drawAppleMoveKey("A", firstKeyX, bottomRowY, isMoveLeftPressed);
  drawAppleMoveKey("S", firstKeyX + keyStep, bottomRowY, isMoveDownPressed);
  drawAppleMoveKey("D", firstKeyX + keyStep * 2, bottomRowY, isMoveRightPressed);
}

void drawAppleMoveKey(String label, float x, float y, boolean isPressed) {
  pushStyle();
  rectMode(CENTER);
  textAlign(CENTER, CENTER);
  textSize(18);
  noStroke();
  fill(65);
  rect(x, y + 3, 36, 36, 7);
  fill(isPressed ? 150 : 225);
  stroke(75);
  strokeWeight(1.5);
  rect(x, y + (isPressed ? 3 : 0), 36, 36, 7);
  fill(35);
  text(label, x, y + (isPressed ? 3 : 0));
  popStyle();
}
