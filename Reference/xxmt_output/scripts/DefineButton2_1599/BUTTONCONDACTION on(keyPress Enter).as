on(keyPress "<Enter>"){
   _root.mapcode = "save";
   _root.which = 3;
   savetime = new Date();
   save003 = "";
   save003 = save003 + savetime.getHours() + ":" + savetime.getMinutes() + ":" + savetime.getSeconds() + "  Lv:" + _root.lv + " " + _root.nameofstage + _root.currentfloor;
   gotoAndStop(1);
   _root.play();
}
