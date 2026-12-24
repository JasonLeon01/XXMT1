on(keyPress "<Enter>"){
   if(_root.hp == 0)
   {
      this.gotoAndStop(138);
   }
   else
   {
      _root.control = 0;
      gotoAndStop(1);
   }
}
