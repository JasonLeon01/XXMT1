on(keyPress "<Down>"){
   if(_root.control == 0)
   {
      _root.direction = "down";
      _root.mememe.gotoAndPlay(2);
      if(_root.currenty != 11)
      {
         if(eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe >= 50 and 88 >= eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe)
         {
            if(eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe == 82)
            {
               eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1) + ".fr" + eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe).gotoAndPlay(9);
            }
            else
            {
               eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1) + ".fr" + eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe).play();
            }
         }
         if(eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe >= 128 and 134 >= eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe)
         {
            _root.control = 1;
            _root.goshop = eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe;
            _root.shop.gotoAndPlay(2);
         }
         if(48 >= eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe)
         {
            _root.control = 2;
            _root.vsmode.play();
         }
         if(eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe >= 123 and 126 >= eval("_root.p" + _root.currentx + "_" + (_root.currenty + 1))._currentframe)
         {
            _root.mememe._y += 32;
            _root.currenty += 1;
            checkpos();
         }
      }
   }
   if(control == 1 and _root.candown == 0)
   {
      _root.sound.gotoAndPlay(4);
      _root.shop.nextFrame();
   }
   if(control == 5)
   {
      if(_root.wantgoo != _root.maxgou)
      {
         _root.sound.gotoAndPlay(4);
         _root.flys.gotoAndPlay(5);
      }
   }
}
