public void settings() {
  size(GAME_WIDTH, GAME_HEIGHT);
  smooth();
}

void setup() {
  resetApplePosition();
  loadAppleAssets();
  loadAppleReactionAssets();
  loadAppleFlyAssets();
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
  handleGameMousePressed();
}

void keyPressed() {
  handleGameKeyPressed();
}

void keyReleased() {
  handleGameKeyReleased();
}
