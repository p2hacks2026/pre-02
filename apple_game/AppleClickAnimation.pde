PImage[] appleClickLeafFrames = new PImage[10];
PImage[] appleClickDropFrames = new PImage[23];
PImage[] appleClickSproutFrames = new PImage[7];
PImage[] appleClickGrowFrames = new PImage[19];
PImage[] appleClickBearFrames = new PImage[12];
PImage appleMagnifierCursorImage;
int appleClickAnimationFrame = -1;
int appleLeafSequenceFrame = -1;
int appleDropSequenceFrame = -1;
int appleSproutSequenceFrame = -1;
int appleGrowSequenceFrame = -1;
int appleBearSequenceFrame = -1;
boolean isAppleMagnifierCursorActive = false;

final float APPLE_CLICK_ZOOM_PIVOT_OFFSET_X = 40;
final float APPLE_CLICK_ZOOM_PIVOT_OFFSET_Y = -130;
final float APPLE_CLICK_TARGET_SIZE = 50;
final float APPLE_MAGNIFIER_CURSOR_SIZE = 64;
final int APPLE_CLICK_ANIMATION_FRAMES = 15;
final int APPLE_CLICK_LEAF_FRAME = 16;
final int APPLE_CLICK_SEQUENCE_FRAME_DURATION = 8;
final int APPLE_DROP_SEQUENCE_FRAME_DURATION = 5;
final int APPLE_SPROUT_SEQUENCE_FRAME_DURATION = 5;
final int APPLE_GROW_SEQUENCE_FRAME_DURATION = 5;
final int APPLE_BEAR_SEQUENCE_FRAME_DURATION = 5;
final int APPLE_CLICK_SEQUENCE_LAST_FRAME =
  appleClickLeafFrames.length * APPLE_CLICK_SEQUENCE_FRAME_DURATION;
final int APPLE_DROP_SEQUENCE_LAST_FRAME =
  appleClickDropFrames.length * APPLE_DROP_SEQUENCE_FRAME_DURATION;
final int APPLE_SPROUT_SEQUENCE_LAST_FRAME =
  appleClickSproutFrames.length * APPLE_SPROUT_SEQUENCE_FRAME_DURATION;
final int APPLE_GROW_SEQUENCE_LAST_FRAME =
  appleClickGrowFrames.length * APPLE_GROW_SEQUENCE_FRAME_DURATION;
final int APPLE_BEAR_SEQUENCE_LAST_FRAME =
  appleClickBearFrames.length * APPLE_BEAR_SEQUENCE_FRAME_DURATION;

void loadAppleClickAnimationAssets() {
  for (int i = 0; i < appleClickLeafFrames.length; i++) {
    appleClickLeafFrames[i] = loadRequiredImage(
      "click_annimation/leaf" + (i + 1) + ".PNG"
    );
  }
  for (int i = 0; i < appleClickDropFrames.length; i++) {
    appleClickDropFrames[i] = loadRequiredImage(
      "click_annimation/drop" + (i + 1) + ".PNG"
    );
  }
  for (int i = 0; i < appleClickSproutFrames.length; i++) {
    appleClickSproutFrames[i] = loadRequiredImage(
      "click_annimation/sprout" + (i + 1) + ".PNG"
    );
  }
  for (int i = 0; i < appleClickGrowFrames.length; i++) {
    appleClickGrowFrames[i] = loadRequiredImage(
      "click_annimation/grow" + (i + 1) + ".PNG"
    );
  }
  for (int i = 0; i < appleClickBearFrames.length; i++) {
    appleClickBearFrames[i] = loadRequiredImage(
      "click_annimation/bear" + (i + 1) + ".PNG"
    );
  }
  appleMagnifierCursorImage = loadRequiredImage(
    "click_annimation/magnifier.PNG"
  );
}

