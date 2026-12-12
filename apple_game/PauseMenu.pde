final float PAUSE_BUTTON_X = 14;
final float PAUSE_BUTTON_Y = 14;
final float PAUSE_BUTTON_SIZE = 42;
final float PAUSE_PANEL_WIDTH = 560;
final float PAUSE_PANEL_HEIGHT = 400;
final float PAUSE_VOLUME_START_X = 175;
final float PAUSE_VOLUME_END_X = 625;
final float PAUSE_VOLUME_Y_OFFSET = 140;
final float PAUSE_DEFAULT_VOLUME = 1.0;

boolean isPauseMenuOpen = false;
boolean isPauseVolumeDragging = false;
boolean isPauseMenuReleasePending = false;
boolean isPauseAchievementsOpen = false;
float gameVolume = PAUSE_DEFAULT_VOLUME;

void drawPauseButton() {
  pushStyle();
  rectMode(CORNER);
  stroke(210);
  strokeWeight(1);
  fill(255);
  rect(
    PAUSE_BUTTON_X,
    PAUSE_BUTTON_Y,
    PAUSE_BUTTON_SIZE,
    PAUSE_BUTTON_SIZE,
    9
  );
  stroke(75);
  strokeWeight(3);
  float iconLeft = PAUSE_BUTTON_X + 13;
  float iconRight = PAUSE_BUTTON_X + PAUSE_BUTTON_SIZE - 13;
  line(iconLeft, PAUSE_BUTTON_Y + 14, iconRight, PAUSE_BUTTON_Y + 14);
  line(iconLeft, PAUSE_BUTTON_Y + 21, iconRight, PAUSE_BUTTON_Y + 21);
  line(iconLeft, PAUSE_BUTTON_Y + 28, iconRight, PAUSE_BUTTON_Y + 28);
  popStyle();
}

boolean isPauseButtonHit(float pointX, float pointY) {
  return pointX >= PAUSE_BUTTON_X
    && pointX <= PAUSE_BUTTON_X + PAUSE_BUTTON_SIZE
    && pointY >= PAUSE_BUTTON_Y
    && pointY <= PAUSE_BUTTON_Y + PAUSE_BUTTON_SIZE;
}

boolean isPauseButtonAvailable() {
  return screenState == GAME_SCREEN
    && !isCommandPromptOpen
    && (isAppleInInitialState()
      || (appleBreakClickCount > 0 && appleBreakStage == 0))
    && !isAppleDeforming;
}

void openPauseMenu() {
  if (isPauseMenuOpen || screenState != GAME_SCREEN || isCommandPromptOpen) {
    return;
  }

  releaseAppleDeformationForPause();
  isPauseMenuOpen = true;
  isPauseVolumeDragging = false;
  clearPauseInputState();
}

void drawPauseMenu() {
  if (isPauseVolumeDragging && mousePressed) {
    updatePauseVolumeFromMouse(gameMouseX());
  }

  pushStyle();
  rectMode(CORNER);
  noStroke();
  fill(30, 30, 30, 115);
  rect(0, 0, width, height);

  float panelLeft = (width - PAUSE_PANEL_WIDTH) / 2.0;
  float panelTop = (height - PAUSE_PANEL_HEIGHT) / 2.0;
  fill(255);
  stroke(215);
  strokeWeight(1.5);
  rect(panelLeft, panelTop, PAUSE_PANEL_WIDTH, PAUSE_PANEL_HEIGHT, 14);

  fill(45);
  textAlign(LEFT, CENTER);
  textSize(30);
  text(
    isPauseAchievementsOpen ? "リンゴ図鑑" : "PAUSE",
    panelLeft + 42,
    panelTop + 48
  );

  drawPauseCloseButton(panelLeft, panelTop);
  if (isPauseAchievementsOpen) {
    drawAppleCatalogScreen(panelLeft, panelTop);
  } else {
    drawPauseVolumeSection(panelLeft, panelTop);
    drawPauseFullscreenToggle(panelLeft, panelTop);
    drawPauseTitleButton(panelLeft, panelTop);
    drawPauseAchievementsItem(panelLeft, panelTop);
  }
  popStyle();
}

void drawPauseCloseButton(float panelLeft, float panelTop) {
  float buttonSize = 38;
  float buttonX = panelLeft + PAUSE_PANEL_WIDTH - buttonSize - 22;
  float buttonY = panelTop + 20;
  pushStyle();
  rectMode(CORNER);
  fill(255);
  stroke(215);
  strokeWeight(1);
  rect(buttonX, buttonY, buttonSize, buttonSize, 8);
  stroke(75);
  strokeWeight(2);
  line(buttonX + 12, buttonY + 12, buttonX + 26, buttonY + 26);
  line(buttonX + 26, buttonY + 12, buttonX + 12, buttonY + 26);
  popStyle();
}

