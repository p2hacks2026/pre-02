boolean isAppleMoveMode = false;
boolean isAppleSwordScene = false;
boolean isMoveUpPressed = false;
boolean isMoveLeftPressed = false;
boolean isMoveDownPressed = false;
boolean isMoveRightPressed = false;
PImage sealedSwordImage;
PImage awakenedSwordImage;
float appleMoveStartX;
float appleMoveStartY;
int lastAppleMoveUpdateAt;
final float APPLE_MOVE_SPEED = 240;
final float SECRET_APPLE_SCALE = 0.1573;
final float SECRET_SWORD_SCALE = 0.156;
final float SECRET_SWORD_VERTICAL_OFFSET = -30;
final float SECRET_SWORD_HITBOX_SCALE = 0.20592;
final int SECRET_SWORD_SWING_DURATION_MS = 900;
final int SECRET_SWORD_SWING_COOLDOWN_MS = 3000;
final float SECRET_SWORD_SWING_ANGLE = radians(190);
final float SECRET_SWORD_SWING_HITBOX_WIDTH_SCALE = 0.10;
final float SECRET_SWORD_SWING_HITBOX_HEIGHT_SCALE = 0.55;
final float SECRET_SWORD_PIVOT_Y_RATIO = 0.25;
boolean hasAwakenedSword = false;
boolean isSecretSwordSwinging = false;
boolean isSecretSwordSwingKeyDown = false;
int secretSwordSwingStartedAt = 0;
int secretSwordSwingReadyAt = 0;
float secretSwordSwingStartAngle = 0;
float secretSwordSwingDirectionX = 0;
float secretSwordSwingDirectionY = -1;
float lastAppleMoveDirectionX = 0;
float lastAppleMoveDirectionY = -1;
boolean isAppleRabbitMoving = false;
boolean hasAppleRabbitWrapped = false;
float appleRabbitMoveStartX;
final float APPLE_RABBIT_MOVE_SPEED_PER_TICK = 4;

void loadAppleMovementAssets() {
  sealedSwordImage = loadRequiredImage("apple_minigame/sword_sealed.PNG");
  awakenedSwordImage = loadRequiredImage("apple_minigame/sword_awaken.PNG");
}

boolean beginAppleMoveMode() {
  if (screenState != GAME_SCREEN || isGameInputLocked || isAppleMoveMode) {
    return false;
  }

  isAppleSwordScene = false;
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
  boolean reachedTopBoundary = false;
  if (moveMagnitude > 0) {
    moveX /= moveMagnitude;
    moveY /= moveMagnitude;
    lastAppleMoveDirectionX = moveX;
    lastAppleMoveDirectionY = moveY;
    float moveDistance = APPLE_MOVE_SPEED * elapsedSeconds;
    float zoomScale = isAppleSwordScene
      ? SECRET_APPLE_SCALE
      : getAppleZoomScale();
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
    reachedTopBoundary = appleCenterY <= minY;
  }

  if (!isAppleSwordScene && reachedTopBoundary) {
    isAppleSwordScene = true;
    appleCenterX = width / 2.0;
    appleCenterY = height
      - appleVisibleBottomRatio * GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE;
    lastAppleMoveDirectionX = 0;
    lastAppleMoveDirectionY = -1;
  }

  if (isAppleSwordScene && !hasAwakenedSword && isAppleOverSecretSwordHitbox()) {
    hasAwakenedSword = true;
  }

  if (isSecretSwordSwinging
    && now - secretSwordSwingStartedAt >= SECRET_SWORD_SWING_DURATION_MS) {
    isSecretSwordSwinging = false;
    secretSwordSwingReadyAt = now + SECRET_SWORD_SWING_COOLDOWN_MS;
  }
}

