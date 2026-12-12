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

void mouseReleased() {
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
