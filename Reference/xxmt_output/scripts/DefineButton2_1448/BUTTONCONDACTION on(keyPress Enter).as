on(keyPress "<Enter>"){
   if(_root.redkey >= 1)
   {
      _root.redkey -= 1;
      _root.gold += 500;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
