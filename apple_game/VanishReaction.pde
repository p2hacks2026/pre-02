PImage[] vanishFrames = new PImage[7];
int vanishFrameIndex = 0;
int lastVanishFrameTime = 0;
boolean isVanishAnimationPlaying = false;
final int VANISH_FRAME_DURATION_MS = 80;

void loadVanishAssets() {
  for (int i = 0; i < vanishFrames.length; i++) {
    String framePath = "vanish/vanish" + (i + 1) + ".PNG";
    vanishFrames[i] = loadRequiredImage(framePath);
  }
}

void startVanishAnimation() {
  appleIsVisible = true;
  vanishFrameIndex = 0;
  lastVanishFrameTime = millis();
  isVanishAnimationPlaying = true;
}

void drawVanishAnimation() {
  if (appleIsVisible) {
    drawApple();
  }
  image(
    vanishFrames[vanishFrameIndex],
    width / 2.0,
    height / 2.0,
    GAME_APPLE_WIDTH * 1.2,
    GAME_APPLE_WIDTH * 1.2
  );

  if (millis() - lastVanishFrameTime >= VANISH_FRAME_DURATION_MS) {
    lastVanishFrameTime = millis();
    if (vanishFrameIndex == vanishFrames.length - 2) {
      appleIsVisible = false;
    }

    vanishFrameIndex++;
    if (vanishFrameIndex >= vanishFrames.length) {
      vanishFrameIndex = 0;
      isVanishAnimationPlaying = false;
    }
  }
}

void resetVanishAnimation() {
  vanishFrameIndex = 0;
  lastVanishFrameTime = 0;
  isVanishAnimationPlaying = false;
}
