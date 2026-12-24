on(keyPress "<Enter>"){
   if(_root.gold >= 20)
   {
      _root.yellowkey += 1;
      _root.gold -= 20;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
