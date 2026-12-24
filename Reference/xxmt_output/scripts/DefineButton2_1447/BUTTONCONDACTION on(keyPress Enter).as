on(keyPress "<Enter>"){
   if(_root.bluekey >= 1)
   {
      _root.bluekey -= 1;
      _root.gold += 40;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