void updateAppleClickAnimation() {
  if (appleClickAnimationFrame >= 0
    && appleClickAnimationFrame < APPLE_CLICK_LEAF_FRAME) {
    appleClickAnimationFrame++;
  }
  if (appleLeafSequenceFrame >= 0
    && appleLeafSequenceFrame < APPLE_CLICK_SEQUENCE_LAST_FRAME) {
    appleLeafSequenceFrame++;
  }
  if (appleDropSequenceFrame >= 0
    && appleDropSequenceFrame < APPLE_DROP_SEQUENCE_LAST_FRAME) {
    appleDropSequenceFrame++;
  }
  if (appleSproutSequenceFrame >= 0
    && appleSproutSequenceFrame < APPLE_SPROUT_SEQUENCE_LAST_FRAME) {
    appleSproutSequenceFrame++;
  }
  if (appleGrowSequenceFrame >= 0
    && appleGrowSequenceFrame < APPLE_GROW_SEQUENCE_LAST_FRAME) {
    appleGrowSequenceFrame++;
  }
  if (appleBearSequenceFrame >= 0) {
    appleBearSequenceFrame++;
    if (appleBearSequenceFrame > APPLE_BEAR_SEQUENCE_LAST_FRAME) {
      unlockAppleCatalogEntryByScreenshotPath(
        "screenshots/mouse/leaf.png"
      );
      resetAppleBreakReaction();
      resetGameState();
      return;
    }
  }
}

boolean isAppleClickAnimationPlaying() {
  return appleClickAnimationFrame >= 0;
}

boolean handleAppleClickAnimationMousePressed(float pressX, float pressY) {
  if (isPauseMenuOpen) {
    return true;
  }

  if (appleClickAnimationFrame >= 0) {
    if (appleClickAnimationFrame >= APPLE_CLICK_LEAF_FRAME) {
      if (isAppleClickGrow19Displayed()) {
        appleBearSequenceFrame = 0;
      } else if (isAppleClickLeaf10Displayed()
        && isMouseOverAppleClickLeaf10Target(pressX, pressY)) {
        appleDropSequenceFrame = 0;
      } else if (isAppleClickDrop23Displayed()
        && isMouseOverAppleClickDrop23Target(pressX, pressY)) {
        appleSproutSequenceFrame = 0;
      } else if (isMouseOverAppleClickSprout7Target(pressX, pressY)) {
        appleGrowSequenceFrame = 0;
      } else if (appleLeafSequenceFrame < 0) {
        appleLeafSequenceFrame = 0;
      }
    }
    return true;
  }
  if (screenState != GAME_SCREEN
    || isCommandPromptOpen) {
    return false;
  }

  if (!isMouseOverAppleClickTarget(pressX, pressY)) {
    return false;
  }

  if (appleBreakStage >= 1) {
    return true;
  }
  if (!isAppleInInitialState() && appleBreakClickCount == 0) {
    return false;
  }

  appleClickAnimationFrame = 0;
  isGameInputLocked = true;
  return true;
}

