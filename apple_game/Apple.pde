PImage appleImage;
PImage blueAppleImage;
PImage angryOverlayImage;
PImage eyeWhiteImage;
PImage eyePupilImage;

boolean appleIsAngry = false;
boolean appleIsBlue = false;
boolean appleHasEyes = false;
boolean appleIsVisible = true;
float appleEyeRotation = 0;
float appleCenterX;
float appleCenterY;
float appleVisibleLeftRatio;
float appleVisibleTopRatio;
float appleVisibleRightRatio;
float appleVisibleBottomRatio;

void loadAppleAssets() {
  appleImage = loadRequiredImage("apple_face/normal_apple.PNG");
  calculateAppleVisibleBounds();
  blueAppleImage = loadRequiredImage("apple_color/blue.PNG");
  angryOverlayImage = loadRequiredImage("apple_face/angry.PNG");
  eyeWhiteImage = loadRequiredImage("apple_face/sirome.PNG");
  eyePupilImage = loadRequiredImage("apple_face/hitomi.PNG");
}

PImage loadRequiredImage(String assetPath) {
  PImage loadedImage = loadImage(assetPath);
  if (loadedImage == null) {
    throw new RuntimeException("画像を読み込めません: data/" + assetPath);
  }
  return loadedImage;
}

void calculateAppleVisibleBounds() {
  appleImage.loadPixels();
  int minX = appleImage.width;
  int minY = appleImage.height;
  int maxX = -1;
  int maxY = -1;

  for (int y = 0; y < appleImage.height; y++) {
    for (int x = 0; x < appleImage.width; x++) {
      int pixelAlpha = (appleImage.pixels[y * appleImage.width + x] >>> 24) & 0xFF;
      if (pixelAlpha == 0) {
        continue;
      }
      minX = min(minX, x);
      minY = min(minY, y);
      maxX = max(maxX, x);
      maxY = max(maxY, y);
    }
  }

  if (maxX < minX || maxY < minY) {
    throw new IllegalStateException("リンゴ画像に表示可能な画素がありません");
  }

  appleVisibleLeftRatio = minX / (float) appleImage.width - 0.5;
  appleVisibleTopRatio = minY / (float) appleImage.height - 0.5;
  appleVisibleRightRatio = (maxX + 1) / (float) appleImage.width - 0.5;
  appleVisibleBottomRatio = (maxY + 1) / (float) appleImage.height - 0.5;
}

void resetApplePosition() {
  appleCenterX = width / 2.0;
  appleCenterY = height / 2.0;
}

void drawApple() {
  PImage baseImage = appleIsBlue ? blueAppleImage : appleImage;
  image(baseImage, appleCenterX, appleCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);

  if (appleIsAngry) {
    image(angryOverlayImage, 520, 225, GAME_APPLE_WIDTH/3, GAME_APPLE_HEIGHT/3);
  }

  if (appleHasEyes) {
    image(eyeWhiteImage, appleCenterX, appleCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);

    float distanceToCursor = dist(mouseX, mouseY, appleCenterX, appleCenterY);
    float lookAmount = constrain(distanceToCursor / (min(width, height) / 2.0), 0, 1);
    float pupilOffset = 8 * 2 * lookAmount;
    float pupilOffsetX = cos(appleEyeRotation) * pupilOffset;
    float pupilOffsetY = sin(appleEyeRotation) * pupilOffset;
    image(
      eyePupilImage,
      appleCenterX + pupilOffsetX,
      appleCenterY + pupilOffsetY,
      GAME_APPLE_WIDTH,
      GAME_APPLE_HEIGHT
    );
  }
}
