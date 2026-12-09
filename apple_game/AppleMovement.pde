boolean isAppleMoveMode = false;
boolean isMoveUpPressed = false;
boolean isMoveLeftPressed = false;
boolean isMoveDownPressed = false;
boolean isMoveRightPressed = false;
float appleMoveStartX;
float appleMoveStartY;
int lastAppleMoveUpdateAt;
final float APPLE_MOVE_SPEED = 240;
boolean isAppleRabbitMoving = false;
boolean hasAppleRabbitWrapped = false;
float appleRabbitMoveStartX;
final float APPLE_RABBIT_MOVE_SPEED_PER_TICK = 4;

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
  float zoomScale = getAppleZoomScale();
  float visibleLeftOffset = appleVisibleLeftRatio * GAME_APPLE_WIDTH * zoomScale;
  float visibleRightOffset = appleVisibleRightRatio * GAME_APPLE_WIDTH * zoomScale;
  float visibleTopOffset = appleVisibleTopRatio * GAME_APPLE_HEIGHT * zoomScale;
  float visibleBottomOffset = appleVisibleBottomRatio * GAME_APPLE_HEIGHT * zoomScale;
  float minX = -visibleLeftOffset;
  float maxX = width - visibleRightOffset;
  float minY = -visibleTopOffset;
  float maxY = height - visibleBottomOffset;
  if (minX > maxX) {
    minX = width / 2.0;
    maxX = minX;
  }
  if (minY > maxY) {
    minY = height / 2.0;
    maxY = minY;
  }
  appleCenterX = constrain(
    appleCenterX + moveX * moveDistance,
    minX,
    maxX
  );
  appleCenterY = constrain(
    appleCenterY + moveY * moveDistance,
    minY,
    maxY
  );
}

void beginAppleRabbitMovement() {
  if (!appleIsRabbit || isAppleRabbitMoving) {
    return;
  }

  appleRabbitMoveStartX = appleCenterX;
  hasAppleRabbitWrapped = false;
  isAppleRabbitMoving = true;
}

void updateAppleRabbitMovement() {
  if (!isAppleRabbitMoving) {
    return;
  }

  appleCenterX -= APPLE_RABBIT_MOVE_SPEED_PER_TICK;
  float rabbitCenterX = appleCenterX + APPLE_RABBIT_CENTER_X_OFFSET;
  if (rabbitCenterX + GAME_APPLE_WIDTH / 2.0 < 0) {
    appleCenterX = width + GAME_APPLE_WIDTH / 2.0 - APPLE_RABBIT_CENTER_X_OFFSET;
    hasAppleRabbitWrapped = true;
  }

  if (hasAppleRabbitWrapped && appleCenterX <= appleRabbitMoveStartX) {
    appleCenterX = appleRabbitMoveStartX;
    isAppleRabbitMoving = false;
    hasAppleRabbitWrapped = false;
  }
}

void resetAppleRabbitMovement() {
  if (isAppleRabbitMoving) {
    appleCenterX = appleRabbitMoveStartX;
  }
  isAppleRabbitMoving = false;
  hasAppleRabbitWrapped = false;
  appleRabbitMoveStartX = 0;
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

void drawAppleMovementControls() {
  float keySize = 36;
  float keyGap = 6;
  float firstKeyX = 18 + keySize / 2.0;
  float bottomRowY = height - 18 - keySize / 2.0;
  float keyStep = keySize + keyGap;
  drawAppleMovementKey("W", firstKeyX + keyStep, bottomRowY - keyStep, isMoveUpPressed);
  drawAppleMovementKey("A", firstKeyX, bottomRowY, isMoveLeftPressed);
  drawAppleMovementKey("S", firstKeyX + keyStep, bottomRowY, isMoveDownPressed);
  drawAppleMovementKey("D", firstKeyX + keyStep * 2, bottomRowY, isMoveRightPressed);
}

void drawAppleMovementKey(String label, float x, float y, boolean isPressed) {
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
