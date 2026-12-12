PImage appleImage;
PImage realAppleImage;
PImage halfAppleImage;
PImage quarterAppleImage;
PImage quarterAppleReverseImage;
PImage rabbitAppleImage;
PImage blueAppleImage;
PImage greenAppleImage;
PImage pixelAppleImage;
PImage yellowAppleImage;
final String[] commandAppleColorNames = {
  "black",
  "orange",
  "pink",
  "purple",
  "sky",
  "white",
  "yellow_green"
};
PImage[] commandAppleColorImages = new PImage[commandAppleColorNames.length];
PImage angryOverlayImage;
PImage crownOverlayImage;
PImage santaHatOverlayImage;
PImage beardOverlayImage;
PImage smileOverlayImage;
PImage eyeWhiteImage;
PImage eyePupilImage;

boolean appleIsAngry = false;
boolean appleHasEyes = false;
boolean appleHasStaticEyes = false;
boolean appleHasCrown = false;
boolean appleHasSantaHat = false;
boolean appleHasBeard = false;
boolean appleHasSmile = false;
boolean appleIsVisible = true;
boolean appleIsCut = false;
boolean appleIsQuarter = false;
boolean appleQuarterReverseVisible = false;
boolean appleIsRabbit = false;
PImage appleColorImage;
float appleEyeRotation = 0;
float appleCenterX;
float appleCenterY;
float appleVisibleLeftRatio;
float appleVisibleTopRatio;
float appleVisibleRightRatio;
float appleVisibleBottomRatio;
final float APPLE_CROWN_SCALE = 0.28;
final float APPLE_CROWN_ROTATION_DEGREES = 40;
final float APPLE_CROWN_CENTER_X = 534;
final float APPLE_CROWN_CENTER_Y = 184;
final float APPLE_SANTA_HAT_SCALE = 0.5;
final float APPLE_SANTA_HAT_CENTER_X_OFFSET = 21;
final float APPLE_SANTA_HAT_CENTER_Y_OFFSET_RATIO = -0.46;
final float APPLE_BEARD_SCALE = 0.7;
final float APPLE_BEARD_VERTICAL_OFFSET_RATIO = 1.0 / 4.0;
final float APPLE_SMILE_SCALE = 1.0;
final float APPLE_SMILE_CENTER_X = 405;
final float APPLE_SMILE_CENTER_Y = 294;
final float APPLE_STATIC_EYES_VERTICAL_OFFSET = -10;
final float APPLE_RABBIT_CENTER_X_OFFSET = 20;

