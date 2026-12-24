on(keyPress "<Enter>"){
   if(_root.exp >= 50)
   {
      _root.at += 3;
      _root.exp -= 50;
      _root.sound.gotoAndPlay(6);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
