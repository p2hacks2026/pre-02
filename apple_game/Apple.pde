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

void loadAppleAssets() {
  appleImage = loadRequiredImage("apple_face/normal_apple.PNG");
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

void drawApple() {
  float appleCenterX = width / 2.0;
  float appleCenterY = height / 2.0;
  PImage baseImage = appleIsBlue ? blueAppleImage : appleImage;
  image(baseImage, appleCenterX, appleCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);

  if (appleIsAngry) {
    image(angryOverlayImage, 520, 225, GAME_APPLE_WIDTH/3, GAME_APPLE_HEIGHT/3);
  }

  if (appleHasEyes) {
    image(eyeWhiteImage, appleCenterX, appleCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);

    float distanceToCursor = dist(mouseX, mouseY, appleCenterX, appleCenterY);
    float lookAmount = constrain(distanceToCursor / (min(width, height) / 2.0), 0, 1);
    float pupilOffset = 8 * lookAmount;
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
