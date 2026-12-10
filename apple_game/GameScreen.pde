final float CLICK_REACTION_AREA_SIZE = 50;
final float CLICK_REACTION_AREA_X_OFFSET = 40;
final float CLICK_REACTION_AREA_Y_OFFSET = 130;
boolean hasClickReactionAreaBeenClicked = false;

boolean isMouseOverClickReactionArea() {
  float centerX = width / 2.0 + CLICK_REACTION_AREA_X_OFFSET;
  float centerY = height / 2.0 - CLICK_REACTION_AREA_Y_OFFSET;
  return mouseX >= centerX - CLICK_REACTION_AREA_SIZE / 2
    && mouseX <= centerX + CLICK_REACTION_AREA_SIZE / 2
    && mouseY >= centerY - CLICK_REACTION_AREA_SIZE / 2
    && mouseY <= centerY + CLICK_REACTION_AREA_SIZE / 2;
}

void drawClickReactionArea() {
  pushStyle();
  rectMode(CENTER);
  stroke(255, 0, 0);
  strokeWeight(2);
  fill(255, 0, 0, 80);
  float centerX = width / 2.0 + CLICK_REACTION_AREA_X_OFFSET;
  float centerY = height / 2.0 - CLICK_REACTION_AREA_Y_OFFSET;
  rect(centerX, centerY, CLICK_REACTION_AREA_SIZE, CLICK_REACTION_AREA_SIZE);
  if (hasClickReactionAreaBeenClicked) {
    fill(0);
    noStroke();
    textAlign(CENTER, CENTER);
    textSize(14);
    text("Clicked!", centerX, centerY);
  }
  popStyle();
}

void drawGameScreen() {
  updateAppleRabbitMovement();
  if (isAppleZoomMode) {
    updateAppleZoomButtonHold();
  }
  if (isAppleMoveMode) {
    updateAppleMoveMode();
  }
  updateAppleReaction();
  if (doorReactionStage != DOOR_REACTION_NONE) {
    drawDoorReaction();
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
  } else if (appleIsVisible) {
    drawApple();
  }
  drawHeartReaction();
  drawFallingApples();

  boolean canShowResetHint = (isGameInputLocked
      || hasSpawnedFallingApple
      || appleBreakClickCount >= 30
      || isAppleMoveMode
      || isAppleZoomMode
      || isAppleNameMode)
    && !isFallPitAnimationPlaying
    && !isVanishAnimationPlaying
    && !isWashAnimationPlaying
    && !isAppleFlyAnimationPlaying
    && !isAppleJumpPlaying
    && !isHeartReactionPlaying
    && !isAppleRotationPlaying
    && (isAppleMoveMode
      || isAppleJumpWaiting
      || isAppleRotationWaiting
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
      || isFallPitWaiting
      || isWashWaiting
      || isAppleJumpWaiting
      || isHeartReactionWaiting
      || isAppleRotationWaiting
      || isDoorReactionWaiting()) {
      text("Let's try pushing the apple more.", width / 2.0, height * 0.82);
    }
    if (isAppleZoomMode) {
      text("up_wheel：＋    down_wheel：ー", width / 2.0, height * 0.82);
    }
    text("Ctrl+Rでリセット", width / 2.0, height * 0.875);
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
  drawClickReactionArea();
}
