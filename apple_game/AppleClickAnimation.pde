PImage appleClickLeafImage;
int appleClickAnimationFrame = -1;

final float APPLE_HITBOX_OFFSET_X = 40;
final float APPLE_HITBOX_OFFSET_Y = -130;
final float APPLE_HITBOX_SIZE = 50;
final int APPLE_CLICK_BOX_ANIMATION_FRAMES = 15;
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
  if (screenState != GAME_SCREEN || isCommandPromptOpen) {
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
    popStyle();
    return;
  }

  float progress = appleClickAnimationFrame < 0
    ? 0
    : appleClickAnimationFrame / (float)APPLE_CLICK_BOX_ANIMATION_FRAMES;
  float hitboxCenterX = lerp(
    width / 2.0 + APPLE_HITBOX_OFFSET_X,
    width / 2.0,
    progress
  );
  float hitboxCenterY = lerp(
    height / 2.0 + APPLE_HITBOX_OFFSET_Y,
    height / 2.0,
    progress
  );
  float hitboxSize = lerp(APPLE_HITBOX_SIZE, min(width, height), progress);

  rectMode(CENTER);
  noFill();
  stroke(255, 0, 0);
  strokeWeight(2);
  rect(hitboxCenterX, hitboxCenterY, hitboxSize, hitboxSize);
  popStyle();
}

void resetAppleClickAnimation() {
  appleClickAnimationFrame = -1;
}
