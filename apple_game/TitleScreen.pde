final int TITLE_FONT_SIZE = 48;
final int TITLE_APPLE_ZOOM_DURATION_MS = 750;
final int TITLE_APPLE_FALL_DURATION_MS = 900;
final float TITLE_APPLE_WIDTH = 44;
final float TITLE_APPLE_HEIGHT = 33;
final float TITLE_BGM_VOLUME_RATIO = 0.5;
final String TITLE_TEXT = "リンゴがあります";

PFont titleFont;
float titleTextX;
float titleTextBaselineY;
float titleAppleX;
float titleAppleY;
javax.sound.sampled.Clip titleBackgroundMusic;
boolean titleBackgroundMusicStarted = false;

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

  try (
    javax.sound.sampled.AudioInputStream sourceStream =
      javax.sound.sampled.AudioSystem.getAudioInputStream(
        new java.io.File(dataPath("bgm/apple_BGM.wav"))
      )
  ) {
    javax.sound.sampled.AudioFormat sourceFormat = sourceStream.getFormat();
    javax.sound.sampled.AudioFormat playbackFormat =
      new javax.sound.sampled.AudioFormat(
        javax.sound.sampled.AudioFormat.Encoding.PCM_SIGNED,
        sourceFormat.getSampleRate(),
        16,
        sourceFormat.getChannels(),
        sourceFormat.getChannels() * 2,
        sourceFormat.getSampleRate(),
        false
      );
    try (
      javax.sound.sampled.AudioInputStream playbackStream =
        javax.sound.sampled.AudioSystem.getAudioInputStream(playbackFormat, sourceStream)
    ) {
      titleBackgroundMusic = javax.sound.sampled.AudioSystem.getClip();
      titleBackgroundMusic.open(playbackStream);
      javax.sound.sampled.FloatControl gainControl =
        (javax.sound.sampled.FloatControl) titleBackgroundMusic.getControl(
          javax.sound.sampled.FloatControl.Type.MASTER_GAIN
        );
      gainControl.setValue((float)(20 * java.lang.Math.log10(TITLE_BGM_VOLUME_RATIO)));
    }
  } catch (
    java.io.IOException
    | javax.sound.sampled.UnsupportedAudioFileException
    | javax.sound.sampled.LineUnavailableException exception
  ) {
    throw new RuntimeException("BGMを読み込めません: data/bgm/apple_BGM.wav", exception);
  }
}

void startTitleBackgroundMusic() {
  if (titleBackgroundMusicStarted) {
    return;
  }

  titleBackgroundMusic.loop(javax.sound.sampled.Clip.LOOP_CONTINUOUSLY);
  titleBackgroundMusicStarted = true;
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

  startTitleBackgroundMusic();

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
    startTitleBackgroundMusic();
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