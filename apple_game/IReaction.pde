final int MAX_FALLING_APPLES = 50;
final float FALLING_APPLE_WIDTH = 90;
final float FALLING_APPLE_HEIGHT = FALLING_APPLE_WIDTH * GAME_APPLE_HEIGHT / GAME_APPLE_WIDTH;
boolean[] fallingAppleActive = new boolean[MAX_FALLING_APPLES];
float[] fallingAppleX = new float[MAX_FALLING_APPLES];
float[] fallingAppleY = new float[MAX_FALLING_APPLES];
float[] fallingAppleAngle = new float[MAX_FALLING_APPLES];
float[] fallingAppleSpeed = new float[MAX_FALLING_APPLES];
float[] fallingAppleStartX = new float[MAX_FALLING_APPLES];
float[] fallingAppleStartY = new float[MAX_FALLING_APPLES];
float[] fallingAppleTargetX = new float[MAX_FALLING_APPLES];
float[] fallingAppleTargetY = new float[MAX_FALLING_APPLES];
float[] fallingAppleElapsed = new float[MAX_FALLING_APPLES];
PImage[] fallingAppleImages = new PImage[MAX_FALLING_APPLES];
long[] fallingAppleOrder = new long[MAX_FALLING_APPLES];
long nextFallingAppleOrder = 1;
int lastFallingAppleUpdateAt = 0;
boolean hasSpawnedFallingApple = false;

void startFallingApple() {
  appleIsVisible = false;

  int spawnIndex = -1;
  for (int i = 0; i < MAX_FALLING_APPLES; i++) {
    if (!fallingAppleActive[i]) {
      spawnIndex = i;
      break;
    }
    if (spawnIndex == -1 || fallingAppleOrder[i] < fallingAppleOrder[spawnIndex]) {
      spawnIndex = i;
    }
  }

  fallingAppleActive[spawnIndex] = true;
  fallingAppleOrder[spawnIndex] = nextFallingAppleOrder++;
  int spawnSide = int(random(4));
  if (spawnSide == 0) {
    fallingAppleStartX[spawnIndex] = random(FALLING_APPLE_WIDTH / 2, width - FALLING_APPLE_WIDTH / 2);
    fallingAppleStartY[spawnIndex] = -FALLING_APPLE_HEIGHT / 2;
  } else if (spawnSide == 1) {
    fallingAppleStartX[spawnIndex] = width + FALLING_APPLE_WIDTH / 2;
    fallingAppleStartY[spawnIndex] = random(FALLING_APPLE_HEIGHT / 2, height - FALLING_APPLE_HEIGHT / 2);
  } else if (spawnSide == 2) {
    fallingAppleStartX[spawnIndex] = random(FALLING_APPLE_WIDTH / 2, width - FALLING_APPLE_WIDTH / 2);
    fallingAppleStartY[spawnIndex] = height + FALLING_APPLE_HEIGHT / 2;
  } else {
    fallingAppleStartX[spawnIndex] = -FALLING_APPLE_WIDTH / 2;
    fallingAppleStartY[spawnIndex] = random(FALLING_APPLE_HEIGHT / 2, height - FALLING_APPLE_HEIGHT / 2);
  }
  fallingAppleTargetX[spawnIndex] = random(FALLING_APPLE_WIDTH / 2, width - FALLING_APPLE_WIDTH / 2);
  fallingAppleTargetY[spawnIndex] = random(FALLING_APPLE_HEIGHT / 2, height - FALLING_APPLE_HEIGHT / 2);
  fallingAppleX[spawnIndex] = fallingAppleStartX[spawnIndex];
  fallingAppleY[spawnIndex] = fallingAppleStartY[spawnIndex];
  fallingAppleAngle[spawnIndex] = random(TWO_PI);
  fallingAppleSpeed[spawnIndex] = random(180, 320);
  fallingAppleElapsed[spawnIndex] = 0;

  if (random(20) < 1) {
    PImage[] colorAppleImages = {blueAppleImage, greenAppleImage, yellowAppleImage};
    fallingAppleImages[spawnIndex] = colorAppleImages[int(random(colorAppleImages.length))];
  } else {
    fallingAppleImages[spawnIndex] = appleImage;
  }

  hasSpawnedFallingApple = true;
  lastFallingAppleUpdateAt = millis();
}

void resetFallingApples() {
  for (int i = 0; i < MAX_FALLING_APPLES; i++) {
    fallingAppleActive[i] = false;
  }
  nextFallingAppleOrder = 1;
  lastFallingAppleUpdateAt = 0;
  hasSpawnedFallingApple = false;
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

    fallingAppleElapsed[i] += elapsedSeconds;
    float fallDistance = dist(
      fallingAppleStartX[i],
      fallingAppleStartY[i],
      fallingAppleTargetX[i],
      fallingAppleTargetY[i]
    );
    float fallDuration = fallDistance / fallingAppleSpeed[i];
    float progress = constrain(fallingAppleElapsed[i] / fallDuration, 0, 1);
    fallingAppleX[i] = lerp(fallingAppleStartX[i], fallingAppleTargetX[i], progress);
    fallingAppleY[i] = lerp(fallingAppleStartY[i], fallingAppleTargetY[i], progress);

    pushMatrix();
    translate(fallingAppleX[i], fallingAppleY[i]);
    rotate(fallingAppleAngle[i]);
    image(fallingAppleImages[i], 0, 0, FALLING_APPLE_WIDTH, FALLING_APPLE_HEIGHT);
    popMatrix();
  }
}