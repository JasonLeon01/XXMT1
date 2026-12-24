on(keyPress "<Enter>"){
   _root.mapcode = "save";
   _root.which = 2;
   savetime = new Date();
   save002 = "";
   save002 = save002 + savetime.getHours() + ":" + savetime.getMinutes() + ":" + savetime.getSeconds() + "  Lv:" + _root.lv + " " + _root.nameofstage + _root.currentfloor;
   gotoAndStop(1);
   _root.play();
}
