PImage[] fallPitFrames = new PImage[19];
int fallPitFrameIndex = 0;
int lastFallPitFrameTime = 0;
boolean isFallPitAnimationPlaying = false;
boolean isFallPitWaiting = false;
final int FALL_PIT_FRAME_DURATION_MS = 80;

void loadFallPitAssets() {
  for (int i = 0; i < fallPitFrames.length; i++) {
    String framePath = "fall_pit_animation/pit" + (i + 1) + ".PNG";
    fallPitFrames[i] = loadRequiredImage(framePath);
  }
}

void startFallPitAnimation() {
  fallPitFrameIndex = 0;
  lastFallPitFrameTime = millis();
  isFallPitWaiting = false;
  isFallPitAnimationPlaying = true;
}

void drawFallPitAnimation() {
  image(fallPitFrames[fallPitFrameIndex], 395, 302, 531, 531);

  if (millis() - lastFallPitFrameTime >= FALL_PIT_FRAME_DURATION_MS) {
    lastFallPitFrameTime = millis();
    fallPitFrameIndex++;
    if (fallPitFrameIndex >= fallPitFrames.length) {
      isFallPitAnimationPlaying = false;
      isFallPitWaiting = true;
    }
  }
}

void handleFallPitMousePressed() {
  if (isFallPitWaiting && isMouseOverApple()) {
    startFallPitAnimation();
  }
}

void resetFallPitAnimation() {
  fallPitFrameIndex = 0;
  lastFallPitFrameTime = 0;
  isFallPitAnimationPlaying = false;
  isFallPitWaiting = false;
}