void loadAppleAssets() {
  appleImage = loadRequiredImage("apple_face/normal_apple.PNG");
  realAppleImage = loadRequiredImage("apple_face/real_apple.png");
  halfAppleImage = loadRequiredImage("cut_apple/half.PNG");
  quarterAppleImage = loadRequiredImage("cut_apple/quarter_apple.PNG");
  quarterAppleReverseImage = loadRequiredImage("cut_apple/quarter_apple_reverse.png");
  rabbitAppleImage = loadRequiredImage("apple_face/rabbit_apple.PNG");
  calculateAppleVisibleBounds();
  blueAppleImage = loadRequiredImage("apple_color/blue.PNG");
  greenAppleImage = loadRequiredImage("apple_color/green.PNG");
  pixelAppleImage = loadRequiredImage("apple_color/pixel_apple.PNG");
  yellowAppleImage = loadRequiredImage("apple_color/yellow.PNG");
  for (int i = 0; i < commandAppleColorNames.length; i++) {
    commandAppleColorImages[i] = loadRequiredImage(
      "apple_color/" + commandAppleColorNames[i] + ".PNG"
    );
  }
  angryOverlayImage = loadRequiredImage("apple_face/angry.PNG");
  crownOverlayImage = loadRequiredImage("apple_face/crown.PNG");
  santaHatOverlayImage = loadRequiredImage("apple_face/santa_hat.PNG");
  beardOverlayImage = loadRequiredImage("apple_face/beard.PNG");
  smileOverlayImage = loadRequiredImage("apple_face/smile.PNG");
  eyeWhiteImage = loadRequiredImage("apple_face/sirome.PNG");
  eyePupilImage = loadRequiredImage("apple_face/hitomi.PNG");
  sadAppleImage = loadSadAppleImage();
  loadAppleMovementAssets();
  loadAppleBreakAssets();
  loadAppleCuttingAssets();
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
  pushMatrix();
  translate(appleCenterX, appleCenterY);
  scale(getAppleZoomScale());
  translate(-appleCenterX, -appleCenterY);

  PImage breakImage = getAppleBreakImage();
  if (breakImage != null) {
    float breakScale = min(
      GAME_APPLE_WIDTH / (float) breakImage.width,
      GAME_APPLE_HEIGHT / (float) breakImage.height
    ) * 1.0659;
    image(
      breakImage,
      appleCenterX,
      appleCenterY,
      breakImage.width * breakScale,
      breakImage.height * breakScale
    );
    popMatrix();
    return;
  }

  if (appleIsQuarter) {
    PImage quarterImage = appleQuarterReverseVisible
      ? quarterAppleReverseImage
      : quarterAppleImage;
    image(
      quarterImage,
      appleCenterX,
      appleCenterY,
      GAME_APPLE_WIDTH * 1.32,
      GAME_APPLE_HEIGHT * 1.32
    );
  } else {
    PImage baseImage = appleIsCut
      ? halfAppleImage
      : appleIsRabbit
        ? rabbitAppleImage
        : appleColorImage == null ? appleImage : appleColorImage;
    boolean isRealApple = isRealAppleDisplayed();
    float appleScale = appleIsCut ? 1.32 : isRealApple ? 1.43 : 1.0;
    float appleOffsetX = appleIsCut
      ? 20
      : appleIsRabbit
        ? APPLE_RABBIT_CENTER_X_OFFSET
        : isRealApple ? -30 : 0;
    float appleOffsetY = appleIsCut ? 8 : isRealApple ? -30 : 0;
    if (baseImage == sadAppleImage) {
      float sadScale = min(
        GAME_APPLE_WIDTH / (float) baseImage.width,
        GAME_APPLE_HEIGHT / (float) baseImage.height
      ) * 0.9;
      image(
        baseImage,
        appleCenterX,
        appleCenterY,
        baseImage.width * sadScale,
        baseImage.height * sadScale
      );
    } else if (isAppleDeforming && baseImage == appleImage) {
      drawDeformedApple(
        baseImage,
        appleCenterX + appleOffsetX,
        appleCenterY + appleOffsetY,
        GAME_APPLE_WIDTH * appleScale,
        GAME_APPLE_HEIGHT * appleScale
      );
    } else {
      image(
        baseImage,
        appleCenterX + appleOffsetX,
        appleCenterY + appleOffsetY,
        GAME_APPLE_WIDTH * appleScale,
        GAME_APPLE_HEIGHT * appleScale
      );
    }
  }

  if (appleHasCrown) {
    pushMatrix();
    translate(APPLE_CROWN_CENTER_X, APPLE_CROWN_CENTER_Y);
    rotate(radians(APPLE_CROWN_ROTATION_DEGREES));
    image(
      crownOverlayImage,
      0,
      0,
      GAME_APPLE_WIDTH * APPLE_CROWN_SCALE,
      GAME_APPLE_HEIGHT * APPLE_CROWN_SCALE
    );
    popMatrix();
  }

  if (appleHasSantaHat) {
    image(
      santaHatOverlayImage,
      appleCenterX + APPLE_SANTA_HAT_CENTER_X_OFFSET,
      appleCenterY + GAME_APPLE_HEIGHT * APPLE_SANTA_HAT_CENTER_Y_OFFSET_RATIO + 41,
      GAME_APPLE_WIDTH * APPLE_SANTA_HAT_SCALE,
      GAME_APPLE_HEIGHT * APPLE_SANTA_HAT_SCALE
    );
  }

  if (appleHasBeard) {
    image(
      beardOverlayImage,
      appleCenterX,
      appleCenterY + height * APPLE_BEARD_VERTICAL_OFFSET_RATIO,
      GAME_APPLE_WIDTH * APPLE_BEARD_SCALE,
      GAME_APPLE_HEIGHT * APPLE_BEARD_SCALE
    );
  }

  if (appleHasSmile) {
    image(
      smileOverlayImage,
      APPLE_SMILE_CENTER_X,
      APPLE_SMILE_CENTER_Y,
      GAME_APPLE_WIDTH * APPLE_SMILE_SCALE,
      GAME_APPLE_HEIGHT * APPLE_SMILE_SCALE
    );
  }

  if (appleIsAngry) {
    image(angryOverlayImage, 520, 225, GAME_APPLE_WIDTH/3, GAME_APPLE_HEIGHT/3);
  }

  if (appleHasStaticEyes) {
    float staticEyesCenterY = appleCenterY + APPLE_STATIC_EYES_VERTICAL_OFFSET;
    image(eyeWhiteImage, appleCenterX, staticEyesCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);
    image(eyePupilImage, appleCenterX, staticEyesCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);
  }

  if (appleHasEyes) {
    image(eyeWhiteImage, appleCenterX, appleCenterY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);

    float distanceToCursor = dist(gameMouseX(), gameMouseY(), appleCenterX, appleCenterY);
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

  popMatrix();
}

boolean isRealAppleDisplayed() {
  return appleColorImage == realAppleImage
    && !appleIsCut
    && !appleIsQuarter
    && !appleIsRabbit;
}

boolean isMouseOverApple() {
  boolean isRealApple = isRealAppleDisplayed();
  float appleScale = getAppleZoomScale()
    * ((appleIsCut || appleIsQuarter) ? 1.32 : isRealApple ? 1.43 : 1);
  float appleWidth = GAME_APPLE_WIDTH * appleScale;
  float appleHeight = GAME_APPLE_HEIGHT * appleScale;
  float appleHitCenterX = appleCenterX
    + (appleIsCut ? 20 : isRealApple ? -30 : 0) * getAppleZoomScale();
  float appleHitCenterY = appleCenterY
    + (appleIsCut ? 8 : isRealApple ? -30 : 0) * getAppleZoomScale();
  return gameMouseX() >= appleHitCenterX - appleWidth / 2.0
    && gameMouseX() <= appleHitCenterX + appleWidth / 2.0
    && gameMouseY() >= appleHitCenterY - appleHeight / 2.0
    && gameMouseY() <= appleHitCenterY + appleHeight / 2.0;
}
