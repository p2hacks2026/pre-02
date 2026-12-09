void handleGameMousePressed() {
  if (screenState == TITLE_SCREEN) {
    handleTitleScreenMousePressed();
  } else if (screenState == GAME_SCREEN && hasSpawnedFallingApple) {
    startFallingApple();
  } else if (screenState == GAME_SCREEN && appleIsQuarter && !appleQuarterReverseVisible) {
    appleQuarterReverseVisible = true;
  } else if (screenState == GAME_SCREEN && isAppleZoomMode) {
    handleAppleZoomMousePressed();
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

  if (hasSpawnedFallingApple && Character.toUpperCase(key) != 'I') {
    return;
  }

  if (isAppleNameMode) {
    handleAppleNameKeyPressed();
    return;
  }

  char pressedKey = Character.toUpperCase(key);
  if (pressedKey == 'I') {
    startFallingApple();
    return;
  }

  if (appleIsRabbit && pressedKey == 'R') {
    beginAppleRabbitMovement();
    return;
  }

  if (pressedKey == 'Z') {
    toggleAppleZoomMode();
    return;
  }

  if (pressedKey == 'N') {
    toggleAppleNameMode();
    return;
  }

  if (isAppleZoomMode) {
    handleAppleZoomKeyPressed(key);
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

  if (isFallPitWaiting) {
    if (pressedKey == 'D') {
      startFallPitAnimation();
    }
    return;
  }

  if (isAppleMoveMode) {
    setAppleMoveKeyState(key, true);
    return;
  }

  if (pressedKey == 'Q') {
    handleQuarterAppleKeyPressed();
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

void handleGameKeyTyped() {
  if (hasSpawnedFallingApple) {
    return;
  }
  handleAppleNameKeyTyped();
}

void handleGameKeyReleased() {
  if (hasSpawnedFallingApple) {
    return;
  }
  if (isAppleZoomMode) {
    handleAppleZoomKeyReleased(key);
  }
  if (screenState == GAME_SCREEN && isAppleMoveMode) {
    setAppleMoveKeyState(key, false);
  }
}

void handleGameMouseReleased() {
  handleAppleZoomMouseReleased();
}

void handleGameMouseWheel(processing.event.MouseEvent event) {
  handleAppleZoomWheel(event);
}

boolean isControlRPressed() {
  return keyEvent.isControlDown()
    && keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_R;
}
