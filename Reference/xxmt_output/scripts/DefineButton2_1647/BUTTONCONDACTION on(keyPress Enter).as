on(keyPress "<Enter>"){
   if(0 < this.insnod)
   {
      if(_root.direction == "up")
      {
         eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1)).gotoAndStop(50);
      }
      else if(_root.direction == "down")
      {
         eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1)).gotoAndStop(50);
      }
      else if(_root.direction == "left")
      {
         eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty).gotoAndStop(50);
      }
      else if(_root.direction == "right")
      {
         eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty).gotoAndStop(50);
      }
      _root.control = 0;
      _root.nod--;
      _root.sound.gotoAndPlay(12);
      this.gotoAndStop(1);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
