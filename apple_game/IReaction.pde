final int MAX_FALLING_APPLES = 80;
final float FALLING_APPLE_SIZE = 90;
boolean[] fallingAppleActive = new boolean[MAX_FALLING_APPLES];
float[] fallingAppleX = new float[MAX_FALLING_APPLES];
float[] fallingAppleY = new float[MAX_FALLING_APPLES];
float[] fallingAppleAngle = new float[MAX_FALLING_APPLES];
float[] fallingAppleSpeed = new float[MAX_FALLING_APPLES];
float[] fallingAppleRotationSpeed = new float[MAX_FALLING_APPLES];
int lastFallingAppleUpdateAt = 0;

void startFallingApple() {
  for (int i = 0; i < MAX_FALLING_APPLES; i++) {
    if (fallingAppleActive[i]) {
      continue;
    }

    fallingAppleActive[i] = true;
    fallingAppleX[i] = random(FALLING_APPLE_SIZE / 2, width - FALLING_APPLE_SIZE / 2);
    fallingAppleY[i] = -FALLING_APPLE_SIZE / 2;
    fallingAppleAngle[i] = random(TWO_PI);
    fallingAppleSpeed[i] = random(180, 320);
    fallingAppleRotationSpeed[i] = random(-2, 2);
    lastFallingAppleUpdateAt = millis();
    return;
  }
}

void drawFallingApples() {
  int now = millis();
  float elapsedSeconds = lastFallingAppleUpdateAt == 0
    ? 0
    : (now - lastFallingAppleUpdateAt) / 1000.0;
  lastFallingAppleUpdateAt = now;

  for (int i = 0; i < MAX_FALLING_APPLES; i++) {
    if (!fallingAppleActive[i]) {
      continue;
    }

    fallingAppleY[i] += fallingAppleSpeed[i] * elapsedSeconds;
    fallingAppleAngle[i] += fallingAppleRotationSpeed[i] * elapsedSeconds;

    if (fallingAppleY[i] - FALLING_APPLE_SIZE / 2 > height) {
      fallingAppleActive[i] = false;
      continue;
    }

    pushMatrix();
    translate(fallingAppleX[i], fallingAppleY[i]);
    rotate(fallingAppleAngle[i]);
    image(appleImage, 0, 0, FALLING_APPLE_SIZE, FALLING_APPLE_SIZE);
    popMatrix();
  }
}