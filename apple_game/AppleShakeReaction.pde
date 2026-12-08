boolean isAppleShakePlaying = false;
int appleShakeStartedAt = 0;
final float APPLE_SHAKE_AMPLITUDE = 5;
final float APPLE_SHAKE_FREQUENCY = 20;

void startAppleShakeAnimation() {
  appleShakeStartedAt = millis();
  isAppleShakePlaying = true;
}

void drawAppleShakeAnimation() {
  float elapsedSeconds = (millis() - appleShakeStartedAt) / 1000.0;
  float shakeAngle = elapsedSeconds * TWO_PI * APPLE_SHAKE_FREQUENCY;
  float shakeX = sin(shakeAngle) * APPLE_SHAKE_AMPLITUDE;
  float shakeY = cos(shakeAngle) * APPLE_SHAKE_AMPLITUDE;
  pushMatrix();
  translate(shakeX, shakeY);
  drawApple();
  popMatrix();
}

void resetAppleShakeAnimation() {
  isAppleShakePlaying = false;
  appleShakeStartedAt = 0;
}
