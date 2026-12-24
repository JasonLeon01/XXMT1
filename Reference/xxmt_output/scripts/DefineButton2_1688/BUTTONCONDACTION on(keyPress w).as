on(keyPress "w"){
   if(_root.nok >= 0)
   {
      if(_root.control == 0 and _root.nowfloor != 108)
      {
         if(_root.direction == "up")
         {
            _root.getframe = eval("_root.p" + _root.currentx + "_" + (_root.currenty - 1))._currentFrame;
         }
         else if(_root.direction == "down")
         {
            _root.getframe = eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentFrame;
         }
         else if(_root.direction == "left")
         {
            _root.getframe = eval("_root.p" + (_root.currentx - 1) + "_" + _root.currenty)._currentFrame;
         }
         else if(_root.direction == "right")
         {
            _root.getframe = eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentFrame;
         }
         if(_root.getframe >= 4 and 23 >= _root.getframe or _root.getframe >= 25 and 35 >= _root.getframe or _root.getframe >= 38 and 40 >= _root.getframe or _root.getframe >= 43 and 46 >= _root.getframe or _root.getframe == 133)
         {
            _root.control = 200;
            _root.kill.play();
         }
         else
         {
            _root.sound.gotoAndPlay(10);
         }
      }
      else if(_root.control == 200)
      {
         _root.sound.gotoAndPlay(8);
         _root.control = 0;
         _root.kill.gotoAndStop(1);
      }
      else
      {
         _root.sound.gotoAndPlay(10);
      }
   }
}
