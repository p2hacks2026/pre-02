boolean isAppleRotationPlaying = false;
boolean isAppleRotationWaiting = false;
int appleRotationStartedAt = 0;
final int APPLE_ROTATION_DURATION_MS = 700;

void startAppleRotationAnimation() {
  appleRotationStartedAt = millis();
  isAppleRotationWaiting = false;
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
    isAppleRotationWaiting = true;
  }
}

void handleAppleRotationMousePressed() {
  if (isAppleRotationWaiting && isMouseOverApple()) {
    startAppleRotationAnimation();
  }
}

void resetAppleRotationAnimation() {
  isAppleRotationPlaying = false;
  isAppleRotationWaiting = false;
  appleRotationStartedAt = 0;
}
