PImage appleCutCursorImage;
boolean isAppleCuttingMode = false;
boolean appleIsCutIntoHalves = false;
boolean isLeftAppleHalfQuartered = false;
boolean isRightAppleHalfQuartered = false;
int appleCutQuarterSequence = 0;
int leftAppleCutQuarterOrder = 0;
int rightAppleCutQuarterOrder = 0;
final float APPLE_CUT_HALF_CENTER_OFFSET_RATIO = 0.24;
final float APPLE_CUT_HALF_HIT_WIDTH_RATIO = 0.45;
final float APPLE_CUT_HALF_HIT_HEIGHT_RATIO = 0.62;
final float APPLE_CUT_RIGHT_HALF_EXTRA_OFFSET = 10;
final float APPLE_CUT_QUARTER_SCALE = 1.125;
final float APPLE_CUT_QUARTER_CENTER_OFFSET_RATIO = 0.11;
final float APPLE_CUT_QUARTER_Y_OFFSET = 30;

void loadAppleCuttingAssets() {
  PImage cutCursorSource = loadRequiredImage("cut_apple/cut.png");
  appleCutCursorImage = cutCursorSource.get(928, 836, 274, 254);
  appleCutCursorImage.resize(32, 30);
}

void startAppleCuttingMode() {
  isAppleCuttingMode = true;
  cursor(appleCutCursorImage, 0, 0);
}

void handleAppleCuttingMousePressed() {
  if (!appleIsCutIntoHalves) {
    if (isMouseOverApple()) {
      appleIsCutIntoHalves = true;
      unlockAppleCatalogEntryByScreenshotPath(
        "screenshots/keyboard/c.png"
      );
    }
    return;
  }

  float halfCenterOffset = GAME_APPLE_WIDTH * APPLE_CUT_HALF_CENTER_OFFSET_RATIO;
  if (!isLeftAppleHalfQuartered
    && isMouseOverAppleCutHalf(appleCenterX - halfCenterOffset)) {
    isLeftAppleHalfQuartered = true;
    leftAppleCutQuarterOrder = ++appleCutQuarterSequence;
  } else if (!isRightAppleHalfQuartered
    && isMouseOverAppleCutHalf(
      appleCenterX + halfCenterOffset + APPLE_CUT_RIGHT_HALF_EXTRA_OFFSET
    )) {
    isRightAppleHalfQuartered = true;
    rightAppleCutQuarterOrder = ++appleCutQuarterSequence;
  }
}

boolean isMouseOverAppleCutHalf(float halfCenterX) {
  return abs(gameMouseX() - halfCenterX)
      <= GAME_APPLE_WIDTH * APPLE_CUT_HALF_HIT_WIDTH_RATIO / 2.0
    && abs(gameMouseY() - appleCenterY)
      <= GAME_APPLE_HEIGHT * APPLE_CUT_HALF_HIT_HEIGHT_RATIO / 2.0;
}

void drawAppleCuttingState() {
  if (!appleIsCutIntoHalves) {
    drawApple();
    return;
  }

  float halfCenterOffset = GAME_APPLE_WIDTH * APPLE_CUT_HALF_CENTER_OFFSET_RATIO;
  float leftHalfCenterX = appleCenterX - halfCenterOffset;
  float rightHalfCenterX = appleCenterX + halfCenterOffset
    + APPLE_CUT_RIGHT_HALF_EXTRA_OFFSET;

  if (isLeftAppleHalfQuartered && isRightAppleHalfQuartered) {
    if (leftAppleCutQuarterOrder < rightAppleCutQuarterOrder) {
      drawAppleCutQuarterPair(leftHalfCenterX);
      drawAppleCutQuarterPair(rightHalfCenterX);
    } else {
      drawAppleCutQuarterPair(rightHalfCenterX);
      drawAppleCutQuarterPair(leftHalfCenterX);
    }
  } else if (isLeftAppleHalfQuartered) {
    drawAppleCutQuarterPair(leftHalfCenterX);
  } else if (isRightAppleHalfQuartered) {
    drawAppleCutQuarterPair(rightHalfCenterX);
  }

  if (!isLeftAppleHalfQuartered) {
    drawAppleCutHalf(leftHalfCenterX);
  }
  if (!isRightAppleHalfQuartered) {
    drawAppleCutHalf(rightHalfCenterX);
  }
}

void drawAppleCutHalf(float halfCenterX) {
  image(
    halfAppleImage,
    halfCenterX,
    appleCenterY,
    GAME_APPLE_WIDTH,
    GAME_APPLE_HEIGHT
  );
}

void drawAppleCutQuarterPair(float halfCenterX) {
  image(
    quarterAppleReverseImage,
    halfCenterX - GAME_APPLE_WIDTH * APPLE_CUT_QUARTER_CENTER_OFFSET_RATIO,
    appleCenterY + APPLE_CUT_QUARTER_Y_OFFSET,
    GAME_APPLE_WIDTH * APPLE_CUT_QUARTER_SCALE,
    GAME_APPLE_HEIGHT * APPLE_CUT_QUARTER_SCALE
  );
  image(
    quarterAppleImage,
    halfCenterX + GAME_APPLE_WIDTH * APPLE_CUT_QUARTER_CENTER_OFFSET_RATIO,
    appleCenterY + APPLE_CUT_QUARTER_Y_OFFSET,
    GAME_APPLE_WIDTH * APPLE_CUT_QUARTER_SCALE,
    GAME_APPLE_HEIGHT * APPLE_CUT_QUARTER_SCALE
  );
}

void resetAppleCutting() {
  isAppleCuttingMode = false;
  appleIsCutIntoHalves = false;
  isLeftAppleHalfQuartered = false;
  isRightAppleHalfQuartered = false;
  appleCutQuarterSequence = 0;
  leftAppleCutQuarterOrder = 0;
  rightAppleCutQuarterOrder = 0;
  cursor(ARROW);
}
