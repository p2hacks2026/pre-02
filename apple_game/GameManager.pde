final int TITLE_SCREEN = 0;
final int TITLE_APPLE_ZOOM = 1;
final int TITLE_APPLE_FALL = 2;
final int GAME_SCREEN = 3;

int screenState = TITLE_SCREEN;
int startAnimationStartedAt = 0;

void beginTitleAppleZoom() {
  startAnimationStartedAt = millis();
  screenState = TITLE_APPLE_ZOOM;
}

void beginTitleAppleFall() {
  startAnimationStartedAt = millis();
  screenState = TITLE_APPLE_FALL;
}

void finishTitleAnimation() {
  screenState = GAME_SCREEN;
}
