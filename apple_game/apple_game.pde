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
  background(255);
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
}

void mousePressed() {
  if (isPauseMenuOpen) {
    handlePauseMenuMousePressed(mouseX, mouseY);
    return;
  }
  if (isPauseButtonAvailable() && isPauseButtonHit(mouseX, mouseY)) {
    openPauseMenu();
    return;
  }
  if (beginAppleDeformationCandidate(mouseX, mouseY)
    || isAppleDeformationInputLocked()) {
    return;
  }
  handleGameMousePressed();
}

void mouseDragged() {
  if (isPauseMenuOpen) {
    handlePauseMenuMouseDragged(mouseX);
    return;
  }
  updateAppleDeformationDrag(mouseX, mouseY);
}

void mouseReleased() {
  if (isPauseMenuOpen) {
    handlePauseMenuMouseReleased();
    return;
  }
  if (isPauseMenuReleasePending) {
    isPauseMenuReleasePending = false;
    return;
  }
  if (finishAppleDeformationMouse(mouseX, mouseY)) {
    return;
  }
  handleGameMouseReleased();
}

void mouseWheel(processing.event.MouseEvent event) {
  if (isPauseMenuOpen) {
    return;
  }
  handleGameMouseWheel(event);
}

void keyPressed() {
  if (isPauseMenuOpen) {
    return;
  }
  handleGameKeyPressed();
}

void keyTyped() {
  if (isPauseMenuOpen) {
    return;
  }
  handleGameKeyTyped();
}

void keyReleased() {
  if (isPauseMenuOpen) {
    handlePauseMenuKeyReleased();
    return;
  }
  handleGameKeyReleased();
}
