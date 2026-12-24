on(keyPress "<Enter>"){
   if(_root.exp >= 50)
   {
      _root.df += 5;
      _root.exp -= 50;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
