PImage appleImage;
PImage[] fallPitFrames = new PImage[19];
int fallPitFrameIndex = 0;
int lastFallPitFrameTime = 0;
boolean isFallPitAnimationPlaying = false;
final int FALL_PIT_FRAME_DURATION_MS = 80;

final int TITLE_SCREEN = 0;
final int TITLE_APPLE_ZOOM = 1;
final int TITLE_APPLE_FALL = 2;
final int GAME_SCREEN = 3;
final int TITLE_FONT_SIZE = 48;
final int TITLE_APPLE_ZOOM_DURATION_MS = 750;
final int TITLE_APPLE_FALL_DURATION_MS = 900;
final int GAME_APPLE_WIDTH = 560;
final int GAME_APPLE_HEIGHT = 420;
final float TITLE_APPLE_WIDTH = 44;
final float TITLE_APPLE_HEIGHT = 33;
final String TITLE_TEXT = "リンゴがあります";

PFont titleFont;
int screenState = TITLE_SCREEN;
int startAnimationStartedAt = 0;
float titleTextX;
float titleTextBaselineY;
float titleAppleX;
float titleAppleY;

void setup() {
  size(800, 600);
  smooth();
  appleImage = loadImage("apple_face/normal_apple.PNG");
  if (appleImage == null) {
    throw new RuntimeException("画像を読み込めません: data/apple_face/normal_apple.PNG");
  }

  for (int i = 0; i < fallPitFrames.length; i++) {
    String framePath = "fall_pit_animation/pit" + (i + 1) + ".PNG";
    fallPitFrames[i] = loadImage(framePath);
    if (fallPitFrames[i] == null) {
      throw new RuntimeException("画像を読み込めません: data/" + framePath);
    }
  }

  titleFont = createFont("SansSerif", TITLE_FONT_SIZE, true);
  textFont(titleFont);
  textSize(TITLE_FONT_SIZE);
  textAlign(LEFT, BASELINE);
  float titleTextWidth = textWidth(TITLE_TEXT);
  titleTextX = (width - titleTextWidth - TITLE_APPLE_WIDTH) / 2;
  titleTextBaselineY = (height - textAscent() - textDescent()) / 2 + textAscent();
  titleAppleX = titleTextX + titleTextWidth + TITLE_APPLE_WIDTH / 2;
  titleAppleY = titleTextBaselineY - TITLE_APPLE_HEIGHT / 2;
}

void draw() {
  background(255);
  imageMode(CENTER);

  if (screenState == TITLE_SCREEN) {
    drawTitleText(255);
    image(appleImage, titleAppleX, titleAppleY, TITLE_APPLE_WIDTH, TITLE_APPLE_HEIGHT);
  } else if (screenState == TITLE_APPLE_ZOOM) {
    drawTitleAppleZoom();
  } else if (screenState == TITLE_APPLE_FALL) {
    drawTitleAppleFall();
  } else if (screenState == GAME_SCREEN) {
    drawGameScreen();
  }
}

void drawTitleText(float alpha) {
  fill(35, alpha);
  textFont(titleFont);
  textSize(TITLE_FONT_SIZE);
  textAlign(LEFT, BASELINE);
  text(TITLE_TEXT, titleTextX, titleTextBaselineY);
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
    screenState = GAME_SCREEN;
  }
}

void drawTitleAppleFall() {
  float progress = constrain((millis() - startAnimationStartedAt) / (float)TITLE_APPLE_FALL_DURATION_MS, 0, 1);
  float easedProgress = progress * progress;
  float startY = -GAME_APPLE_HEIGHT / 2.0;
  float appleY = lerp(startY, height / 2.0, easedProgress);

  image(appleImage, width / 2.0, appleY, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);

  if (progress >= 1) {
    screenState = GAME_SCREEN;
  }
}

void drawGameScreen() {
  if (isFallPitAnimationPlaying) {
    // Scale and offset the square frames to align their visible bounds with the normal apple.
    image(fallPitFrames[fallPitFrameIndex], 395, 302, 531, 531);

    if (millis() - lastFallPitFrameTime >= FALL_PIT_FRAME_DURATION_MS) {
      lastFallPitFrameTime = millis();
      fallPitFrameIndex++;
      if (fallPitFrameIndex >= fallPitFrames.length) {
        fallPitFrameIndex = 0;
        isFallPitAnimationPlaying = false;
      }
    }
  } else {
    image(appleImage, width / 2.0, height / 2.0, GAME_APPLE_WIDTH, GAME_APPLE_HEIGHT);
  }
}

void mousePressed() {
  if (screenState != TITLE_SCREEN) {
    return;
  }

  startAnimationStartedAt = millis();
  float titleAppleHitRadius = TITLE_APPLE_WIDTH * 0.35;
  if (dist(mouseX, mouseY, titleAppleX, titleAppleY) <= titleAppleHitRadius) {
    screenState = TITLE_APPLE_ZOOM;
  } else {
    screenState = TITLE_APPLE_FALL;
  }
}

void keyPressed() {
  if (screenState == GAME_SCREEN
      && (key == 'd' || key == 'D')
      && !isFallPitAnimationPlaying) {
    fallPitFrameIndex = 0;
    lastFallPitFrameTime = millis();
    isFallPitAnimationPlaying = true;
  }
}