on(keyPress "<Enter>"){
   if(_root.gold >= 150)
   {
      _root.nod++;
      _root.gold -= 150;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
