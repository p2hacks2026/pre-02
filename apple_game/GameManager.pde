final int TITLE_SCREEN = 0;
final int TITLE_APPLE_ZOOM = 1;
final int TITLE_APPLE_FALL = 2;
final int GAME_SCREEN = 3;

int screenState = TITLE_SCREEN;
int startAnimationStartedAt = 0;
boolean isGameInputLocked = false;
boolean isAppleMoveMode = false;
boolean isMoveUpPressed = false;
boolean isMoveLeftPressed = false;
boolean isMoveDownPressed = false;
boolean isMoveRightPressed = false;
float appleMoveStartX;
float appleMoveStartY;
int lastAppleMoveUpdateAt;
final float APPLE_MOVE_SPEED = 240;

boolean beginGameAction() {
  if (screenState != GAME_SCREEN || isGameInputLocked) {
    return false;
  }

  isGameInputLocked = true;
  return true;
}

boolean beginAppleMoveMode() {
  if (screenState != GAME_SCREEN || isGameInputLocked || isAppleMoveMode) {
    return false;
  }

  appleMoveStartX = appleCenterX;
  appleMoveStartY = appleCenterY;
  lastAppleMoveUpdateAt = millis();
  isAppleMoveMode = true;
  return true;
}

void setAppleMoveKeyState(char pressedKey, boolean isPressed) {
  char moveKey = Character.toUpperCase(pressedKey);
  if (moveKey == 'W') {
    isMoveUpPressed = isPressed;
  } else if (moveKey == 'A') {
    isMoveLeftPressed = isPressed;
  } else if (moveKey == 'S') {
    isMoveDownPressed = isPressed;
  } else if (moveKey == 'D') {
    isMoveRightPressed = isPressed;
  }
}

void updateAppleMoveMode() {
  int now = millis();
  float elapsedSeconds = (now - lastAppleMoveUpdateAt) / 1000.0;
  lastAppleMoveUpdateAt = now;

  float moveX = (isMoveRightPressed ? 1 : 0) - (isMoveLeftPressed ? 1 : 0);
  float moveY = (isMoveDownPressed ? 1 : 0) - (isMoveUpPressed ? 1 : 0);
  float moveMagnitude = sqrt(moveX * moveX + moveY * moveY);
  if (moveMagnitude == 0) {
    return;
  }

  moveX /= moveMagnitude;
  moveY /= moveMagnitude;
  float moveDistance = APPLE_MOVE_SPEED * elapsedSeconds;
  float visibleLeftOffset = appleVisibleLeftRatio * GAME_APPLE_WIDTH;
  float visibleRightOffset = appleVisibleRightRatio * GAME_APPLE_WIDTH;
  float visibleTopOffset = appleVisibleTopRatio * GAME_APPLE_HEIGHT;
  float visibleBottomOffset = appleVisibleBottomRatio * GAME_APPLE_HEIGHT;
  appleCenterX = constrain(
    appleCenterX + moveX * moveDistance,
    -visibleLeftOffset,
    width - visibleRightOffset
  );
  appleCenterY = constrain(
    appleCenterY + moveY * moveDistance,
    -visibleTopOffset,
    height - visibleBottomOffset
  );
}

void resetAppleMoveMode() {
  if (isAppleMoveMode) {
    appleCenterX = appleMoveStartX;
    appleCenterY = appleMoveStartY;
  }
  isAppleMoveMode = false;
  isMoveUpPressed = false;
  isMoveLeftPressed = false;
  isMoveDownPressed = false;
  isMoveRightPressed = false;
}

void resetAppleReactionState() {
  appleIsAngry = false;
  appleIsBlue = false;
  appleHasEyes = false;
  appleIsVisible = true;
  appleEyeRotation = 0;
  fallPitFrameIndex = 0;
  lastFallPitFrameTime = 0;
  isFallPitAnimationPlaying = false;
  vanishFrameIndex = 0;
  lastVanishFrameTime = 0;
  isVanishAnimationPlaying = false;
  doorReactionStage = DOOR_REACTION_NONE;
  doorReactionFrameIndex = 0;
  lastDoorReactionFrameTime = 0;
  doorReactionStageStartedAt = 0;
}

void resetGameState() {
  resetAppleReactionState();
  resetAppleMoveMode();
  isGameInputLocked = false;
}

void beginTitleAppleZoom() {
  startAnimationStartedAt = millis();
  screenState = TITLE_APPLE_ZOOM;
}

void beginTitleAppleFall() {
  startAnimationStartedAt = millis();
  screenState = TITLE_APPLE_FALL;
}

void finishTitleAnimation() {
  screenState = GAME_SCREEN;
}
