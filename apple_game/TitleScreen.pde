final int TITLE_FONT_SIZE = 48;
final int TITLE_APPLE_ZOOM_DURATION_MS = 750;
final int TITLE_APPLE_FALL_DURATION_MS = 900;
final float TITLE_APPLE_WIDTH = 44;
final float TITLE_APPLE_HEIGHT = 33;
final String TITLE_TEXT = "リンゴがあります";

PFont titleFont;
float titleTextX;
float titleTextBaselineY;
float titleAppleX;
float titleAppleY;

void setupTitleScreen() {
  titleFont = createFont("SansSerif", TITLE_FONT_SIZE, true);
  textFont(titleFont);
  textSize(TITLE_FONT_SIZE);
  textAlign(LEFT, BASELINE);
  float titleTextWidth = textWidth(TITLE_TEXT);
  titleTextX = (width - titleTextWidth - TITLE_APPLE_WIDTH) / 2;
  titleTextBaselineY = (height - textAscent() - textDescent()) / 2 + textAscent();
  titleAppleX = 580;
  titleAppleY = 310;
}

void drawTitleScreen() {
  drawTitleText(255);
  image(appleImage, titleAppleX, titleAppleY, TITLE_APPLE_WIDTH, TITLE_APPLE_HEIGHT);
}

void drawTitleText(float alpha) {
  fill(35, alpha);
  textFont(titleFont);
  textSize(TITLE_FONT_SIZE);
  textAlign(LEFT, BASELINE);
  text(TITLE_TEXT, titleTextX, titleTextBaselineY);
}

void handleTitleScreenMousePressed() {
  if (screenState != TITLE_SCREEN) {
    return;
  }

  float titleAppleHitRadius = TITLE_APPLE_WIDTH * 0.35;
  if (dist(mouseX, mouseY, titleAppleX, titleAppleY) <= titleAppleHitRadius) {
    beginTitleAppleZoom();
  } else {
    beginTitleAppleFall();
  }
}

void handleTitleScreenKeyPressed(int pressedKeyCode, char pressedKey) {
  if (pressedKeyCode == java.awt.event.KeyEvent.VK_SPACE
    || pressedKeyCode == java.awt.event.KeyEvent.VK_ENTER
    || pressedKey == ENTER
    || pressedKey == RETURN) {
    beginTitleAppleFall();
  }
}

void drawTitleAppleZoom() {
  float progress = constrain((millis() - startAnimationStartedAt) / (float)TITLE_APPLE_ZOOM_DURATION_MS, 0, 1);
  float easedProgress = 1 - pow(1 - progress, 3);

  drawTitleText(255 * (1 - easedProgress));
  image(
    appleImage,
    lerp(titleAppleX, width / 2.0, easedProgress),
    lerp(titleAppleY, height / 2.0, easedProgress),
    lerp(TITLE_APPLE_WIDTH, GAME_APPLE_WIDTH, easedProgress),
    lerp(TITLE_APPLE_HEIGHT, GAME_APPLE_HEIGHT, easedProgress)
  );

  if (progress >= 1) {
    finishTitleAnimation();
  }
}


void drawTitleAppleFall() {
  float progress = constrain((millis() - startAnimationStartedAt) / (float)TITLE_APPLE_FALL_DURATION_MS, 0, 1);
  float easedProgress = progress * progress;
  float startY = -GAME_APPLE_HEIGHT / 2.0;
  float appleY = lerp(startY, height / 2.0, easedProgress);

  image(appleImage, width / 2.0, appleY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);

  if (progress >= 1) {
    finishTitleAnimation();
  }
}