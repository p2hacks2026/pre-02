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
  resetAppleRabbitMovement();
  appleIsAngry = false;
  appleColorImage = null;
  appleHasEyes = false;
  appleHasStaticEyes = false;
  appleHasCrown = false;
  appleHasSantaHat = false;
  appleHasBeard = false;
  appleHasSmile = false;
  appleIsVisible = true;
  appleIsCut = false;
  appleIsQuarter = false;
  appleQuarterReverseVisible = false;
  appleIsRabbit = false;
  appleEyeRotation = 0;
  resetAppleCutting();
  resetAppleJumpAnimation();
  resetHeartReaction();
  resetAppleRotationAnimation();
  resetAppleShakeAnimation();
  resetExplosionAnimation();
  resetAppleFlyAnimation();
  resetFallPitAnimation();
  resetVanishAnimation();
  resetWashAnimation();
  resetDoorReaction();
}

void resetGameState() {
  resetAppleDeformation();
  resetAppleClickAnimation();
  resetAppleReactionState();
  resetThreeDAppleMode();
  resetAppleMoveMode();
  resetAppleZoomMode();
  resetAppleNameMode();
  resetFallingApples();
  resetPartyMode();
  resetCommandPrompt();
  resetP2HacksThanksScreen();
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
