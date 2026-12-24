on(keyPress "<Enter>"){
   if(_root.exp >= 20)
   {
      _root.at += 1;
      _root.exp -= 20;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
