on(keyPress "<Enter>"){
   if(_root.gold >= 15)
   {
      _root.hp += 200;
      _root.gold -= 15;
      _root.sound.gotoAndPlay(6);
      gotoAndPlay(56);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
