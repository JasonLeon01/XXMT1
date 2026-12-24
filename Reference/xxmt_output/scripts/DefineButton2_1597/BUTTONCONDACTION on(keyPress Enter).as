on(keyPress "<Enter>"){
   _root.mapcode = "save";
   _root.which = 1;
   savetime = new Date();
   save001 = "";
   save001 = save001 + savetime.getHours() + ":" + savetime.getMinutes() + ":" + savetime.getSeconds() + "  Lv:" + _root.lv + " " + _root.nameofstage + _root.currentfloor;
   gotoAndStop(1);
   _root.play();
}
