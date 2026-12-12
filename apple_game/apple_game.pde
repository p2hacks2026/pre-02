public void settings() {
  size(GAME_WIDTH, GAME_HEIGHT);
  smooth();
}

void setup() {
  resetApplePosition();
  loadAppleAssets();
  loadAppleReactionAssets();
  loadAppleFlyAssets();
  loadAppleClickAnimationAssets();
  setupTitleScreen();
}

void draw() {
  useGameLogicalViewport();
  if (isGameFullscreen) {
    background(0);
    translate(gameFullscreenOffsetX, gameFullscreenOffsetY);
    pushStyle();
    rectMode(CORNER);
    noStroke();
    fill(255);
    rect(0, 0, GAME_WIDTH, GAME_HEIGHT);
    popStyle();
  } else {
    background(255);
  }
  imageMode(CENTER);

  if (screenState == TITLE_SCREEN) {
    drawTitleScreen();
  } else if (screenState == TITLE_APPLE_ZOOM) {
    drawTitleAppleZoom();
  } else if (screenState == TITLE_APPLE_FALL) {
    drawTitleAppleFall();
  } else if (screenState == GAME_SCREEN) {
    drawGameScreen();
    if (isPauseButtonAvailable()) {
      drawPauseButton();
    }
  }
  if (isPauseMenuOpen) {
    drawPauseMenu();
  }
  drawAppleMagnifierCursor();
  drawFullscreenBlackBars();
}

void mousePressed() {
  useGameLogicalViewport();
  if (isGameFullscreen
    && !isInsideGameViewport(gameMouseX(), gameMouseY())
    && !isAppleMinigameActive()) {
    return;
  }
  if (isPauseMenuOpen) {
    handlePauseMenuMousePressed(gameMouseX(), gameMouseY());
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
    handlePauseMenuMouseDragged(gameMouseX());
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
  if (isPauseMenuOpen) {
    return;
  }
  handleGameKeyPressed();
}

void keyTyped() {
  useGameLogicalViewport();
  if (isPauseMenuOpen) {
    return;
  }
  handleGameKeyTyped();
}

void keyReleased() {
  if (keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_F4) {
    isFullscreenShortcutDown = false;
  }
  useGameLogicalViewport();
  if (isPauseMenuOpen) {
    handlePauseMenuKeyReleased();
    return;
  }
  handleGameKeyReleased();
}
