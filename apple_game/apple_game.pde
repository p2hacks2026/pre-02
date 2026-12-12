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
  }
  drawAppleMagnifierCursor();
}

void mousePressed() {
  if (beginAppleDeformationCandidate(mouseX, mouseY)
    || isAppleDeformationInputLocked()) {
    return;
  }
  handleGameMousePressed();
}

void mouseDragged() {
  updateAppleDeformationDrag(mouseX, mouseY);
}

void mouseReleased() {
  if (finishAppleDeformationMouse(mouseX, mouseY)) {
    return;
  }
  handleGameMouseReleased();
}

void mouseWheel(processing.event.MouseEvent event) {
  handleGameMouseWheel(event);
}

void keyPressed() {
  handleGameKeyPressed();
}

void keyTyped() {
  handleGameKeyTyped();
}

void keyReleased() {
  handleGameKeyReleased();
}
