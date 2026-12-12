void drawGameScreen() {
  if (isP2HacksThanksScreen) {
    drawP2HacksThanksScreen();
    return;
  }
  if (isThreeDAppleMode) {
    drawThreeDApple();
    if (isCommandPromptOpen) {
      drawCommandPrompt();
    } else {
      drawCommandMessage();
    }
    return;
  }
  updateAppleDeformation();
  updateAppleClickAnimation();
  updateAppleRabbitMovement();
  if (isAppleZoomMode) {
    updateAppleZoomButtonHold();
  }
  if (isAppleMoveMode && !isAppleMinigameGameOver) {
    updateAppleMoveMode();
  }
  if (isAppleSwordScene) {
    if (hasAwakenedSword) {
      updateAppleMinigame();
    }
    drawAppleSwordScene();
    drawAppleClickAnimation();
    return;
  }
  updateAppleReaction();
  if (isAppleCuttingMode) {
    drawAppleCuttingState();
  } else if (doorReactionStage != DOOR_REACTION_NONE) {
    drawDoorReaction();
  } else if (isExplosionAnimationPlaying) {
    drawExplosionAnimation();
  } else if (isAppleFlyAnimationPlaying) {
    drawAppleFlyAnimation();
  } else if (isFallPitAnimationPlaying) {
    drawFallPitAnimation();
  } else if (isVanishAnimationPlaying) {
    drawVanishAnimation();
  } else if (isWashAnimationPlaying) {
    drawWashAnimation();
  } else if (isAppleJumpPlaying) {
    drawAppleJumpAnimation();
  } else if (isAppleRotationPlaying) {
    drawAppleRotationAnimation();
  } else if (isAppleShakePlaying) {
    drawAppleShakeAnimation();
  } else if (appleIsVisible && appleClickAnimationFrame < 0) {
    drawApple();
  }
  drawAppleClickAnimation();
  drawHeartReaction();
  drawFallingApples();
  drawPartyApples();

  boolean canShowResetHint = (isGameInputLocked
      || hasSpawnedFallingApple
      || appleBreakStage > 0
      || isExplosionCommandComplete
      || isAppleMoveMode
      || isAppleZoomMode
      || isAppleNameMode)
    && !isFallPitAnimationPlaying
    && !isExplosionAnimationPlaying
    && !isVanishAnimationPlaying
    && !isWashAnimationPlaying
    && !isAppleFlyAnimationPlaying
    && !isAppleJumpPlaying
    && !isHeartReactionPlaying
    && !isAppleRotationPlaying
    && (isAppleMoveMode
      || doorReactionStage == DOOR_REACTION_NONE
      || doorReactionStage == DOOR_REACTION_WAITING_FOR_CLICK
      || doorReactionStage == DOOR_REACTION_COMPLETE);
  if (canShowResetHint) {
    pushStyle();
    textAlign(CENTER, CENTER);
    textSize(24);
    fill(35);
    if (hasSpawnedFallingApple
      || appleIsQuarter
      || (appleIsRabbit && !isAppleRabbitMoving)
      || isDoorReactionWaiting()) {
      text("Let's try pushing the apple more.", width / 2.0, height * 0.82);
    }
    if (isAppleZoomMode) {
      text("up_wheel：＋    down_wheel：ー", width / 2.0, height * 0.82);
    }
    if (appleClickAnimationFrame < 0) {
      text("Ctrl+Rでリセット", width / 2.0, height * 0.875);
    }
    popStyle();
  }

  if (isAppleMoveMode) {
    drawAppleMovementControls();
  }
  if (isAppleZoomMode) {
    drawAppleZoomControls();
  }
  if (isAppleNameMode) {
    drawAppleNameInput();
  }
  if (isCommandPromptOpen) {
    drawCommandPrompt();
  } else {
    drawCommandMessage();
  }
}