void drawPauseVolumeSection(float panelLeft, float panelTop) {
  float sectionY = panelTop + 102;
  float volumeY = panelTop + PAUSE_VOLUME_Y_OFFSET;
  pushStyle();
  fill(55);
  textAlign(LEFT, CENTER);
  textSize(18);
  text("音量  /  VOLUME", panelLeft + 58, sectionY);
  textAlign(RIGHT, CENTER);
  fill(100);
  text(str(round(gameVolume * 100)) + "%", panelLeft + 500, sectionY);

  float trackWidth = PAUSE_VOLUME_END_X - PAUSE_VOLUME_START_X;
  float knobX = PAUSE_VOLUME_START_X + trackWidth * gameVolume;
  rectMode(CENTER);
  noStroke();
  fill(220);
  rect(
    (PAUSE_VOLUME_START_X + PAUSE_VOLUME_END_X) / 2.0,
    volumeY,
    trackWidth,
    8,
    4
  );
  fill(170, 83, 75);
  rect(
    (PAUSE_VOLUME_START_X + knobX) / 2.0,
    volumeY,
    knobX - PAUSE_VOLUME_START_X,
    8,
    4
  );
  stroke(130, 75, 68);
  strokeWeight(1.5);
  fill(255);
  ellipse(knobX, volumeY, 24, 24);
  popStyle();
}

void drawPauseFullscreenToggle(float panelLeft, float panelTop) {
  float buttonX = panelLeft + 58;
  float buttonY = panelTop + 174;
  float buttonWidth = PAUSE_PANEL_WIDTH - 116;
  float switchWidth = 42;
  float switchHeight = 22;
  float switchX = buttonX + buttonWidth - switchWidth - 14;
  float switchY = buttonY + 8;

  pushStyle();
  rectMode(CORNER);
  fill(255);
  stroke(205);
  strokeWeight(1);
  rect(buttonX, buttonY, buttonWidth, 38, 8);

  fill(55);
  textAlign(LEFT, CENTER);
  textSize(16);
  text("全画面表示", buttonX + 16, buttonY + 19);
  textAlign(RIGHT, CENTER);
  fill(110);
  text(isGameFullscreen ? "オン" : "ウィンドウ", switchX - 10, buttonY + 19);

  noStroke();
  fill(isGameFullscreen ? color(170, 83, 75) : color(190));
  rect(switchX, switchY, switchWidth, switchHeight, switchHeight / 2);
  fill(255);
  ellipse(
    isGameFullscreen ? switchX + switchWidth - 11 : switchX + 11,
    switchY + switchHeight / 2,
    16,
    16
  );
  popStyle();
}

void drawPauseTitleButton(float panelLeft, float panelTop) {
  float buttonX = panelLeft + 58;
  float buttonY = panelTop + 230;
  float buttonWidth = PAUSE_PANEL_WIDTH - 116;
  pushStyle();
  rectMode(CORNER);
  fill(255);
  stroke(205);
  strokeWeight(1);
  rect(buttonX, buttonY, buttonWidth, 52, 8);
  textAlign(CENTER, CENTER);
  fill(55);
  textSize(19);
  text("タイトルへ戻る", width / 2.0, buttonY + 26);
  popStyle();
}

void drawPauseAchievementsItem(float panelLeft, float panelTop) {
  float itemX = panelLeft + 58;
  float itemY = panelTop + 300;
  float itemWidth = PAUSE_PANEL_WIDTH - 116;
  pushStyle();
  rectMode(CORNER);
  fill(255);
  stroke(220);
  strokeWeight(1);
  rect(itemX, itemY, itemWidth, 60, 8);
  textAlign(CENTER, CENTER);
  noStroke();
  fill(55);
  textSize(18);
  text("リンゴ図鑑", width / 2.0, itemY + 30);
  popStyle();
}

