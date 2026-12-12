PImage[] appleClickLeafFrames = new PImage[10];
int appleClickAnimationFrame = -1;
int appleLeafSequenceFrame = -1;

final float APPLE_CLICK_ZOOM_PIVOT_OFFSET_X = 40;
final float APPLE_CLICK_ZOOM_PIVOT_OFFSET_Y = -130;
final float APPLE_CLICK_TARGET_SIZE = 50;
final int APPLE_CLICK_ANIMATION_FRAMES = 15;
final int APPLE_CLICK_LEAF_FRAME = 16;
final int APPLE_CLICK_SEQUENCE_FRAME_DURATION = 8;
final int APPLE_CLICK_SEQUENCE_LAST_FRAME =
  appleClickLeafFrames.length * APPLE_CLICK_SEQUENCE_FRAME_DURATION;

void loadAppleClickAnimationAssets() {
  for (int i = 0; i < appleClickLeafFrames.length; i++) {
    appleClickLeafFrames[i] = loadRequiredImage(
      "click_annimation/leaf" + (i + 1) + ".PNG"
    );
  }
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
}

boolean isAppleClickAnimationPlaying() {
  return appleClickAnimationFrame >= 0;
}

boolean handleAppleClickAnimationMousePressed(float pressX, float pressY) {
  if (appleClickAnimationFrame >= 0) {
    if (appleClickAnimationFrame >= APPLE_CLICK_LEAF_FRAME
      && appleLeafSequenceFrame < 0) {
      appleLeafSequenceFrame = 0;
    }
    return true;
  }
  if (screenState != GAME_SCREEN
    || isCommandPromptOpen) {
    return false;
  }

  float targetCenterX = width / 2.0 + APPLE_CLICK_ZOOM_PIVOT_OFFSET_X;
  float targetCenterY = height / 2.0 + APPLE_CLICK_ZOOM_PIVOT_OFFSET_Y;
  if (pressX < targetCenterX - APPLE_CLICK_TARGET_SIZE / 2.0
    || pressX > targetCenterX + APPLE_CLICK_TARGET_SIZE / 2.0
    || pressY < targetCenterY - APPLE_CLICK_TARGET_SIZE / 2.0
    || pressY > targetCenterY + APPLE_CLICK_TARGET_SIZE / 2.0) {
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
    int leafIndex = appleLeafSequenceFrame <= 0
      ? 0
      : (appleLeafSequenceFrame - 1) / APPLE_CLICK_SEQUENCE_FRAME_DURATION;
    leafIndex = min(leafIndex, appleClickLeafFrames.length - 1);
    image(appleClickLeafFrames[leafIndex], width / 2.0, height / 2.0);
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

void resetAppleClickAnimation() {
  appleClickAnimationFrame = -1;
  appleLeafSequenceFrame = -1;
  isGameInputLocked = false;
}