boolean isAppleOverSecretSwordHitbox() {
  float swordHitboxCenterX = width / 2.0
    + width * 0.02 * SECRET_SWORD_SCALE;
  float swordHitboxCenterY = getSecretSwordHitboxCenterY();
  float swordHalfWidth = width * 0.49 * SECRET_SWORD_HITBOX_SCALE / 2.0;
  float swordHalfHeight = getSecretSwordHitboxHeight() / 2.0;
  float appleLeft = appleCenterX
    + appleVisibleLeftRatio * GAME_APPLE_WIDTH * SECRET_APPLE_SCALE;
  float appleRight = appleCenterX
    + appleVisibleRightRatio * GAME_APPLE_WIDTH * SECRET_APPLE_SCALE;
  float appleTop = appleCenterY
    + appleVisibleTopRatio * GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE;
  float appleBottom = appleCenterY
    + appleVisibleBottomRatio * GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE;

  return appleRight >= swordHitboxCenterX - swordHalfWidth
    && appleLeft <= swordHitboxCenterX + swordHalfWidth
    && appleBottom >= swordHitboxCenterY - swordHalfHeight
    && appleTop <= swordHitboxCenterY + swordHalfHeight;
}

void beginSecretSwordSwing() {
  int now = millis();
  if (!hasAwakenedSword
    || isSecretSwordSwinging
    || now < secretSwordSwingReadyAt) {
    return;
  }

  secretSwordSwingStartedAt = now;
  secretSwordSwingDirectionX = lastAppleMoveDirectionX;
  secretSwordSwingDirectionY = lastAppleMoveDirectionY;
  secretSwordSwingStartAngle = atan2(
    secretSwordSwingDirectionY,
    secretSwordSwingDirectionX
  ) + HALF_PI - SECRET_SWORD_SWING_ANGLE / 2.0;
  isSecretSwordSwinging = true;
}

