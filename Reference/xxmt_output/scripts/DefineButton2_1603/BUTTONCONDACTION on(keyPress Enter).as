on(keyPress "<Enter>"){
   if(save002 != "No Data")
   {
      _root.control = 0;
      _root.which = 2;
      _root.mapcode = "load";
      gotoAndStop(1);
      _root.play();
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
