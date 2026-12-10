boolean isAppleJumpPlaying = false;
int appleJumpStartedAt = 0;
float appleJumpStartY;
final int APPLE_JUMP_DURATION_MS = 700;
final float APPLE_JUMP_HEIGHT = 120;

void startAppleJumpAnimation() {
  appleJumpStartY = appleCenterY;
  appleJumpStartedAt = millis();
  isAppleJumpPlaying = true;
}

void drawAppleJumpAnimation() {
  float progress = constrain(
    (millis() - appleJumpStartedAt) / (float) APPLE_JUMP_DURATION_MS,
    0,
    1
  );
  appleCenterY = appleJumpStartY - APPLE_JUMP_HEIGHT * 4 * progress * (1 - progress);
  drawApple();

  if (progress >= 1) {
    appleCenterY = appleJumpStartY;
    isAppleJumpPlaying = false;
    resetGameState();
  }
}

void resetAppleJumpAnimation() {
  if (isAppleJumpPlaying) {
    appleCenterY = appleJumpStartY;
  }
  isAppleJumpPlaying = false;
  appleJumpStartedAt = 0;
}
