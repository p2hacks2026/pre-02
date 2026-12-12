PImage appleClickLeafImage;
int appleClickAnimationFrame = -1;

final float APPLE_HITBOX_OFFSET_X = 40;
final float APPLE_HITBOX_OFFSET_Y = -130;
final float APPLE_HITBOX_SIZE = 50;
final int APPLE_CLICK_ANIMATION_FRAMES = 15;
final int APPLE_CLICK_LEAF_FRAME = 16;

void loadAppleClickAnimationAssets() {
  appleClickLeafImage = loadRequiredImage("click_annimation/leaf1.PNG");
}

void updateAppleClickAnimation() {
  if (appleClickAnimationFrame >= 0
    && appleClickAnimationFrame < APPLE_CLICK_LEAF_FRAME) {
    appleClickAnimationFrame++;
  }
}

boolean handleAppleClickAnimationMousePressed() {
  if (appleClickAnimationFrame >= 0) {
    return appleClickAnimationFrame < APPLE_CLICK_LEAF_FRAME;
  }
  if (screenState != GAME_SCREEN
    || isCommandPromptOpen
    || !isAppleInInitialState()) {
    return false;
  }

  float hitboxCenterX = width / 2.0 + APPLE_HITBOX_OFFSET_X;
  float hitboxCenterY = height / 2.0 + APPLE_HITBOX_OFFSET_Y;
  if (mouseX < hitboxCenterX - APPLE_HITBOX_SIZE / 2.0
    || mouseX > hitboxCenterX + APPLE_HITBOX_SIZE / 2.0
    || mouseY < hitboxCenterY - APPLE_HITBOX_SIZE / 2.0
    || mouseY > hitboxCenterY + APPLE_HITBOX_SIZE / 2.0) {
    return false;
  }

  appleClickAnimationFrame = 0;
  return true;
}

void drawAppleHitbox() {
  pushStyle();
  imageMode(CENTER);
  if (appleClickAnimationFrame >= APPLE_CLICK_LEAF_FRAME) {
    image(appleClickLeafImage, width / 2.0, height / 2.0);
  } else if (appleClickAnimationFrame >= 0) {
    float progress = appleClickAnimationFrame
      / (float)APPLE_CLICK_ANIMATION_FRAMES;
    float finalScale = max(
      width / (float)GAME_APPLE_WIDTH,
      height / (float)GAME_APPLE_HEIGHT
    );
    float appleScale = lerp(1, finalScale, progress);
    image(
      appleImage,
      width / 2.0,
      height / 2.0,
      GAME_APPLE_WIDTH * appleScale,
      GAME_APPLE_HEIGHT * appleScale
    );
  }

  rectMode(CENTER);
  noFill();
  stroke(255, 0, 0);
  strokeWeight(2);
  rect(
    width / 2.0 + APPLE_HITBOX_OFFSET_X,
    height / 2.0 + APPLE_HITBOX_OFFSET_Y,
    APPLE_HITBOX_SIZE,
    APPLE_HITBOX_SIZE
  );
  popStyle();
}

void resetAppleClickAnimation() {
  appleClickAnimationFrame = -1;
}
