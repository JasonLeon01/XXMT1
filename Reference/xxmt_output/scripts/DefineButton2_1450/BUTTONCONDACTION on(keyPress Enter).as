on(keyPress "<Enter>"){
   if(_root.stats == "{invalid_utf8=164}{invalid_utf8=164}{invalid_utf8=172}r" and _root.gold >= 70)
   {
      _root.stats = "{invalid_utf8=165}{invalid_utf8=191}{invalid_utf8=177}`";
      _root.gold -= 100;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
