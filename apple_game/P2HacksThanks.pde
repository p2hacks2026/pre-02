boolean isP2HacksThanksScreen = false;

void showP2HacksThanksScreen() {
  isP2HacksThanksScreen = true;
}

void drawP2HacksThanksScreen() {
  background(255);
  pushStyle();
  textAlign(CENTER, CENTER);
  fill(35);
  textSize(40);
  text("Thank you for playing.", width / 2.0, height / 2.0 - 35);
  textSize(24);
  text("製作者 小﨑大馳、白石空瑠、龍野響", width / 2.0, height / 2.0 + 25);
  textSize(18);
  text("Ctrl+R：リセット", width / 2.0, height / 2.0 + 65);
  popStyle();
}

void resetP2HacksThanksScreen() {
  isP2HacksThanksScreen = false;
}
