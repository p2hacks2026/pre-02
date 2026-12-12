public void settings() {
  size(GAME_WIDTH, GAME_HEIGHT);
  smooth();
}

void setup() {
  resetApplePosition();
  loadAppleAssets();
  setupAppleCatalog();
  loadAppleReactionAssets();
  loadAppleFlyAssets();
  loadAppleClickAnimationAssets();
  setupTitleScreen();
}

void draw() {
  background(255);
  imageMode(CENTER);

  if (isGameScreenFrozen && frozenGameFrame != null) {
    image(frozenGameFrame, width / 2.0, height / 2.0);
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
      frozenGameFrame = get();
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
}

void mousePressed() {
  if (isPauseMenuOpen) {
    handlePauseMenuMousePressed(mouseX, mouseY);
    return;
  }
  if (isGameScreenFrozen) {
    if (isPauseButtonAvailable() && isPauseButtonHit(mouseX, mouseY)) {
      openPauseMenu();
    }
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
    handlePauseMenuMouseDragged(mouseX, mouseY);
    return;
  }
  if (isGameScreenFrozen) {
    return;
  }
  updateAppleDeformationDrag(mouseX, mouseY);
}

void mouseReleased() {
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
  if (finishAppleDeformationMouse(mouseX, mouseY)) {
    return;
  }
  handleGameMouseReleased();
}

void mouseWheel(processing.event.MouseEvent event) {
  if (isPauseMenuOpen) {
    if (isPauseAchievementsOpen) {
      handleAppleCatalogMouseWheel(mouseX, mouseY, event.getCount());
    }
    return;
  }
  if (isGameScreenFrozen) {
    return;
  }
  handleGameMouseWheel(event);
}

void keyPressed() {
  if (handleGameShortcutKeyPressed()) {
    return;
  }
  if (isPauseMenuOpen || isGameScreenFrozen) {
    return;
  }
  handleGameKeyPressed();
}

void keyTyped() {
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