void drawAppleClickAnimation() {
  pushStyle();
  imageMode(CENTER);
  if (appleClickAnimationFrame >= APPLE_CLICK_LEAF_FRAME) {
    if (appleBearSequenceFrame >= 0) {
      int bearIndex = appleBearSequenceFrame <= 0
        ? 0
        : (appleBearSequenceFrame - 1) / APPLE_BEAR_SEQUENCE_FRAME_DURATION;
      bearIndex = min(bearIndex, appleClickBearFrames.length - 1);
      image(appleClickBearFrames[bearIndex], width / 2.0, height / 2.0);
    } else if (appleGrowSequenceFrame >= 0) {
      int growIndex = appleGrowSequenceFrame <= 0
        ? 0
        : (appleGrowSequenceFrame - 1) / APPLE_GROW_SEQUENCE_FRAME_DURATION;
      growIndex = min(growIndex, appleClickGrowFrames.length - 1);
      image(appleClickGrowFrames[growIndex], width / 2.0, height / 2.0);
    } else if (appleSproutSequenceFrame >= 0) {
      int sproutIndex = appleSproutSequenceFrame <= 0
        ? 0
        : (appleSproutSequenceFrame - 1)
          / APPLE_SPROUT_SEQUENCE_FRAME_DURATION;
      sproutIndex = min(sproutIndex, appleClickSproutFrames.length - 1);
      image(appleClickSproutFrames[sproutIndex], width / 2.0, height / 2.0);
    } else if (appleDropSequenceFrame >= 0) {
      int dropIndex = (appleDropSequenceFrame - 1)
        / APPLE_DROP_SEQUENCE_FRAME_DURATION;
      dropIndex = min(dropIndex, appleClickDropFrames.length - 1);
      float dropCenterX = width / 2.0 + (dropIndex >= 12 ? 0 : -80);
      image(appleClickDropFrames[dropIndex], dropCenterX, height / 2.0);
    } else {
      int leafIndex = appleLeafSequenceFrame <= 0
        ? 0
        : (appleLeafSequenceFrame - 1) / APPLE_CLICK_SEQUENCE_FRAME_DURATION;
      leafIndex = min(leafIndex, appleClickLeafFrames.length - 1);
      image(appleClickLeafFrames[leafIndex], width / 2.0 - 80, height / 2.0);
    }
  } else if (appleClickAnimationFrame >= 0) {
    float progress = appleClickAnimationFrame
      / (float)APPLE_CLICK_ANIMATION_FRAMES;
    float finalScale = max(
      width / (float)GAME_APPLE_WIDTH,
      height / (float)GAME_APPLE_HEIGHT
    ) * 1.5;
    float appleScale = lerp(1, finalScale, progress);
    float zoomPivotX = width / 2.0 + APPLE_CLICK_ZOOM_PIVOT_OFFSET_X;
    float zoomPivotY = height / 2.0 + APPLE_CLICK_ZOOM_PIVOT_OFFSET_Y;
    pushMatrix();
    translate(zoomPivotX, zoomPivotY);
    scale(appleScale);
    translate(-zoomPivotX, -zoomPivotY);
    image(
      appleImage,
      width / 2.0,
      height / 2.0,
      GAME_APPLE_WIDTH,
      GAME_APPLE_HEIGHT
    );
    popMatrix();
  }
  popStyle();
}

void drawAppleMagnifierCursor() {
  if (isPauseMenuOpen) {
    if (isAppleMagnifierCursorActive) {
      cursor(ARROW);
    }
    isAppleMagnifierCursorActive = false;
    return;
  }

  if (isAppleCuttingMode) {
    isAppleMagnifierCursorActive = false;
    return;
  }

  boolean shouldShowMagnifier = screenState == GAME_SCREEN
    && !isCommandPromptOpen
    && ((isAppleClickTargetAvailable() && isMouseOverAppleClickTarget())
      || isMouseOverAppleClickLeaf10Target()
      || isMouseOverAppleClickDrop23Target()
      || isMouseOverAppleClickSprout7Target());
  if (shouldShowMagnifier != isAppleMagnifierCursorActive) {
    if (shouldShowMagnifier) {
      noCursor();
    } else {
      cursor(ARROW);
    }
    isAppleMagnifierCursorActive = shouldShowMagnifier;
  }

  if (shouldShowMagnifier) {
    pushStyle();
    imageMode(CORNER);
    image(
      appleMagnifierCursorImage,
      gameMouseX() - 20,
      gameMouseY() - 20,
      APPLE_MAGNIFIER_CURSOR_SIZE,
      APPLE_MAGNIFIER_CURSOR_SIZE
    );
    popStyle();
  }
}

boolean isMouseOverAppleClickTarget() {
  return isMouseOverAppleClickTarget(gameMouseX(), gameMouseY());
}

boolean isMouseOverAppleClickTarget(float pointX, float pointY) {
  if (isPauseMenuOpen) {
    return false;
  }

  return isMouseWithinCenteredRectangle(
    pointX,
    pointY,
    width / 2.0 + APPLE_CLICK_ZOOM_PIVOT_OFFSET_X,
    height / 2.0 + APPLE_CLICK_ZOOM_PIVOT_OFFSET_Y,
    APPLE_CLICK_TARGET_SIZE,
    APPLE_CLICK_TARGET_SIZE
  );
}

