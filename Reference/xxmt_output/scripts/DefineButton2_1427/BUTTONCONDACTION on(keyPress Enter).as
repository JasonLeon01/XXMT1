on(keyPress "<Enter>"){
   if(_root.exp >= 70)
   {
      _root.lv += 1;
      _root.hp += 250;
      _root.at += 3;
      _root.df += 3;
      _root.exp -= 70;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
