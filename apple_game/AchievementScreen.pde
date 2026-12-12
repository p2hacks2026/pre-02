final float APPLE_CATALOG_VIEWPORT_TOP = 88;
final float APPLE_CATALOG_VIEWPORT_BOTTOM_MARGIN = 20;
final float APPLE_CATALOG_CARD_HEIGHT = 90;
final float APPLE_CATALOG_CARD_GAP = 10;
final float APPLE_CATALOG_SCROLLBAR_X = 534;
final float APPLE_CATALOG_SCROLLBAR_WIDTH = 8;
final float APPLE_CATALOG_SCROLLBAR_MIN_THUMB_HEIGHT = 30;

float appleCatalogScrollOffset = 0;
boolean isAppleCatalogScrollbarDragging = false;
float appleCatalogScrollbarGrabOffset = 0;

void drawAppleCatalogScreen(float panelLeft, float panelTop) {
  pushStyle();
  float viewportTop = getAppleCatalogViewportTop(panelTop);
  float viewportHeight = getAppleCatalogViewportHeight();
  float cardX = panelLeft + 22;
  float cardWidth = PAUSE_PANEL_WIDTH - 56;
  float contentHeight = getAppleCatalogContentHeight();
  float maxScrollOffset = getAppleCatalogMaxScrollOffset();
  appleCatalogScrollOffset = constrain(
    appleCatalogScrollOffset,
    0,
    maxScrollOffset
  );

  textAlign(LEFT, CENTER);
  textSize(12);
  fill(125);
  text("条件を満たすとカードが解放されます", panelLeft + 42, panelTop + 72);

  rectMode(CORNER);
  noStroke();
  fill(238);
  rect(
    panelLeft + APPLE_CATALOG_SCROLLBAR_X,
    viewportTop,
    APPLE_CATALOG_SCROLLBAR_WIDTH,
    viewportHeight,
    4
  );
  float thumbHeight = getAppleCatalogScrollbarThumbHeight(
    contentHeight,
    viewportHeight
  );
  float thumbTravel = viewportHeight - thumbHeight;
  float thumbY = viewportTop;
  if (maxScrollOffset > 0) {
    thumbY += thumbTravel * appleCatalogScrollOffset / maxScrollOffset;
  }
  fill(160);
  rect(
    panelLeft + APPLE_CATALOG_SCROLLBAR_X,
    thumbY,
    APPLE_CATALOG_SCROLLBAR_WIDTH,
    thumbHeight,
    4
  );

  imageMode(CORNER);
  for (int i = 0; i < appleCatalogEntries.length; i++) {
    AppleCatalogEntry entry = appleCatalogEntries[i];
    float cardY = viewportTop
      + i * (APPLE_CATALOG_CARD_HEIGHT + APPLE_CATALOG_CARD_GAP)
      - appleCatalogScrollOffset;
    if (cardY < viewportTop
      || cardY + APPLE_CATALOG_CARD_HEIGHT > viewportTop + viewportHeight) {
      continue;
    }

    fill(250);
    stroke(220);
    strokeWeight(1);
    rect(cardX, cardY, cardWidth, APPLE_CATALOG_CARD_HEIGHT, 8);

    if (!entry.unlocked) {
      textAlign(CENTER, CENTER);
      noStroke();
      fill(120);
      textSize(52);
      text("？", cardX + 56, cardY + APPLE_CATALOG_CARD_HEIGHT / 2.0);
    } else {
      imageMode(CENTER);
      float imageScale = min(
        108.0 / entry.screenshot.width,
        78.0 / entry.screenshot.height
      );
      image(
        entry.screenshot,
        cardX + 56,
        cardY + APPLE_CATALOG_CARD_HEIGHT / 2.0,
        entry.screenshot.width * imageScale,
        entry.screenshot.height * imageScale
      );
    }

    textAlign(LEFT, CENTER);
    noStroke();
    fill(55);
    textAlign(LEFT, TOP);
    textSize(16);
    text(
      entry.unlocked ? entry.name : "？？？",
      cardX + 126,
      cardY + 12,
      cardWidth - 142,
      24
    );
    fill(105);
    textSize(12);
    text(
      entry.unlocked ? entry.message : "？？？？？？？？？？",
      cardX + 126,
      cardY + 39,
      cardWidth - 142,
      42
    );
  }
  popStyle();
}

float getAppleCatalogViewportTop(float panelTop) {
  return panelTop + APPLE_CATALOG_VIEWPORT_TOP;
}

float getAppleCatalogViewportHeight() {
  return PAUSE_PANEL_HEIGHT
    - APPLE_CATALOG_VIEWPORT_TOP
    - APPLE_CATALOG_VIEWPORT_BOTTOM_MARGIN;
}

float getAppleCatalogContentHeight() {
  return appleCatalogEntries.length
    * (APPLE_CATALOG_CARD_HEIGHT + APPLE_CATALOG_CARD_GAP)
    - APPLE_CATALOG_CARD_GAP;
}

