final int TITLE_SCREEN = 0;
final int TITLE_APPLE_ZOOM = 1;
final int TITLE_APPLE_FALL = 2;
final int GAME_SCREEN = 3;

int screenState = TITLE_SCREEN;
int startAnimationStartedAt = 0;
boolean isGameInputLocked = false;

boolean beginGameAction() {
  if (screenState != GAME_SCREEN || isGameInputLocked) {
    return false;
  }

  isGameInputLocked = true;
  return true;
}

void resetAppleReactionState() {
  appleIsAngry = false;
  appleIsBlue = false;
  appleHasEyes = false;
  appleIsVisible = true;
  appleEyeRotation = 0;
  fallPitFrameIndex = 0;
  lastFallPitFrameTime = 0;
  isFallPitAnimationPlaying = false;
  vanishFrameIndex = 0;
  lastVanishFrameTime = 0;
  isVanishAnimationPlaying = false;
  doorReactionStage = DOOR_REACTION_NONE;
  doorReactionFrameIndex = 0;
  lastDoorReactionFrameTime = 0;
  doorReactionStageStartedAt = 0;
}

void resetGameState() {
  resetAppleReactionState();
  isGameInputLocked = false;
}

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
