on(keyPress "<Enter>"){
   if(_root.exp >= 190)
   {
      _root.lv += 3;
      _root.hp += 600;
      _root.at += 10;
      _root.df += 10;
      _root.exp -= 190;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