float getAppleCatalogMaxScrollOffset() {
  return max(
    0,
    getAppleCatalogContentHeight() - getAppleCatalogViewportHeight()
  );
}

void snapAppleCatalogScrollOffsetToCard() {
  float scrollStep = APPLE_CATALOG_CARD_HEIGHT + APPLE_CATALOG_CARD_GAP;
  appleCatalogScrollOffset = constrain(
    round(appleCatalogScrollOffset / scrollStep) * scrollStep,
    0,
    getAppleCatalogMaxScrollOffset()
  );
}

float getAppleCatalogScrollbarThumbHeight(
  float contentHeight,
  float viewportHeight
) {
  if (contentHeight <= viewportHeight) {
    return viewportHeight;
  }
  return max(
    APPLE_CATALOG_SCROLLBAR_MIN_THUMB_HEIGHT,
    viewportHeight * viewportHeight / contentHeight
  );
}

boolean isMouseOverAppleCatalogViewport(
  float pointX,
  float pointY,
  float panelLeft,
  float panelTop
) {
  float viewportTop = getAppleCatalogViewportTop(panelTop);
  float viewportBottom = viewportTop + getAppleCatalogViewportHeight();
  float scrollAreaLeft = panelLeft + 22;
  float scrollAreaRight = panelLeft + PAUSE_PANEL_WIDTH - 18;
  return pointX >= scrollAreaLeft
    && pointX <= scrollAreaRight
    && pointY >= viewportTop
    && pointY <= viewportBottom;
}

void handleAppleCatalogMouseWheel(float pointX, float pointY, float wheelCount) {
  float panelLeft = (width - PAUSE_PANEL_WIDTH) / 2.0;
  float panelTop = (height - PAUSE_PANEL_HEIGHT) / 2.0;
  if (!isMouseOverAppleCatalogViewport(
    pointX,
    pointY,
    panelLeft,
    panelTop
  )) {
    return;
  }
  appleCatalogScrollOffset = constrain(
    appleCatalogScrollOffset
      + wheelCount * (APPLE_CATALOG_CARD_HEIGHT + APPLE_CATALOG_CARD_GAP),
    0,
    getAppleCatalogMaxScrollOffset()
  );
}

boolean beginAppleCatalogScrollbarDrag(
  float pointX,
  float pointY,
  float panelLeft,
  float panelTop
) {
  float trackX = panelLeft + APPLE_CATALOG_SCROLLBAR_X;
  float trackTop = getAppleCatalogViewportTop(panelTop);
  float trackHeight = getAppleCatalogViewportHeight();
  float contentHeight = getAppleCatalogContentHeight();
  float maxScrollOffset = getAppleCatalogMaxScrollOffset();
  if (maxScrollOffset <= 0
    || pointX < trackX - 5
    || pointX > trackX + APPLE_CATALOG_SCROLLBAR_WIDTH + 5
    || pointY < trackTop
    || pointY > trackTop + trackHeight) {
    return false;
  }

  float thumbHeight = getAppleCatalogScrollbarThumbHeight(
    contentHeight,
    trackHeight
  );
  float thumbTravel = trackHeight - thumbHeight;
  float thumbTop = trackTop
    + thumbTravel * appleCatalogScrollOffset / maxScrollOffset;
  if (pointY >= thumbTop && pointY <= thumbTop + thumbHeight) {
    appleCatalogScrollbarGrabOffset = pointY - thumbTop;
  } else {
    appleCatalogScrollbarGrabOffset = thumbHeight / 2.0;
    setAppleCatalogScrollbarThumbPosition(
      pointY - appleCatalogScrollbarGrabOffset,
      trackTop,
      thumbTravel,
      maxScrollOffset
    );
  }
  isAppleCatalogScrollbarDragging = true;
  return true;
}

void handleAppleCatalogScrollbarDrag(float pointY, float panelTop) {
  if (!isAppleCatalogScrollbarDragging) {
    return;
  }
  float trackTop = getAppleCatalogViewportTop(panelTop);
  float trackHeight = getAppleCatalogViewportHeight();
  float thumbHeight = getAppleCatalogScrollbarThumbHeight(
    getAppleCatalogContentHeight(),
    trackHeight
  );
  setAppleCatalogScrollbarThumbPosition(
    pointY - appleCatalogScrollbarGrabOffset,
    trackTop,
    trackHeight - thumbHeight,
    getAppleCatalogMaxScrollOffset()
  );
}

void setAppleCatalogScrollbarThumbPosition(
  float thumbTop,
  float trackTop,
  float thumbTravel,
  float maxScrollOffset
) {
  if (thumbTravel <= 0 || maxScrollOffset <= 0) {
    appleCatalogScrollOffset = 0;
    return;
  }
  float clampedThumbTop = constrain(thumbTop, trackTop, trackTop + thumbTravel);
  appleCatalogScrollOffset =
    (clampedThumbTop - trackTop) / thumbTravel * maxScrollOffset;
}