function checkpos()
{
   if(_root.stats == "{invalid_utf8=164}{invalid_utf8=164}{invalid_utf8=172}r")
   {
      _root.hp -= 5;
      if(0 >= _root.hp)
      {
         _root.hp = 0;
         if(0 < _root.life)
         {
            _root.life--;
            _root.hp = 2000;
            _root.sound.gotoAndPlay(18);
            _root.mememe.me_eff.gotoAndPlay(2);
         }
         else
         {
            _root.control = 999;
            _root.lose.gotoAndPlay(2);
         }
      }
   }
   if(eval("_root.p" + _root.currentx + "_" + _root.currenty)._currentframe == 124)
   {
      _root.direction2 = "ups";
      _root.control = 4;
      _root.sound.play();
      gotoAndPlay(222);
   }
   if(eval("_root.p" + _root.currentx + "_" + _root.currenty)._currentframe == 125)
   {
      _root.direction2 = "downs";
      _root.control = 4;
      _root.sound.play();
      gotoAndPlay(222);
   }
   if(eval("_root.p" + _root.currentx + "_" + _root.currenty)._currentframe == 123)
   {
      if(_root.ice == 1)
      {
         _root.sound.gotoAndPlay(16);
         _root.mememe.me_eff.gotoAndPlay(16);
         _root["p" + _root.currentx + "_" + _root.currenty].gotoAndStop(126);
      }
      else
      {
         _root.sound.gotoAndPlay(16);
         _root.mememe.me_eff.gotoAndPlay(11);
         _root.hp -= 50;
         if(0 >= _root.hp)
         {
            _root.hp = 0;
            if(0 < _root.life)
            {
               _root.life--;
               _root.hp = 2000;
               _root.sound.gotoAndPlay(18);
               _root.mememe.me_eff.gotoAndPlay(2);
            }
            else
            {
               _root.control = 999;
               _root.lose.gotoAndPlay(2);
            }
         }
      }
   }
   if(_root.nowfloor == 0 and _root.currentx == 6 and _root.currenty == 10)
   {
      _root.goshop = 998;
      _root.shop.gotoAndPlay(2);
      _root.control = 1;
   }
   if(_root.nowfloor == 17 and _root.currentx == 3 and _root.currenty == 1 and _root.key == 1)
   {
      _root.currentx = 6;
      _root.currenty = 11;
      _root.direction2 = "gomo";
      gotoAndPlay(222);
   }
   if(_root.nowfloor == 20 and _root.currentx == 6 and _root.currenty == 2)
   {
      _root.goshop = 999;
      _root.shop.gotoAndPlay(2);
      _root.control = 1;
   }
   if(_root.nowfloor == 101 and _root.currentx == 6 and _root.currenty == 11)
   {
      _root.currentx = 3;
      _root.currenty = 1;
      _root.direction2 = "backmo";
      gotoAndPlay(222);
   }
   if(_root.nowfloor == 105 and _root.currentx == 6 and _root.currenty == 9)
   {
      if(0 < _root.king or 0 < _root.intter or 0 < _root.brave)
      {
         _root.goshop = 996;
         _root.shop.gotoAndPlay(2);
         _root.control = 1;
      }
   }
   if(_root.nowfloor == -22 and _root.currentx == 11 and _root.currenty == 1)
   {
      _root.currentx = 6;
      _root.currenty = 11;
      _root.direction2 = "gomo";
      gotoAndPlay(222);
   }
   if(_root.nowfloor == -24 and _root.currentx == 7 and _root.currenty == 1 or _root.nowfloor == -25 and _root.currentx == 6 and _root.currenty == 10)
   {
      _root.goshop = 995;
      _root.shop.gotoAndPlay(2);
      _root.control = 1;
   }
   if(_root.nowfloor == -25 and _root.currentx == 6 and _root.currenty == 6)
   {
      _root.goshop = 994;
      _root.shop.gotoAndPlay(2);
      _root.control = 1;
   }
   if(_root.nowfloor == 109 and _root.currentx == 6 and _root.currenty == 11)
   {
      _root.currentx = 11;
      _root.currenty = 1;
      _root.direction2 = "backmo";
      gotoAndPlay(222);
   }
   if(_root.nowfloor == 10 and _root.currentx == 1 and _root.currenty == 1)
   {
      if(_root.talkstr.substr(length(talkstr) - 8,1) == "0")
      {
         _root.currentx = 6;
         _root.currenty = 11;
         _root.direction2 = "gomo";
         gotoAndPlay(222);
      }
   }
   if(_root.nowfloor == 110 and _root.currentx == 6 and _root.currenty == 11)
   {
      _root.currentx = 1;
      _root.currenty = 1;
      _root.direction2 = "backmo";
      gotoAndPlay(222);
   }
   if(_root.nowfloor == -25 and _root.currentx == 6 and _root.currenty == 11)
   {
      _root.currentx = 6;
      _root.currenty = 11;
      _root.direction2 = "gomo";
      gotoAndPlay(222);
   }
   if(_root.nowfloor == -17 and _root.currentx == 11 and _root.currenty == 11)
   {
      _root.currentx = 6;
      _root.currenty = 11;
      _root.direction2 = "gomo";
      gotoAndPlay(222);
   }
   if(_root.nowfloor == 107 and _root.currentx == 6 and _root.currenty == 11)
   {
      _root.currentx = 11;
      _root.currenty = 11;
      _root.direction2 = "backmo";
      gotoAndPlay(222);
   }
   if(_root.nowfloor == -9 and _root.currentx == 5 and _root.currenty == 1)
   {
      _root.currentx = 6;
      _root.currenty = 11;
      _root.direction2 = "gomo";
      gotoAndPlay(222);
   }
   if(_root.nowfloor == 106 and _root.currentx == 6 and _root.currenty == 11)
   {
      _root.currentx = 5;
      _root.currenty = 1;
      _root.direction2 = "backmo";
      gotoAndPlay(222);
   }
}
