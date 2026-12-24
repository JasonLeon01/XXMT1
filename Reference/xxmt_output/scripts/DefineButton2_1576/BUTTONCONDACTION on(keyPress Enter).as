on(keyPress "<Enter>"){
   _root.p6_1.gotoAndStop(124);
   _root.talkstr = "";
   _root.talk += 10000000000;
   _root.talkstr += _root.talk;
   _root.control = 0;
   _root.mapcode = "22222";
   gotoAndStop(1);
   _root.play();
}
