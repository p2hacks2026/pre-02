import processing.sound.SoundFile;

PImage breakApple1Image;
PImage breakApple2Image;
PImage breakApple3Image;
SoundFile appleBreakSound;
int appleBreakClickCount = 0;
int appleBreakStage = 0;

void loadAppleBreakAssets() {
  breakApple1Image = loadRequiredImage("break_apple/break_apple1.PNG");
  breakApple2Image = loadRequiredImage("break_apple/break_apple2.PNG");
  breakApple3Image = loadRequiredImage("break_apple/break_apple3.png");
  appleBreakSound = new SoundFile(this, "break_apple/busyu.mp3");
  appleBreakSound.amp(gameVolume);
}

boolean handleAppleBreakMousePressed(float pressX, float pressY) {
  if (screenState != GAME_SCREEN
    || !appleIsVisible
    || isAppleCuttingMode
    || isAppleZoomMode
    || appleZoomOffset != 0
    || isGameInputLocked
    || isAnotherGameKeyDown(-1)
    || appleIsCut
    || appleIsQuarter
    || appleIsRabbit
    || appleColorImage != null
    || !isMouseOverAppleRedArea(pressX, pressY)) {
    return false;
  }

  appleBreakClickCount++;
  if (appleBreakClickCount >= 30) {
    unlockAppleCatalogEntryByScreenshotPath(
      "screenshots/mouse/click.png"
    );
  }
  appleBreakStage = min(appleBreakClickCount / 10, 3);
  if (appleBreakStage < 3) {
    appleBreakSound.play();
  } else {
    appleBreakSound.stop();
  }
  return true;
}

boolean isMouseOverAppleRedArea(float pointX, float pointY) {
  float appleScale = getAppleZoomScale();
  float imageLeft = appleCenterX - GAME_APPLE_WIDTH * appleScale / 2.0;
  float imageTop = appleCenterY - GAME_APPLE_HEIGHT * appleScale / 2.0;
  float imageX = (pointX - imageLeft) / (GAME_APPLE_WIDTH * appleScale) * appleImage.width;
  float imageY = (pointY - imageTop) / (GAME_APPLE_HEIGHT * appleScale) * appleImage.height;
  int pixelX = int(imageX);
  int pixelY = int(imageY);

  if (pixelX < 0 || pixelX >= appleImage.width || pixelY < 0 || pixelY >= appleImage.height) {
    return false;
  }

  int pixel = appleImage.pixels[pixelY * appleImage.width + pixelX];
  int alpha = (pixel >>> 24) & 0xFF;
  int red = (pixel >>> 16) & 0xFF;
  int green = (pixel >>> 8) & 0xFF;
  int blue = pixel & 0xFF;
  return alpha > 0 && red > 150 && green < 100 && blue < 100;
}

PImage getAppleBreakImage() {
  if (appleBreakStage == 1) {
    return breakApple1Image;
  }
  if (appleBreakStage == 2) {
    return breakApple2Image;
  }
  if (appleBreakStage == 3) {
    return breakApple3Image;
  }
  return null;
}

void resetAppleBreakReaction() {
  appleBreakClickCount = 0;
  appleBreakStage = 0;
}
