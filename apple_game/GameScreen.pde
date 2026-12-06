final int GAME_APPLE_WIDTH = 560;
final int GAME_APPLE_HEIGHT = 420;

void drawGameScreen() {
  updateAppleReaction();
  if (isFallPitAnimationPlaying) {
    drawFallPitAnimation();
  } else {
    drawApple();
  }
}
