final float PAUSE_BUTTON_X = 14;
final float PAUSE_BUTTON_Y = 14;
final float PAUSE_BUTTON_SIZE = 42;
final float PAUSE_PANEL_WIDTH = 560;
final float PAUSE_PANEL_HEIGHT = 400;
final float PAUSE_VOLUME_START_X = 175;
final float PAUSE_VOLUME_END_X = 625;
final float PAUSE_VOLUME_Y = 251;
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
    && isAppleInInitialState()
    && !isAppleDeformationInputLocked();
}

void openPauseMenu() {
  if (isPauseMenuOpen || screenState != GAME_SCREEN) {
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
  text("PAUSE", panelLeft + 42, panelTop + 48);

  drawPauseCloseButton(panelLeft, panelTop);
  if (isPauseAchievementsOpen) {
    drawPauseAchievementsPlaceholder(panelLeft, panelTop);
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
  float sectionY = panelTop + 112;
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
    PAUSE_VOLUME_Y,
    trackWidth,
    8,
    4
  );
  fill(170, 83, 75);
  rect(
    (PAUSE_VOLUME_START_X + knobX) / 2.0,
    PAUSE_VOLUME_Y,
    knobX - PAUSE_VOLUME_START_X,
    8,
    4
  );
  stroke(130, 75, 68);
  strokeWeight(1.5);
  fill(255);
  ellipse(knobX, PAUSE_VOLUME_Y, 24, 24);
  popStyle();
}

void drawPauseFullscreenToggle(float panelLeft, float panelTop) {
  float buttonX = panelLeft + 58;
  float buttonY = panelTop + 167;
  float buttonWidth = PAUSE_PANEL_WIDTH - 116;
  float switchWidth = 42;
  float switchHeight = 22;
  float switchX = buttonX + buttonWidth - switchWidth - 14;
  float switchY = buttonY + 6;

  pushStyle();
  rectMode(CORNER);
  fill(255);
  stroke(205);
  strokeWeight(1);
  rect(buttonX, buttonY, buttonWidth, 34, 8);

  fill(55);
  textAlign(LEFT, CENTER);
  textSize(16);
  text("全画面表示", buttonX + 16, buttonY + 17);
  textAlign(RIGHT, CENTER);
  fill(110);
  text(isGameFullscreen ? "オン" : "ウィンドウ", switchX - 10, buttonY + 17);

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
  float buttonY = panelTop + 205;
  float buttonWidth = PAUSE_PANEL_WIDTH - 116;
  pushStyle();
  rectMode(CORNER);
  fill(255);
  stroke(205);
  strokeWeight(1);
  rect(buttonX, buttonY, buttonWidth, 56, 8);
  textAlign(CENTER, CENTER);
  fill(55);
  textSize(19);
  text("タイトルへ戻る", width / 2.0, buttonY + 28);
  popStyle();
}

void drawPauseAchievementsItem(float panelLeft, float panelTop) {
  float itemX = panelLeft + 58;
  float itemY = panelTop + 278;
  float itemWidth = PAUSE_PANEL_WIDTH - 116;
  pushStyle();
  rectMode(CORNER);
  fill(255);
  stroke(220);
  strokeWeight(1);
  rect(itemX, itemY, itemWidth, 78, 8);
  textAlign(CENTER, CENTER);
  noStroke();
  fill(55);
  textSize(18);
  text("実績  /  ACHIEVEMENTS", width / 2.0, itemY + 27);
  fill(135);
  textSize(14);
  text("クリックして詳細を見る", width / 2.0, itemY + 54);
  popStyle();
}

void drawPauseAchievementsPlaceholder(float panelLeft, float panelTop) {
  pushStyle();
  textAlign(CENTER, CENTER);
  fill(55);
  textSize(20);
  text("実績  /  ACHIEVEMENTS", width / 2.0, panelTop + 158);
  fill(125);
  textSize(18);
  text("COMING SOON", width / 2.0, panelTop + 215);
  float buttonY = panelTop + 278;
  rectMode(CORNER);
  fill(255);
  stroke(205);
  strokeWeight(1);
  rect(panelLeft + 58, buttonY, PAUSE_PANEL_WIDTH - 116, 56, 8);
  fill(55);
  textSize(17);
  text("戻る", width / 2.0, buttonY + 28);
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
    closePauseMenu();
    return;
  }

  if (isPauseAchievementsOpen) {
    float backY = panelTop + 278;
    if (pointX >= panelLeft + 58
      && pointX <= panelLeft + PAUSE_PANEL_WIDTH - 58
      && pointY >= backY
      && pointY <= backY + 56) {
      isPauseAchievementsOpen = false;
    }
    return;
  }

  float fullscreenToggleX = panelLeft + 58;
  float fullscreenToggleY = panelTop + 167;
  if (pointX >= fullscreenToggleX
    && pointX <= fullscreenToggleX + PAUSE_PANEL_WIDTH - 116
    && pointY >= fullscreenToggleY
    && pointY <= fullscreenToggleY + 34) {
    toggleGameFullscreen();
    return;
  }

  float titleButtonX = panelLeft + 58;
  float titleButtonY = panelTop + 205;
  if (pointX >= titleButtonX
    && pointX <= titleButtonX + PAUSE_PANEL_WIDTH - 116
    && pointY >= titleButtonY
    && pointY <= titleButtonY + 56) {
    returnToTitleFromPause();
    return;
  }

  float achievementsY = panelTop + 278;
  if (pointX >= panelLeft + 58
    && pointX <= panelLeft + PAUSE_PANEL_WIDTH - 58
    && pointY >= achievementsY
    && pointY <= achievementsY + 78) {
    isPauseAchievementsOpen = true;
    return;
  }

  if (pointX >= PAUSE_VOLUME_START_X - 12
    && pointX <= PAUSE_VOLUME_END_X + 12
    && pointY >= PAUSE_VOLUME_Y - 18
    && pointY <= PAUSE_VOLUME_Y + 18) {
    isPauseVolumeDragging = true;
    updatePauseVolumeFromMouse(pointX);
  }
}

void handlePauseMenuMouseDragged(float pointX) {
  if (isPauseVolumeDragging) {
    updatePauseVolumeFromMouse(pointX);
  }
}

void handlePauseMenuMouseReleased() {
  isPauseVolumeDragging = false;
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
}

void handlePauseMenuKeyReleased() {
  setGameKeyState(keyEvent.getKeyCode(), false);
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
}

void returnToTitleFromPause() {
  closePauseMenu();
  resetAppleBreakReaction();
  resetGameState();
  resetApplePosition();
  screenState = TITLE_SCREEN;
  stopTitleBackgroundMusic();
}