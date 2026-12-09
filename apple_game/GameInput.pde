void handleGameMousePressed() {
  if (screenState == TITLE_SCREEN) {
    handleTitleScreenMousePressed();
  } else if (screenState == GAME_SCREEN && appleIsRabbit) {
    beginAppleRabbitMovement();
  } else if (screenState == GAME_SCREEN && isAppleJumpWaiting) {
    handleAppleJumpMousePressed();
  } else if (screenState == GAME_SCREEN && isAppleRotationWaiting) {
    handleAppleRotationMousePressed();
  } else if (screenState == GAME_SCREEN) {
    handleAppleReactionMousePressed();
  }
}

void handleGameKeyPressed() {
  if (screenState == GAME_SCREEN && isControlRPressed()) {
    resetGameState();
    return;
  }

  if (screenState != GAME_SCREEN) {
    return;
  }

  char pressedKey = Character.toUpperCase(key);
  if (appleIsRabbit && pressedKey == 'R') {
    beginAppleRabbitMovement();
    return;
  }

  if (isAppleJumpWaiting) {
    if (pressedKey == 'J') {
      startAppleJumpAnimation();
    }
    return;
  }

  if (isAppleRotationWaiting) {
    if (pressedKey == 'T') {
      startAppleRotationAnimation();
    }
    return;
  }

  if (isDoorReactionWaiting()) {
    if (pressedKey == 'O') {
      handleDoorReactionKeyPressed();
    }
    return;
  }

  if (isAppleMoveMode) {
    setAppleMoveKeyState(key, true);
    return;
  }

  if (isGameInputLocked) {
    return;
  }

  if (pressedKey == 'M') {
    beginAppleMoveMode();
    return;
  }

  handleAppleReactionKey(key);
}

void handleGameKeyReleased() {
  if (screenState == GAME_SCREEN && isAppleMoveMode) {
    setAppleMoveKeyState(key, false);
  }
}

boolean isControlRPressed() {
  return keyEvent.isControlDown()
    && keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_R;
}
