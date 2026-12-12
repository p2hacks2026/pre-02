public void settings() {
  pixelDensity(1);
  size(GAME_WINDOWED_WIDTH, GAME_WINDOWED_HEIGHT, P3D);
  smooth();
}

void setup() {
  width = GAME_WIDTH;
  height = GAME_HEIGHT;
  resetApplePosition();
  loadAppleAssets();
  setupAppleCatalog();
  loadAppleReactionAssets();
  loadAppleFlyAssets();
  loadAppleClickAnimationAssets();
  loadThreeDAppleAssets();
  setupTitleScreen();
}

void draw() {
  useGameLogicalViewport();
  if (isGameFullscreen) {
    background(0);
    translate(gameFullscreenOffsetX, gameFullscreenOffsetY);
    scale(GAME_WINDOWED_SCALE);
    pushStyle();
    rectMode(CORNER);
    noStroke();
    fill(255);
    rect(0, 0, GAME_WIDTH, GAME_HEIGHT);
    popStyle();
  } else {
    background(255);
    scale(GAME_WINDOWED_SCALE);
  }
  imageMode(CENTER);

  if (isGameScreenFrozen && frozenGameFrame != null) {
    image(
      frozenGameFrame,
      GAME_WIDTH / 2.0,
      GAME_HEIGHT / 2.0,
      GAME_WIDTH,
      GAME_HEIGHT
    );
  } else {
    if (screenState == TITLE_SCREEN) {
      drawTitleScreen();
    } else if (screenState == TITLE_APPLE_ZOOM) {
      drawTitleAppleZoom();
    } else if (screenState == TITLE_APPLE_FALL) {
      drawTitleAppleFall();
    } else if (screenState == GAME_SCREEN) {
      drawGameScreen();
    }
    if (shouldFreezeAfterFrame) {
      // Pixel reads use backing-pixel coordinates on high-density displays.
      float captureScaleX = pixelWidth / (float) g.width;
      float captureScaleY = pixelHeight / (float) g.height;
      float gameRenderScale = GAME_WINDOWED_SCALE;
      int captureX = round(
        (isGameFullscreen ? gameFullscreenOffsetX : 0) * captureScaleX
      );
      int captureY = round(
        (isGameFullscreen ? gameFullscreenOffsetY : 0) * captureScaleY
      );
      int captureWidth = round(
        GAME_WIDTH * gameRenderScale * captureScaleX
      );
      int captureHeight = round(
        GAME_HEIGHT * gameRenderScale * captureScaleY
      );
      frozenGameFrame = get(
        captureX,
        captureY,
        captureWidth,
        captureHeight
      );
      isGameScreenFrozen = true;
      shouldFreezeAfterFrame = false;
    }
  }
  if (isPauseButtonAvailable()) {
    drawPauseButton();
  }
  if (isPauseMenuOpen) {
    drawPauseMenu();
  }
  if (!isGameScreenFrozen) {
    drawAppleMagnifierCursor();
  }
  drawFullscreenBlackBars();
}

void mousePressed() {
  useGameLogicalViewport();
  if (shouldIgnoreFullscreenMousePress()) {
    return;
  }
  if (isPauseMenuOpen) {
    handlePauseMenuMousePressed(gameMouseX(), gameMouseY());
    return;
  }
  if (isGameScreenFrozen) {
    if (isPauseButtonAvailable()
      && isPauseButtonHit(gameMouseX(), gameMouseY())) {
      openPauseMenu();
    }
    return;
  }
  if (isThreeDAppleMode) {
    handleThreeDAppleMousePressed();
    return;
  }
  if (isPauseButtonAvailable() && isPauseButtonHit(gameMouseX(), gameMouseY())) {
    openPauseMenu();
    return;
  }
  if (beginAppleDeformationCandidate(gameMouseX(), gameMouseY())
    || isAppleDeformationInputLocked()) {
    return;
  }
  handleGameMousePressed();
}

void mouseDragged() {
  useGameLogicalViewport();
  if (isPauseMenuOpen) {
    handlePauseMenuMouseDragged(gameMouseX(), gameMouseY());
    return;
  }
  if (isGameScreenFrozen) {
    return;
  }
  updateAppleDeformationDrag(gameMouseX(), gameMouseY());
}

void mouseReleased() {
  useGameLogicalViewport();
  if (isPauseMenuOpen) {
    handlePauseMenuMouseReleased();
    return;
  }
  if (isGameScreenFrozen) {
    return;
  }
  if (isPauseMenuReleasePending) {
    isPauseMenuReleasePending = false;
    return;
  }
  if (finishAppleDeformationMouse(gameMouseX(), gameMouseY())) {
    return;
  }
  handleGameMouseReleased();
}

void mouseWheel(processing.event.MouseEvent event) {
  useGameLogicalViewport();
  if (isPauseMenuOpen) {
    if (isPauseAchievementsOpen) {
      handleAppleCatalogMouseWheel(
        gameMouseX(),
        gameMouseY(),
        event.getCount()
      );
    }
    return;
  }
  if (isGameScreenFrozen) {
    return;
  }
  handleGameMouseWheel(event);
}

void keyPressed() {
  useGameLogicalViewport();
  if (isControlF4Pressed()) {
    if (!isFullscreenShortcutDown) {
      isFullscreenShortcutDown = true;
      toggleGameFullscreen();
    }
    return;
  }
  if (handleGameShortcutKeyPressed()) {
    return;
  }
  if (isPauseMenuOpen) {
    if (isPauseAchievementsOpen) {
      handleAppleCatalogKeyPressed(keyEvent.getKeyCode());
    }
    return;
  }
  if (isGameScreenFrozen) {
    return;
  }
  handleGameKeyPressed();
}

void keyTyped() {
  useGameLogicalViewport();
  if (isPauseMenuOpen
    || isGameScreenFrozen
    || shouldFreezeAfterFrame
    || key == '['
    || key == ']') {
    return;
  }
  handleGameKeyTyped();
}

void keyReleased() {
  if (keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_F4) {
    isFullscreenShortcutDown = false;
  }
  useGameLogicalViewport();
  handleGameShortcutKeyReleased();
  if (isPauseMenuOpen) {
    handlePauseMenuKeyReleased();
    return;
  }
  if (isGameScreenFrozen) {
    return;
  }
  handleGameKeyReleased();
}
