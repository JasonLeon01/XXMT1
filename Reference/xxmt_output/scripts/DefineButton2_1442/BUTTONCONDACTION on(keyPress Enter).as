on(keyPress "<Enter>"){
   if(_root.gold >= 80)
   {
      _root.bluekey += 1;
      _root.gold -= 80;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
