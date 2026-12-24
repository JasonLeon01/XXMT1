on(keyPress "t"){
   if(_root.nod >= 0)
   {
      if(_root.control == 0)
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
         if(_root.getframe == 123 or _root.getframe == 126 or _root.getframe == 136 or _root.getframe == 137)
         {
            _root.control = 100;
            _root.optional_door.play();
         }
         else
         {
            _root.sound.gotoAndPlay(10);
         }
      }
      else if(_root.control == 100)
      {
         _root.control = 0;
         _root.sound.gotoAndPlay(8);
         _root.optional_door.gotoAndStop(1);
      }
      else
      {
         _root.sound.gotoAndPlay(10);
      }
   }
}