boolean isAppleClickTargetAvailable() {
  return !isPauseMenuOpen
    && appleClickAnimationFrame < 0
    && appleBreakStage == 0
    && (isAppleInInitialState() || appleBreakClickCount > 0);
}

boolean isMouseOverAppleClickLeaf10Target() {
  return isMouseOverAppleClickLeaf10Target(gameMouseX(), gameMouseY());
}

boolean isMouseOverAppleClickLeaf10Target(float pointX, float pointY) {
  return !isPauseMenuOpen
    && isAppleClickLeaf10Displayed()
    && isMouseWithinCenteredRectangle(
      pointX,
      pointY,
      width / 2.0,
      height / 2.0 + 220,
      60,
      120
    );
}

boolean isMouseOverAppleClickDrop23Target() {
  return isMouseOverAppleClickDrop23Target(gameMouseX(), gameMouseY());
}

boolean isMouseOverAppleClickDrop23Target(float pointX, float pointY) {
  return !isPauseMenuOpen
    && isAppleClickDrop23Displayed()
    && isMouseWithinCenteredRectangle(
      pointX,
      pointY,
      width / 2.0 + 20,
      height / 2.0 + 220,
      120,
      60
    );
}

boolean isMouseOverAppleClickSprout7Target() {
  return isMouseOverAppleClickSprout7Target(gameMouseX(), gameMouseY());
}

boolean isMouseOverAppleClickSprout7Target(float pointX, float pointY) {
  return !isPauseMenuOpen
    && isAppleClickSprout7Displayed()
    && isMouseWithinCenteredRectangle(
      pointX,
      pointY,
      width / 2.0 + 20,
      height / 2.0 + 145,
      150,
      60
    );
}

boolean isAppleClickLeaf10Displayed() {
  return appleDropSequenceFrame < 0
    && appleClickAnimationFrame >= APPLE_CLICK_LEAF_FRAME
    && appleLeafSequenceFrame
      >= APPLE_CLICK_SEQUENCE_LAST_FRAME - APPLE_CLICK_SEQUENCE_FRAME_DURATION + 1;
}

boolean isAppleClickDrop23Displayed() {
  return appleClickAnimationFrame >= APPLE_CLICK_LEAF_FRAME
    && appleSproutSequenceFrame < 0
    && appleDropSequenceFrame
      >= APPLE_DROP_SEQUENCE_LAST_FRAME - APPLE_DROP_SEQUENCE_FRAME_DURATION + 1;
}

boolean isAppleClickSprout7Displayed() {
  return appleClickAnimationFrame >= APPLE_CLICK_LEAF_FRAME
    && appleGrowSequenceFrame < 0
    && appleSproutSequenceFrame
      >= APPLE_SPROUT_SEQUENCE_LAST_FRAME
        - APPLE_SPROUT_SEQUENCE_FRAME_DURATION + 1;
}

boolean isAppleClickGrow19Displayed() {
  return appleClickAnimationFrame >= APPLE_CLICK_LEAF_FRAME
    && appleBearSequenceFrame < 0
    && appleGrowSequenceFrame
      >= APPLE_GROW_SEQUENCE_LAST_FRAME
        - APPLE_GROW_SEQUENCE_FRAME_DURATION + 1;
}

boolean isMouseWithinCenteredRectangle(
  float pointX,
  float pointY,
  float centerX,
  float centerY,
  float rectWidth,
  float rectHeight
) {
  return abs(pointX - centerX) <= rectWidth / 2.0
    && abs(pointY - centerY) <= rectHeight / 2.0;
}

void resetAppleClickAnimation() {
  appleClickAnimationFrame = -1;
  appleLeafSequenceFrame = -1;
  appleDropSequenceFrame = -1;
  appleSproutSequenceFrame = -1;
  appleGrowSequenceFrame = -1;
  appleBearSequenceFrame = -1;
  isGameInputLocked = false;
}
