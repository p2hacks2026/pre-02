void setup() {
  size(800, 600);
  smooth();
  loadAppleAssets();
  loadAppleReactionAssets();
  setupTitleScreen();
}

void draw() {
  println(mouseX + ", " + mouseY);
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
}

void mousePressed() {
  if (screenState == TITLE_SCREEN) {
    handleTitleScreenMousePressed();
  } else if (screenState == GAME_SCREEN) {
    handleAppleReactionMousePressed();
  }
}

void keyPressed() {
  if (screenState == GAME_SCREEN && isControlRPressed()) {
    resetGameState();
    return;
  }

  if (screenState != GAME_SCREEN || isGameInputLocked) {
    return;
  }

  handleAppleReactionKey(key);
}

boolean isControlRPressed() {
  return keyEvent.isControlDown()
    && keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_R;
}
