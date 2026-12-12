boolean[] gameKeysDown = new boolean[65536];

void handleGameMousePressed() {
  handleGameMousePressedAt(mouseX, mouseY);
}

void handleGameMousePressedAt(float pressX, float pressY) {
  if (isAppleDeformationInputLocked()) {
    return;
  }

  if (handleAppleClickAnimationMousePressed(pressX, pressY)) {
    return;
  } else if (screenState == TITLE_SCREEN) {
    handleTitleScreenMousePressed();
  } else if (screenState == GAME_SCREEN && isCommandPromptOpen) {
    return;
  } else if (screenState == GAME_SCREEN && isExplosionAnimationPlaying) {
    return;
  } else if (screenState == GAME_SCREEN && isAppleSwordScene) {
    return;
  } else if (screenState == GAME_SCREEN
    && handleAppleBreakMousePressed(pressX, pressY)) {
    return;
  } else if (screenState == GAME_SCREEN && hasSpawnedFallingApple) {
    startFallingApple();
  } else if (screenState == GAME_SCREEN && isAppleCuttingMode) {
    handleAppleCuttingMousePressed();
  } else if (screenState == GAME_SCREEN && appleIsQuarter && isMouseOverApple()) {
    handleQuarterAppleKeyPressed();
  } else if (screenState == GAME_SCREEN && isAppleZoomMode) {
    handleAppleZoomMousePressed();
  } else if (screenState == GAME_SCREEN && appleIsRabbit) {
    beginAppleRabbitMovement();
  } else if (screenState == GAME_SCREEN) {
    handleAppleReactionMousePressed();
  }
}

void handleGameKeyPressed() {
  if (screenState == GAME_SCREEN && isControlRPressed()) {
    resetAppleBreakReaction();
    resetGameState();
    return;
  }

  if (isAppleDeformationInputLocked()) {
    return;
  }

  int pressedKeyCode = keyEvent.getKeyCode();
  setGameKeyState(pressedKeyCode, true);

  if (screenState == TITLE_SCREEN) {
    handleTitleScreenKeyPressed(pressedKeyCode, key);
    return;
  }

  if (screenState != GAME_SCREEN) {
    return;
  }

  if (isAppleMinigameGameOver) {
    if (Character.toUpperCase(key) == 'R') {
      restartAppleMinigame();
    }
    return;
  }

  if (isAppleClickAnimationPlaying()) {
    return;
  }

  if (isCommandPromptOpen) {
    handleCommandPromptKeyPressed(pressedKeyCode, key);
    return;
  }

  if (isExplosionAnimationPlaying) {
    return;
  }

  if ((key == '/' || pressedKeyCode == java.awt.event.KeyEvent.VK_SLASH)
    && isAppleInInitialState()) {
    startCommandPrompt();
    return;
  }

  if (isAppleCuttingMode) {
    return;
  }

  if (appleBreakStage > 0) {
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

  if (isDoorReactionWaiting()) {
    if (pressedKey == 'O') {
      handleDoorReactionKeyPressed();
    }
    return;
  }

  if (isAppleMoveMode) {
    if (isAppleSwordScene
      && pressedKeyCode == java.awt.event.KeyEvent.VK_SPACE) {
      if (!isSecretSwordSwingKeyDown) {
        beginSecretSwordSwing();
      }
      isSecretSwordSwingKeyDown = true;
      return;
    }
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
  if (isAppleDeformationInputLocked()) {
    return;
  }

  if (screenState == GAME_SCREEN && isAppleClickAnimationPlaying()) {
    return;
  }

  if (screenState == GAME_SCREEN && isCommandPromptOpen) {
    handleCommandPromptKeyTyped();
    return;
  }

  if (screenState == GAME_SCREEN && isExplosionAnimationPlaying) {
    return;
  }

  if (screenState == GAME_SCREEN
    && key == '/'
    && isAppleInInitialState()) {
    startCommandPrompt();
    suppressNextCommandSlashTyped = false;
    return;
  }

  if (hasSpawnedFallingApple) {
    return;
  }
  handleAppleNameKeyTyped();
}

boolean isAppleInInitialState() {
  return appleIsVisible
    && appleCenterX == width / 2.0
    && appleCenterY == height / 2.0
    && appleColorImage == null
    && !appleIsAngry
    && !appleHasEyes
    && !appleHasStaticEyes
    && !appleHasCrown
    && !appleHasSantaHat
    && !appleHasBeard
    && !appleHasSmile
    && !appleIsCut
    && !appleIsQuarter
    && !appleQuarterReverseVisible
    && !appleIsRabbit
    && !isGameInputLocked
    && appleBreakClickCount == 0
    && !isAppleCuttingMode
    && !appleIsCutIntoHalves
    && !isLeftAppleHalfQuartered
    && !isRightAppleHalfQuartered
    && !isAppleMoveMode
    && !isAppleZoomMode
    && appleZoomOffset == 0
    && !isAppleNameMode
    && !hasSpawnedFallingApple
    && !isAppleRabbitMoving
    && !isAppleJumpPlaying
    && !isHeartReactionPlaying
    && !isAppleRotationPlaying
    && !isAppleShakePlaying
    && !isExplosionAnimationPlaying
    && !isExplosionCommandComplete
    && !isAppleFlyAnimationPlaying
    && !isAppleFlyAnimationComplete
    && !isFallPitAnimationPlaying
    && !isVanishAnimationPlaying
    && !isWashAnimationPlaying
    && doorReactionStage == DOOR_REACTION_NONE;
}

void handleGameKeyReleased() {
  setGameKeyState(keyEvent.getKeyCode(), false);
  if (isAppleDeformationInputLocked()) {
    return;
  }
  if (screenState == GAME_SCREEN && isAppleClickAnimationPlaying()) {
    return;
  }
  if (keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_SPACE) {
    isSecretSwordSwingKeyDown = false;
  }

  if (isCommandPromptOpen) {
    return;
  }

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
  if (isAppleDeformationInputLocked()) {
    return;
  }
  if (isAppleClickAnimationPlaying()) {
    return;
  }
  handleAppleZoomMouseReleased();
}

void handleGameMouseWheel(processing.event.MouseEvent event) {
  if (isAppleDeformationInputLocked()
    || isCommandPromptOpen
    || isAppleClickAnimationPlaying()) {
    return;
  }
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
