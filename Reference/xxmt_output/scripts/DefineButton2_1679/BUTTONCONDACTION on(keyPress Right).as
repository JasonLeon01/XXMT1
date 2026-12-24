on(keyPress "<Right>"){
   if(_root.control == 0)
   {
      _root.direction = "right";
      _root.mememe.gotoAndPlay(22);
      if(_root.currentx != 11)
      {
         if(eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe >= 50 and 88 >= eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe)
         {
            if(eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe == 82)
            {
               eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty + ".fr" + eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe).gotoAndPlay(9);
            }
            else
            {
               eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty + ".fr" + eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe).play();
            }
         }
         if(eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe >= 128 and 134 >= eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe)
         {
            _root.control = 1;
            _root.goshop = eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe;
            _root.shop.gotoAndPlay(2);
         }
         if(48 >= eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe)
         {
            _root.control = 2;
            _root.vsmode.play();
         }
         if(eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe >= 123 and 126 >= eval("_root.p" + (_root.currentx + 1) + "_" + _root.currenty)._currentframe)
         {
            _root.mememe._x += 32;
            _root.currentx += 1;
            checkpos();
         }
      }
   }
   if(control == 3 and _root.valuey != _root.canup)
   {
      _root.sound.gotoAndPlay(4);
      _root.vsmode.gotoAndPlay(234);
      _root.valuey++;
   }
}
