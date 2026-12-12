boolean[] gameKeysDown = new boolean[65536];
boolean isGameFullscreen = false;
boolean isFullscreenShortcutDown = false;
float gameFullscreenOffsetX = 0;
float gameFullscreenOffsetY = 0;
int gameFullscreenWidth = 0;
int gameFullscreenHeight = 0;
java.awt.Rectangle gameWindowedBounds;

void handleGameMousePressed() {
  handleGameMousePressedAt(gameMouseX(), gameMouseY());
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
    if (hasAwakenedSword && mouseButton == LEFT) {
      beginSecretSwordSwing();
    }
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

boolean isControlF4Pressed() {
  return keyEvent.isControlDown()
    && keyEvent.getKeyCode() == java.awt.event.KeyEvent.VK_F4;
}

void enterGameFullscreen() {
  if (isGameFullscreen) {
    return;
  }

  java.awt.Component nativeSurface = (java.awt.Component) surface.getNative();
  java.awt.Window window = javax.swing.SwingUtilities.getWindowAncestor(nativeSurface);
  if (!(window instanceof java.awt.Frame)) {
    throw new IllegalStateException("全画面表示に切り替えるウィンドウを取得できません");
  }

  java.awt.Frame frame = (java.awt.Frame) window;
  gameWindowedBounds = frame.getBounds();
  java.awt.Rectangle screenBounds = frame.getGraphicsConfiguration().getBounds();
  gameFullscreenWidth = screenBounds.width;
  gameFullscreenHeight = screenBounds.height;
  gameFullscreenOffsetX =
    (screenBounds.width - GAME_WIDTH) / 2.0;
  gameFullscreenOffsetY =
    (screenBounds.height - GAME_HEIGHT) / 2.0;
  frame.dispose();
  frame.setUndecorated(true);
  surface.setSize(screenBounds.width, screenBounds.height);
  frame.setBounds(screenBounds);
  frame.setVisible(true);
  isGameFullscreen = true;
  useGameLogicalViewport();
}

void exitGameFullscreen() {
  if (!isGameFullscreen) {
    return;
  }

  java.awt.Component nativeSurface = (java.awt.Component) surface.getNative();
  java.awt.Window window = javax.swing.SwingUtilities.getWindowAncestor(nativeSurface);
  if (!(window instanceof java.awt.Frame)) {
    throw new IllegalStateException("全画面表示を解除するウィンドウを取得できません");
  }
  if (gameWindowedBounds == null) {
    throw new IllegalStateException("ウィンドウ表示時のサイズを復元できません");
  }

  java.awt.Frame frame = (java.awt.Frame) window;
  frame.dispose();
  frame.setUndecorated(false);
  width = gameFullscreenWidth;
  height = gameFullscreenHeight;
  surface.setSize(GAME_WIDTH, GAME_HEIGHT);
  frame.setBounds(gameWindowedBounds);
  frame.setVisible(true);

  isGameFullscreen = false;
  gameFullscreenOffsetX = 0;
  gameFullscreenOffsetY = 0;
  gameFullscreenWidth = 0;
  gameFullscreenHeight = 0;
  gameWindowedBounds = null;
}

void toggleGameFullscreen() {
  if (isGameFullscreen) {
    exitGameFullscreen();
  } else {
    enterGameFullscreen();
  }
}

void useGameLogicalViewport() {
  if (!isGameFullscreen) {
    return;
  }

  width = GAME_WIDTH;
  height = GAME_HEIGHT;
}

float gameMouseX() {
  return isGameFullscreen
    ? mouseX - gameFullscreenOffsetX
    : mouseX;
}

float gameMouseY() {
  return isGameFullscreen
    ? mouseY - gameFullscreenOffsetY
    : mouseY;
}

boolean isInsideGameViewport(float x, float y) {
  return x >= 0 && x < GAME_WIDTH && y >= 0 && y < GAME_HEIGHT;
}

boolean isAppleMinigameActive() {
  return isAppleSwordScene && hasAwakenedSword && !isAppleMinigameGameOver;
}

void drawFullscreenBlackBars() {
  if (!isGameFullscreen) {
    return;
  }

  pushMatrix();
  resetMatrix();
  pushStyle();
  rectMode(CORNER);
  noStroke();
  fill(0);

  float gameBottom = gameFullscreenOffsetY + GAME_HEIGHT;
  float visibleGameTop = max(0, gameFullscreenOffsetY);
  float visibleGameBottom = min(gameFullscreenHeight, gameBottom);
  if (gameFullscreenOffsetY > 0) {
    rect(0, 0, gameFullscreenWidth, gameFullscreenOffsetY);
  }
  if (gameBottom < gameFullscreenHeight) {
    rect(
      0,
      gameBottom,
      gameFullscreenWidth,
      gameFullscreenHeight - gameBottom
    );
  }
  if (gameFullscreenOffsetX > 0 && visibleGameBottom > visibleGameTop) {
    rect(
      0,
      visibleGameTop,
      gameFullscreenOffsetX,
      visibleGameBottom - visibleGameTop
    );
  }
  float gameRight = gameFullscreenOffsetX + GAME_WIDTH;
  if (gameRight < gameFullscreenWidth && visibleGameBottom > visibleGameTop) {
    rect(
      gameRight,
      visibleGameTop,
      gameFullscreenWidth - gameRight,
      visibleGameBottom - visibleGameTop
    );
  }

  popStyle();
  popMatrix();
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
