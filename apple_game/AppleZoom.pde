boolean isAppleZoomMode = false;
boolean isAppleZoomPlusPressed = false;
boolean isAppleZoomMinusPressed = false;
boolean isAppleZoomPlusKeyDown = false;
boolean isAppleZoomMinusKeyDown = false;
int appleZoomMouseButtonDirection = 0;
int appleZoomNextRepeatAt = 0;
int appleZoomPlusKeyNextRepeatAt = 0;
int appleZoomMinusKeyNextRepeatAt = 0;
int appleZoomOffset = 0;
final int APPLE_ZOOM_OFFSET_LIMIT = 1000;
final int APPLE_ZOOM_STEP = 100;
final int APPLE_ZOOM_REPEAT_DELAY_MS = 350;
final int APPLE_ZOOM_REPEAT_INTERVAL_MS = 100;
final float APPLE_ZOOM_BUTTON_SIZE = 52;
final float APPLE_ZOOM_BUTTON_X = 54;

boolean toggleAppleZoomMode() {
  if (isAppleZoomMode) {
    isAppleZoomMode = false;
    clearAppleZoomButtonState();
    return true;
  }

  if (screenState != GAME_SCREEN || isGameInputLocked || isAppleMoveMode) {
    return false;
  }

  isAppleZoomMode = true;
  return true;
}

float getAppleZoomScale() {
  // Map -1000..+1000 to 10%..1000%, keeping 0 at the original size.
  return pow(10, appleZoomOffset / (float) APPLE_ZOOM_OFFSET_LIMIT);
}

void adjustAppleZoom(int direction) {
  appleZoomOffset = constrain(
    appleZoomOffset + direction * APPLE_ZOOM_STEP,
    -APPLE_ZOOM_OFFSET_LIMIT,
    APPLE_ZOOM_OFFSET_LIMIT
  );
}

boolean isAppleZoomButtonAt(float centerY) {
  return gameMouseX() >= APPLE_ZOOM_BUTTON_X - APPLE_ZOOM_BUTTON_SIZE / 2
    && gameMouseX() <= APPLE_ZOOM_BUTTON_X + APPLE_ZOOM_BUTTON_SIZE / 2
    && gameMouseY() >= centerY - APPLE_ZOOM_BUTTON_SIZE / 2
    && gameMouseY() <= centerY + APPLE_ZOOM_BUTTON_SIZE / 2;
}

void handleAppleZoomMousePressed() {
  float buttonCenterY = height / 2.0;
  if (isAppleZoomButtonAt(buttonCenterY - APPLE_ZOOM_BUTTON_SIZE / 2 - 8)) {
    appleZoomMouseButtonDirection = 1;
    appleZoomNextRepeatAt = millis() + APPLE_ZOOM_REPEAT_DELAY_MS;
    isAppleZoomPlusPressed = true;
    adjustAppleZoom(1);
  } else if (isAppleZoomButtonAt(buttonCenterY + APPLE_ZOOM_BUTTON_SIZE / 2 + 8)) {
    appleZoomMouseButtonDirection = -1;
    appleZoomNextRepeatAt = millis() + APPLE_ZOOM_REPEAT_DELAY_MS;
    isAppleZoomMinusPressed = true;
    adjustAppleZoom(-1);
  }
}

void handleAppleZoomMouseReleased() {
  appleZoomMouseButtonDirection = 0;
  isAppleZoomPlusPressed = isAppleZoomPlusKeyDown;
  isAppleZoomMinusPressed = isAppleZoomMinusKeyDown;
}

void updateAppleZoomButtonHold() {
  int now = millis();
  if (appleZoomMouseButtonDirection != 0 && now >= appleZoomNextRepeatAt) {
    adjustAppleZoom(appleZoomMouseButtonDirection);
    appleZoomNextRepeatAt = now + APPLE_ZOOM_REPEAT_INTERVAL_MS;
  }

  if (isAppleZoomPlusKeyDown && now >= appleZoomPlusKeyNextRepeatAt) {
    adjustAppleZoom(1);
    appleZoomPlusKeyNextRepeatAt = now + APPLE_ZOOM_REPEAT_INTERVAL_MS;
  }
  if (isAppleZoomMinusKeyDown && now >= appleZoomMinusKeyNextRepeatAt) {
    adjustAppleZoom(-1);
    appleZoomMinusKeyNextRepeatAt = now + APPLE_ZOOM_REPEAT_INTERVAL_MS;
  }
}

