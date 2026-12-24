on(keyPress "<Enter>"){
   if(0 < this.insnok)
   {
      if(_root.direction == "up")
      {
         eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1)).gotoAndStop(32);
      }
      else if(_root.direction == "down")
      {
         eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1)).gotoAndStop(32);
      }
      else if(_root.direction == "left")
      {
         eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty).gotoAndStop(32);
      }
      else if(_root.direction == "right")
      {
         eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty).gotoAndStop(32);
      }
      _root.control = 0;
      _root.nok--;
      _root.sound.gotoAndPlay(12);
      this.gotoAndStop(1);
   }
   else if(_root.nowfloor == -25)
   {
      if(_root.direction == "up")
      {
         eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1)).gotoAndStop(32);
      }
      else if(_root.direction == "down")
      {
         eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1)).gotoAndStop(32);
      }
      else if(_root.direction == "left")
      {
         eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty).gotoAndStop(32);
      }
      else if(_root.direction == "right")
      {
         eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty).gotoAndStop(32);
      }
      _root.control = 0;
      _root.sound.gotoAndPlay(12);
      this.gotoAndStop(1);
   }
   else
   {
      _root.sound.gotoAndPlay(10);
   }
}
