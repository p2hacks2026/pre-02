boolean[] gameKeysDown = new boolean[65536];

void handleGameMousePressed() {
  if (screenState == TITLE_SCREEN) {
    handleTitleScreenMousePressed();
  } else if (screenState == GAME_SCREEN && handleAppleBreakMousePressed()) {
    return;
  } else if (screenState == GAME_SCREEN && hasSpawnedFallingApple) {
    startFallingApple();
    if (isMouseOverClickReactionArea()) {
      hasClickReactionAreaBeenClicked = true;
    }
  } else if (screenState == GAME_SCREEN && isHeartReactionWaiting) {
    handleHeartReactionMousePressed();
  } else if (screenState == GAME_SCREEN && isWashWaiting) {
    handleWashAnimationMousePressed();
  } else if (screenState == GAME_SCREEN && isAppleCuttingMode) {
    handleAppleCuttingMousePressed();
  } else if (screenState == GAME_SCREEN && appleIsQuarter && isMouseOverApple()) {
    handleQuarterAppleKeyPressed();
  } else if (screenState == GAME_SCREEN && isMouseOverClickReactionArea()) {
    hasClickReactionAreaBeenClicked = true;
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
  int pressedKeyCode = keyEvent.getKeyCode();
  setGameKeyState(pressedKeyCode, true);

  if (screenState == GAME_SCREEN && isControlRPressed()) {
    resetAppleBreakReaction();
    resetGameState();
    return;
  }

  if (screenState != GAME_SCREEN) {
    return;
  }

  if (isAppleCuttingMode) {
    return;
  }

  if (appleBreakClickCount > 0) {
    resetAppleBreakReaction();
    isGameInputLocked = false;
  }

  if (hasSpawnedFallingApple && Character.toUpperCase(key) != 'I') {
    return;
  }

  if (isAppleNameMode) {
    handleAppleNameKeyPressed();
    return;
  }

  char pressedKey = Character.toUpperCase(key);
  if (isHeartReactionWaiting) {
    if (pressedKey == 'L') {
      startHeartReaction();
    }
    return;
  }

  if (pressedKey == 'I') {
    if (isAnotherGameKeyDown(pressedKeyCode)
      || isGameInputLocked
      || isAppleMoveMode
      || isAppleZoomMode
      || isAppleRabbitMoving) {
      return;
    }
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

  if (isWashWaiting) {
    if (pressedKey == 'W') {
      startWashAnimation();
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
  setGameKeyState(keyEvent.getKeyCode(), false);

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

void setGameKeyState(int keyCode, boolean isDown) {
  if (keyCode > 0 && keyCode < gameKeysDown.length) {
    gameKeysDown[keyCode] = isDown;
  }
}

boolean isAnotherGameKeyDown(int excludedKeyCode) {
  for (int keyCode = 1; keyCode < gameKeysDown.length; keyCode++) {
    if (keyCode != excludedKeyCode && gameKeysDown[keyCode]) {
      return true;
    }
  }
  return false;
}