boolean isAppleZoomPlusKey(char pressedKey) {
  return pressedKey == ';'
    || pressedKey == '；'
    || keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_SEMICOLON;
}

boolean isAppleZoomMinusKey(char pressedKey) {
  return pressedKey == '-'
    || pressedKey == 'ー'
    || pressedKey == '－'
    || pressedKey == '−'
    || keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_MINUS;
}

void handleAppleZoomKeyPressed(char pressedKey) {
  if (isAppleZoomPlusKey(pressedKey)) {
    if (!isAppleZoomPlusKeyDown) {
      adjustAppleZoom(1);
      appleZoomPlusKeyNextRepeatAt = millis() + APPLE_ZOOM_REPEAT_DELAY_MS;
    }
    isAppleZoomPlusKeyDown = true;
    isAppleZoomPlusPressed = true;
  } else if (isAppleZoomMinusKey(pressedKey)) {
    if (!isAppleZoomMinusKeyDown) {
      adjustAppleZoom(-1);
      appleZoomMinusKeyNextRepeatAt = millis() + APPLE_ZOOM_REPEAT_DELAY_MS;
    }
    isAppleZoomMinusKeyDown = true;
    isAppleZoomMinusPressed = true;
  }
}

void handleAppleZoomKeyReleased(char releasedKey) {
  if (isAppleZoomPlusKey(releasedKey)) {
    isAppleZoomPlusKeyDown = false;
    isAppleZoomPlusPressed = false;
    appleZoomPlusKeyNextRepeatAt = 0;
  } else if (isAppleZoomMinusKey(releasedKey)) {
    isAppleZoomMinusKeyDown = false;
    isAppleZoomMinusPressed = false;
    appleZoomMinusKeyNextRepeatAt = 0;
  }
}

void handleAppleZoomWheel(processing.event.MouseEvent event) {
  if (isAppleZoomMode) {
    adjustAppleZoom(-event.getCount());
  }
}

void drawAppleZoomControls() {
  float buttonCenterY = height / 2.0;
  drawAppleZoomButton("+", buttonCenterY - APPLE_ZOOM_BUTTON_SIZE / 2 - 8, isAppleZoomPlusPressed);
  drawAppleZoomButton("-", buttonCenterY + APPLE_ZOOM_BUTTON_SIZE / 2 + 8, isAppleZoomMinusPressed);

  pushStyle();
  textAlign(CENTER, CENTER);
  textSize(18);
  fill(35);
  text(round(getAppleZoomScale() * 100) + "%", APPLE_ZOOM_BUTTON_X, buttonCenterY + APPLE_ZOOM_BUTTON_SIZE + 42);
  popStyle();
}

void drawAppleZoomButton(String label, float centerY, boolean isPressed) {
  pushStyle();
  rectMode(CENTER);
  textAlign(CENTER, CENTER);
  textSize(34);
  stroke(65);
  strokeWeight(2);
  fill(55);
  rect(APPLE_ZOOM_BUTTON_X, centerY + 5, APPLE_ZOOM_BUTTON_SIZE, APPLE_ZOOM_BUTTON_SIZE, 10);
  fill(isPressed ? color(145, 180, 215) : color(235, 243, 250));
  rect(
    APPLE_ZOOM_BUTTON_X,
    centerY + (isPressed ? 5 : 0),
    APPLE_ZOOM_BUTTON_SIZE,
    APPLE_ZOOM_BUTTON_SIZE,
    10
  );
  fill(35);
  text(label, APPLE_ZOOM_BUTTON_X, centerY + (isPressed ? 5 : 0) - 2);
  popStyle();
}

void clearAppleZoomButtonState() {
  isAppleZoomPlusPressed = false;
  isAppleZoomMinusPressed = false;
  isAppleZoomPlusKeyDown = false;
  isAppleZoomMinusKeyDown = false;
  appleZoomMouseButtonDirection = 0;
  appleZoomNextRepeatAt = 0;
  appleZoomPlusKeyNextRepeatAt = 0;
  appleZoomMinusKeyNextRepeatAt = 0;
}

void resetAppleZoomMode() {
  isAppleZoomMode = false;
  appleZoomOffset = 0;
  clearAppleZoomButtonState();
}
