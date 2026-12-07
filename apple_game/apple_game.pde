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
  }
}

void keyPressed() {
  if (screenState == GAME_SCREEN) {
    handleAppleReactionKey(key);
  }
}
