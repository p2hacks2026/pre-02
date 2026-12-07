final int GAME_APPLE_WIDTH = 560;
final int GAME_APPLE_HEIGHT = 420;

void drawGameScreen() {
  updateAppleReaction();
  if (isFallPitAnimationPlaying) {
    drawFallPitAnimation();
  } else if (isVanishAnimationPlaying) {
    drawVanishAnimation();
  } else if (appleIsVisible) {
    drawApple();
  }

  if (isGameInputLocked && !isFallPitAnimationPlaying && !isVanishAnimationPlaying) {
    pushStyle();
    textAlign(CENTER, CENTER);
    textSize(24);
    fill(35);
    text("Ctrl+Rでリセット", width / 2.0, height * 0.875);
    popStyle();
  }
}
