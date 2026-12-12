boolean[] gameKeysDown = new boolean[65536];
volatile boolean isGameFullscreen = false;
volatile boolean isGameFullscreenTransitionPending = false;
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

  if (isAppleInInitialState()) {
    unlockAppleCatalogInitialKey(key);
  }

  if ((key == '/' || pressedKeyCode == java.awt.event.KeyEvent.VK_SLASH)
    && isAppleInInitialState()) {
    unlockAppleCatalogEntryByScreenshotPath("screenshots/keyboard/slash.png");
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
    boolean wasNormalQuarterApple =
      appleIsQuarter && !appleQuarterReverseVisible;
    handleQuarterAppleKeyPressed();
    if (wasNormalQuarterApple && appleQuarterReverseVisible) {
      unlockAppleCatalogEntryByScreenshotPath(
        "screenshots/keyboard/q_reverse.png"
      );
    }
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
    unlockAppleCatalogEntryByScreenshotPath("screenshots/keyboard/slash.png");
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

  com.jogamp.newt.opengl.GLWindow nativeWindow = getGameFullscreenWindow();
  com.jogamp.nativewindow.util.InsetsImmutable insets =
    nativeWindow.getInsets();
  gameWindowedBounds = new java.awt.Rectangle(
    nativeWindow.getX() - insets.getLeftWidth(),
    nativeWindow.getY() - insets.getTopHeight(),
    nativeWindow.getWidth() + insets.getTotalWidth(),
    nativeWindow.getHeight() + insets.getTotalHeight()
  );
  com.jogamp.newt.Screen display = nativeWindow.getScreen();
  final int displayX = display.getX();
  final int displayY = display.getY();
  final int displayWidth = display.getWidth();
  final int displayHeight = display.getHeight();
  isGameFullscreenTransitionPending = true;
  runGameFullscreenWindowChange(nativeWindow, new Runnable() {
    public void run() {
      try {
        nativeWindow.setUndecorated(true);
        nativeWindow.setPosition(displayX, displayY);
        nativeWindow.setSize(displayWidth, displayHeight);
        isGameFullscreen = true;
      } finally {
        isGameFullscreenTransitionPending = false;
      }
    }
  });
}

void exitGameFullscreen() {
  if (!isGameFullscreen) {
    return;
  }

  if (gameWindowedBounds == null) {
    throw new IllegalStateException("ウィンドウ表示時のサイズを復元できません");
  }

  com.jogamp.newt.opengl.GLWindow nativeWindow = getGameFullscreenWindow();
  final java.awt.Rectangle windowedBounds = gameWindowedBounds;
  isGameFullscreenTransitionPending = true;
  runGameFullscreenWindowChange(nativeWindow, new Runnable() {
    public void run() {
      try {
        nativeWindow.setUndecorated(false);
        nativeWindow.setTopLevelPosition(windowedBounds.x, windowedBounds.y);
        nativeWindow.setTopLevelSize(
          windowedBounds.width,
          windowedBounds.height
        );
        isGameFullscreen = false;
        gameWindowedBounds = null;
      } finally {
        isGameFullscreenTransitionPending = false;
      }
    }
  });
}

void runGameFullscreenWindowChange(
  com.jogamp.newt.opengl.GLWindow nativeWindow,
  Runnable change
) {
  nativeWindow.getScreen().getDisplay().getEDTUtil().invoke(false, change);
}

com.jogamp.newt.opengl.GLWindow getGameFullscreenWindow() {
  Object nativeWindow = surface.getNative();
  if (!(nativeWindow instanceof com.jogamp.newt.opengl.GLWindow)) {
    throw new IllegalStateException(
      "全画面表示に対応するGLWindowを取得できません: "
        + nativeWindow.getClass().getName()
    );
  }
  return (com.jogamp.newt.opengl.GLWindow) nativeWindow;
}

void toggleGameFullscreen() {
  if (isGameFullscreenTransitionPending) {
    return;
  }
  if (isGameFullscreen) {
    exitGameFullscreen();
  } else {
    enterGameFullscreen();
  }
}

void useGameLogicalViewport() {
  if (!isGameFullscreen) {
    width = GAME_WIDTH;
    height = GAME_HEIGHT;
    gameFullscreenOffsetX = 0;
    gameFullscreenOffsetY = 0;
    gameFullscreenWidth = 0;
    gameFullscreenHeight = 0;
    return;
  }

  updateGameFullscreenViewport();
  width = GAME_WIDTH;
  height = GAME_HEIGHT;
}

float gameMouseX() {
  if (isGameFullscreen) {
    return (mouseX - gameFullscreenOffsetX) / GAME_WINDOWED_SCALE;
  }
  return mouseX / GAME_WINDOWED_SCALE;
}

float gameMouseY() {
  if (isGameFullscreen) {
    return (mouseY - gameFullscreenOffsetY) / GAME_WINDOWED_SCALE;
  }
  return mouseY / GAME_WINDOWED_SCALE;
}

boolean isInsideGameViewport(float x, float y) {
  return x >= 0 && x < GAME_WIDTH && y >= 0 && y < GAME_HEIGHT;
}

boolean shouldIgnoreFullscreenMousePress() {
  return isGameFullscreen
    && !isInsideGameViewport(gameMouseX(), gameMouseY())
    && !isAppleMinigameActive();
}

boolean isAppleMinigameActive() {
  return isAppleMoveMode
    && isAppleSwordScene
    && hasAwakenedSword
    && !isAppleMinigameGameOver;
}

void updateGameFullscreenViewport() {
  if (!isGameFullscreen) {
    return;
  }

  com.jogamp.newt.opengl.GLWindow nativeWindow = getGameFullscreenWindow();
  int surfaceWidth = nativeWindow.getWidth();
  int surfaceHeight = nativeWindow.getHeight();
  if (surfaceWidth <= 0 || surfaceHeight <= 0) {
    return;
  }

  gameFullscreenWidth = surfaceWidth;
  gameFullscreenHeight = surfaceHeight;
  gameFullscreenOffsetX = (surfaceWidth - GAME_WINDOWED_WIDTH) / 2.0;
  gameFullscreenOffsetY = (surfaceHeight - GAME_WINDOWED_HEIGHT) / 2.0;
}

void drawFullscreenBlackBars() {
  if (!isGameFullscreen) {
    return;
  }

  noClip();
  pushMatrix();
  resetMatrix();
  pushStyle();
  hint(DISABLE_DEPTH_TEST);
  rectMode(CORNER);
  noStroke();
  fill(0);

  float gameBottom = gameFullscreenOffsetY + GAME_WINDOWED_HEIGHT;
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
  float gameRight = gameFullscreenOffsetX + GAME_WINDOWED_WIDTH;
  if (gameRight < gameFullscreenWidth && visibleGameBottom > visibleGameTop) {
    rect(
      gameRight,
      visibleGameTop,
      gameFullscreenWidth - gameRight,
      visibleGameBottom - visibleGameTop
    );
  }

  popStyle();
  hint(ENABLE_DEPTH_TEST);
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