float getSecretSwordSwingAngle() {
  float progress = constrain(
    (millis() - secretSwordSwingStartedAt)
      / (float) SECRET_SWORD_SWING_DURATION_MS,
    0,
    1
  );
  return secretSwordSwingStartAngle + SECRET_SWORD_SWING_ANGLE * progress;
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
  isAppleSwordScene = false;
  isMoveUpPressed = false;
  isMoveLeftPressed = false;
  isMoveDownPressed = false;
  isMoveRightPressed = false;
  hasAwakenedSword = false;
  isSecretSwordSwinging = false;
  isSecretSwordSwingKeyDown = false;
  secretSwordSwingStartedAt = 0;
  secretSwordSwingReadyAt = 0;
  secretSwordSwingStartAngle = 0;
  secretSwordSwingDirectionX = 0;
  secretSwordSwingDirectionY = -1;
  lastAppleMoveDirectionX = 0;
  lastAppleMoveDirectionY = -1;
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

void drawAppleSwordScene() {
  if (!hasAwakenedSword) {
    float swordCenterY = height / 2.0 + SECRET_SWORD_VERTICAL_OFFSET;
    image(
      sealedSwordImage,
      width / 2.0,
      swordCenterY,
      width * SECRET_SWORD_SCALE,
      height * SECRET_SWORD_SCALE
    );

    pushStyle();
    rectMode(CENTER);
    stroke(90, 190, 255, 150);
    strokeWeight(2);
    fill(90, 190, 255, 45);
    rect(
      width / 2.0 + width * 0.02 * SECRET_SWORD_SCALE,
      getSecretSwordHitboxCenterY(),
      width * 0.49 * SECRET_SWORD_HITBOX_SCALE,
      getSecretSwordHitboxHeight()
    );
    popStyle();
  }

  image(
    appleImage,
    appleCenterX,
    appleCenterY,
    GAME_APPLE_WIDTH * SECRET_APPLE_SCALE,
    GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE
  );

  float appleHitboxWidth = (appleVisibleRightRatio - appleVisibleLeftRatio)
    * GAME_APPLE_WIDTH * SECRET_APPLE_SCALE;
  float appleHitboxHeight = (appleVisibleBottomRatio - appleVisibleTopRatio)
    * GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE;
  float appleHitboxCenterX = appleCenterX
    + (appleVisibleLeftRatio + appleVisibleRightRatio) / 2.0
    * GAME_APPLE_WIDTH * SECRET_APPLE_SCALE;
  float appleHitboxCenterY = appleCenterY
    + (appleVisibleTopRatio + appleVisibleBottomRatio) / 2.0
    * GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE;

  pushStyle();
  rectMode(CENTER);
  stroke(255, 220, 40, 150);
  strokeWeight(2);
  fill(255, 235, 80, 45);
  rect(
    appleHitboxCenterX,
    appleHitboxCenterY,
    appleHitboxWidth,
    appleHitboxHeight
  );
  popStyle();

  if (hasAwakenedSword) {
    drawAppleAwakenedSword();
    drawSecretSwordSwingControls();
  }

  pushStyle();
  textAlign(LEFT, TOP);
  textSize(16);
  fill(50, 90);
  text("Ctrl+Rでリセット", 12, 12);
  popStyle();

  drawAppleMovementControls();
}

void drawAppleAwakenedSword() {
  pushMatrix();
  translate(appleCenterX, appleCenterY);

  float swordImageWidth = width * SECRET_SWORD_SCALE;
  float swordImageHeight = height * SECRET_SWORD_SCALE;
  float appleHalfWidth = (appleVisibleRightRatio - appleVisibleLeftRatio)
    * GAME_APPLE_WIDTH * SECRET_APPLE_SCALE / 2.0;
  float appleHalfHeight = (appleVisibleBottomRatio - appleVisibleTopRatio)
    * GAME_APPLE_HEIGHT * SECRET_APPLE_SCALE / 2.0;
  float swordPivotX = appleHalfWidth;
  float swordPivotY = 0;
  float swordAngle = 0;
  if (isSecretSwordSwinging) {
    float swordDirectionX = secretSwordSwingDirectionX;
    float swordDirectionY = secretSwordSwingDirectionY;
    float appleFrontDistance = 1.0 / sqrt(
      swordDirectionX * swordDirectionX
        / (appleHalfWidth * appleHalfWidth)
        + swordDirectionY * swordDirectionY
        / (appleHalfHeight * appleHalfHeight)
    );
    swordPivotX = swordDirectionX * appleFrontDistance;
    swordPivotY = swordDirectionY * appleFrontDistance;
    swordAngle = getSecretSwordSwingAngle();
  }

  translate(swordPivotX, swordPivotY);
  rotate(swordAngle);
  scale(1, -1);
  if (isSecretSwordSwinging) {
    pushStyle();
    rectMode(CENTER);
    stroke(110, 220, 130, 170);
    strokeWeight(2);
    fill(150, 245, 165, 65);
    rect(
      0,
      swordImageHeight * (SECRET_SWORD_PIVOT_Y_RATIO + 0.16),
      width * SECRET_SWORD_SWING_HITBOX_WIDTH_SCALE * SECRET_SWORD_SCALE,
      height * SECRET_SWORD_SWING_HITBOX_HEIGHT_SCALE * SECRET_SWORD_SCALE
    );
    popStyle();
  }

  image(
    awakenedSwordImage,
    0,
    swordImageHeight * SECRET_SWORD_PIVOT_Y_RATIO,
    swordImageWidth,
    swordImageHeight
  );
  popMatrix();
}

void drawSecretSwordSwingControls() {
  int now = millis();
  float cooldownSeconds = max(0, secretSwordSwingReadyAt - now) / 1000.0;
  String statusText = isSecretSwordSwinging
    ? "振り中"
    : cooldownSeconds > 0
      ? "あと " + nf(cooldownSeconds, 1, 1) + " 秒"
      : "剣を振る";
  float keyWidth = 140;
  float keyHeight = 36;
  float keyX = width - 18 - keyWidth / 2.0;
  float keyY = height - 18 - keyHeight / 2.0;

  pushStyle();
  rectMode(CENTER);
  textAlign(CENTER, CENTER);
  textSize(14);
  fill(35);
  text(statusText, keyX, keyY - keyHeight / 2.0 - 12);
  noStroke();
  fill(65);
  rect(keyX, keyY + 3, keyWidth, keyHeight, 7);
  fill(isSecretSwordSwinging ? 150 : 225);
  stroke(75);
  strokeWeight(1.5);
  rect(keyX, keyY, keyWidth, keyHeight, 7);
  fill(35);
  textSize(16);
  text("SPACE", keyX, keyY);
  popStyle();
}

float getSecretSwordHitboxCenterY() {
  return height / 2.0 + SECRET_SWORD_VERTICAL_OFFSET
    - height * 0.08 * SECRET_SWORD_SCALE
    + height * 0.01;
}

float getSecretSwordHitboxHeight() {
  return height * 0.68 * SECRET_SWORD_HITBOX_SCALE;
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
