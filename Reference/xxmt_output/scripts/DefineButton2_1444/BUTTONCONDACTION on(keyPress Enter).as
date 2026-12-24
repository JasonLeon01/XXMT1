on(keyPress "<Enter>"){
   if(_root.yellowkey >= 1)
   {
      _root.yellowkey -= 1;
      _root.gold += 10;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
