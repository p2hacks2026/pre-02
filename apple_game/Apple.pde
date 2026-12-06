PImage appleImage;
PImage blueAppleImage;
PImage angryOverlayImage;
PImage eyeWhiteImage;
PImage eyePupilImage;

boolean appleIsAngry = false;
boolean appleIsBlue = false;
boolean appleHasEyes = false;
float appleEyeRotation = 0;
float appleEyeCenterX;
float appleEyeCenterY;

void loadAppleAssets() {
  appleImage = loadRequiredImage("apple_face/normal_apple.PNG");
  blueAppleImage = loadRequiredImage("apple_color/blue.PNG");
  angryOverlayImage = loadRequiredImage("apple_face/angry.PNG");
  eyeWhiteImage = loadRequiredImage("apple_face/sirome.PNG");
  eyePupilImage = loadRequiredImage("apple_face/hitomi.PNG");
  calculateAppleEyeCenter();
}

PImage loadRequiredImage(String assetPath) {
  PImage loadedImage = loadImage(assetPath);
  if (loadedImage == null) {
    throw new RuntimeException("画像を読み込めません: data/" + assetPath);
  }
  return loadedImage;
}

void calculateAppleEyeCenter() {
  PImage[] eyeLayers = {eyeWhiteImage, eyePupilImage};
  float totalAlpha = 0;
  float weightedX = 0;
  float weightedY = 0;

  for (int layerIndex = 0; layerIndex < eyeLayers.length; layerIndex++) {
    PImage eyeLayer = eyeLayers[layerIndex];
    eyeLayer.loadPixels();
    for (int y = 0; y < eyeLayer.height; y++) {
      for (int x = 0; x < eyeLayer.width; x++) {
        float pixelAlpha = alpha(eyeLayer.pixels[y * eyeLayer.width + x]) / 255.0;
        if (pixelAlpha > 0) {
          totalAlpha += pixelAlpha;
          weightedX += (x + 0.5) * pixelAlpha;
          weightedY += (y + 0.5) * pixelAlpha;
        }
      }
    }
  }

  if (totalAlpha == 0) {
    throw new RuntimeException("目の画像に表示可能な画素がありません");
  }

  appleEyeCenterX = weightedX / totalAlpha;
  appleEyeCenterY = weightedY / totalAlpha;
}

void drawApple() {
  float appleCenterX = width / 2.0;
  float appleCenterY = height / 2.0;
  PImage baseImage = appleIsBlue ? blueAppleImage : appleImage;
  image(baseImage, appleCenterX, appleCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);

  if (appleIsAngry) {
    image(angryOverlayImage, appleCenterX, appleCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);
  }

  if (appleHasEyes) {
    float eyeCenterX = appleCenterX
      + (appleEyeCenterX - appleImage.width / 2.0) * GAME_APPLE_WIDTH / appleImage.width;
    float eyeCenterY = appleCenterY
      + (appleEyeCenterY - appleImage.height / 2.0) * GAME_APPLE_HEIGHT / appleImage.height;

    pushMatrix();
    translate(eyeCenterX, eyeCenterY);
    rotate(appleEyeRotation);
    translate(-eyeCenterX, -eyeCenterY);
    image(eyeWhiteImage, appleCenterX, appleCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);
    image(eyePupilImage, appleCenterX, appleCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);
    popMatrix();
  }
}
