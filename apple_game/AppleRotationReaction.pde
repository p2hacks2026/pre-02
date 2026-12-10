boolean isAppleRotationPlaying = false;
int appleRotationStartedAt = 0;
final int APPLE_ROTATION_DURATION_MS = 700;

void startAppleRotationAnimation() {
  appleRotationStartedAt = millis();
  isAppleRotationPlaying = true;
}

void drawAppleRotationAnimation() {
  float progress = constrain(
    (millis() - appleRotationStartedAt) / (float) APPLE_ROTATION_DURATION_MS,
    0,
    1
  );
  pushMatrix();
  translate(appleCenterX, appleCenterY);
  rotate(TWO_PI * progress);
  translate(-appleCenterX, -appleCenterY);
  drawApple();
  popMatrix();

  if (progress >= 1) {
    isAppleRotationPlaying = false;
    resetGameState();
  }
}

void resetAppleRotationAnimation() {
  isAppleRotationPlaying = false;
  appleRotationStartedAt = 0;
}