void handlePauseMenuMousePressed(float pointX, float pointY) {
  isPauseMenuReleasePending = true;
  float panelLeft = (width - PAUSE_PANEL_WIDTH) / 2.0;
  float panelTop = (height - PAUSE_PANEL_HEIGHT) / 2.0;
  float closeX = panelLeft + PAUSE_PANEL_WIDTH - 60;
  float closeY = panelTop + 20;
  if (pointX >= closeX && pointX <= closeX + 38
    && pointY >= closeY && pointY <= closeY + 38) {
    if (isPauseAchievementsOpen) {
      isPauseAchievementsOpen = false;
      resetAppleCatalogKeyScrollState();
    } else {
      closePauseMenu();
    }
    return;
  }

  if (isPauseAchievementsOpen) {
    beginAppleCatalogScrollbarDrag(pointX, pointY, panelLeft, panelTop);
    return;
  }

  float fullscreenToggleX = panelLeft + 58;
  float fullscreenToggleY = panelTop + 174;
  if (pointX >= fullscreenToggleX
    && pointX <= fullscreenToggleX + PAUSE_PANEL_WIDTH - 116
    && pointY >= fullscreenToggleY
    && pointY <= fullscreenToggleY + 38) {
    toggleGameFullscreen();
    return;
  }

  float titleButtonX = panelLeft + 58;
  float titleButtonY = panelTop + 230;
  if (pointX >= titleButtonX
    && pointX <= titleButtonX + PAUSE_PANEL_WIDTH - 116
    && pointY >= titleButtonY
    && pointY <= titleButtonY + 52) {
    returnToTitleFromPause();
    return;
  }

  float achievementsY = panelTop + 300;
  if (pointX >= panelLeft + 58
    && pointX <= panelLeft + PAUSE_PANEL_WIDTH - 58
    && pointY >= achievementsY
    && pointY <= achievementsY + 60) {
    isPauseAchievementsOpen = true;
    return;
  }

  float volumeY = panelTop + PAUSE_VOLUME_Y_OFFSET;
  if (pointX >= PAUSE_VOLUME_START_X - 12
    && pointX <= PAUSE_VOLUME_END_X + 12
    && pointY >= volumeY - 18
    && pointY <= volumeY + 18) {
    isPauseVolumeDragging = true;
    updatePauseVolumeFromMouse(pointX);
  }
}

void handlePauseMenuMouseDragged(float pointX, float pointY) {
  if (isPauseAchievementsOpen && isAppleCatalogScrollbarDragging) {
    handleAppleCatalogScrollbarDrag(pointY, (height - PAUSE_PANEL_HEIGHT) / 2.0);
    return;
  }
  if (isPauseVolumeDragging) {
    updatePauseVolumeFromMouse(pointX);
  }
}

void handlePauseMenuMouseReleased() {
  isPauseVolumeDragging = false;
  if (isAppleCatalogScrollbarDragging) {
    snapAppleCatalogScrollOffsetToCard();
  }
  isAppleCatalogScrollbarDragging = false;
  isPauseMenuReleasePending = false;
}

void updatePauseVolumeFromMouse(float pointX) {
  float nextVolume = constrain(
    (pointX - PAUSE_VOLUME_START_X)
      / (PAUSE_VOLUME_END_X - PAUSE_VOLUME_START_X),
    0,
    1
  );
  if (abs(nextVolume - gameVolume) < 0.001) {
    return;
  }
  gameVolume = nextVolume;
  setGameVolume(gameVolume);
}

void setGameVolume(float volume) {
  gameVolume = constrain(volume, 0, 1);
  if (appleBreakSound != null) {
    appleBreakSound.amp(gameVolume);
  }
  if (appleMinigameDamageSound != null) {
    appleMinigameDamageSound.amp(gameVolume);
  }
  setTitleBackgroundMusicVolume(gameVolume);
}

void setTitleBackgroundMusicVolume(float volume) {
  if (titleBackgroundMusic == null) {
    return;
  }

  javax.sound.sampled.FloatControl gainControl =
    (javax.sound.sampled.FloatControl) titleBackgroundMusic.getControl(
      javax.sound.sampled.FloatControl.Type.MASTER_GAIN
    );
  float decibels = volume <= 0
    ? gainControl.getMinimum()
    : (float)(20 * java.lang.Math.log10(volume));
  gainControl.setValue(constrain(
    decibels,
    gainControl.getMinimum(),
    gainControl.getMaximum()
  ));
}

void clearPauseInputState() {
  for (int i = 0; i < gameKeysDown.length; i++) {
    gameKeysDown[i] = false;
  }
  setAppleMoveKeyState('W', false);
  setAppleMoveKeyState('A', false);
  setAppleMoveKeyState('S', false);
  setAppleMoveKeyState('D', false);
  resetAppleCatalogKeyScrollState();
}

void handlePauseMenuKeyReleased() {
  setGameKeyState(keyEvent.getKeyCode(), false);
  handleAppleCatalogKeyReleased(keyEvent.getKeyCode());
  if (isAppleMoveMode) {
    setAppleMoveKeyState(key, false);
  }
}

void closePauseMenu() {
  if (!isPauseMenuOpen) {
    return;
  }
  isPauseMenuOpen = false;
  isPauseVolumeDragging = false;
  isPauseAchievementsOpen = false;
  resetAppleCatalogKeyScrollState();
}

void returnToTitleFromPause() {
  closePauseMenu();
  resetAppleBreakReaction();
  resetGameState();
  resetApplePosition();
  screenState = TITLE_SCREEN;
  stopTitleBackgroundMusic();
}