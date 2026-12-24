on(keyPress "<Enter>"){
   if(_root.gold >= 40)
   {
      _root.at += 4;
      _root.gold -= 40;
      _root.sound.gotoAndPlay(6);
      gotoAndPlay(35);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
