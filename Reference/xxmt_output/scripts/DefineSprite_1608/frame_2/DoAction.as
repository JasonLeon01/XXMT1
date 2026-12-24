_root.shop.needgold1 = _root.need1;
_root.shop.needgold2 = _root.need2;
if(_root.goshop == 128)
{
   if(_root.nowfloor == 7)
   {
      gotoAndStop(11);
   }
   if(_root.nowfloor == -7)
   {
      gotoAndStop(15);
   }
}
if(_root.goshop == 129)
{
   if(_root.nowfloor == 3)
   {
      gotoAndStop(3);
   }
   if(_root.nowfloor == -5)
   {
      gotoAndStop(7);
   }
}
if(_root.goshop == 130)
{
   if(_root.nowfloor == 0)
   {
      if(_root.brave == 1 and _root.lv >= 20)
      {
         gotoAndStop(97);
      }
      else
      {
         gotoAndStop(50);
      }
   }
   if(_root.nowfloor == 1)
   {
      gotoAndStop(30);
   }
   if(_root.nowfloor == 2)
   {
      gotoAndStop(32);
   }
   if(_root.nowfloor == 4)
   {
      gotoAndStop(54);
   }
   if(_root.nowfloor == 5)
   {
      gotoAndStop(33);
   }
   if(_root.nowfloor == 13)
   {
      gotoAndStop(36);
   }
   if(_root.nowfloor == 15)
   {
      if(_root.intter == 80 and _root.lv >= 35)
      {
         gotoAndStop(94);
      }
      else
      {
         gotoAndStop(23);
      }
   }
   if(_root.nowfloor == -5)
   {
      gotoAndStop(85);
   }
   if(_root.nowfloor == -7)
   {
      if(_root.intter == 60 and _root.lv >= 20)
      {
         gotoAndStop(95);
      }
      else
      {
         gotoAndStop(86);
      }
   }
   if(_root.nowfloor == -11)
   {
      gotoAndStop(87);
   }
   if(_root.nowfloor == -14)
   {
      if(_root.brave == 2 and _root.lv >= 35)
      {
         gotoAndStop(96);
      }
      else if(_root.nok >= 0)
      {
         gotoAndStop(90);
      }
      else
      {
         gotoAndStop(89);
      }
   }
   if(_root.nowfloor == -16)
   {
      gotoAndStop(99);
   }
   if(_root.nowfloor == -17)
   {
      if(_root.talkstr.substr(length(talkstr) - 7,1) == "1")
      {
         _root.talkstr = "";
         _root.talk -= 1000000;
         _root.talkstr += _root.talk;
         gotoAndStop(91);
      }
      else
      {
         gotoAndStop(91);
      }
   }
   if(_root.nowfloor == -18)
   {
      if(_root.talkstr.substr(length(talkstr) - 7,1) == "0")
      {
         if(_root.talkstr.substr(length(talkstr) - 8,1) == "1")
         {
            _root.talkstr = "";
            _root.talk -= 10000000;
            _root.talkstr += _root.talk;
            gotoAndStop(92);
         }
         else
         {
            gotoAndStop(93);
         }
      }
      else
      {
         gotoAndStop(93);
      }
   }
}
if(_root.goshop == 131)
{
   if(_root.nowfloor == 1)
   {
      if(_root.king == 10 and _root.lv >= 20)
      {
         gotoAndStop(105);
      }
      else
      {
         gotoAndStop(53);
      }
   }
   if(_root.nowfloor == 5)
   {
      gotoAndStop(37);
   }
   if(_root.nowfloor == 8)
   {
      gotoAndStop(51);
   }
   if(_root.nowfloor == 14)
   {
      if(_root.brave == 0.1)
      {
         gotoAndStop(66);
      }
      else if(_root.intter == 0.1)
      {
         gotoAndStop(70);
      }
      else if(_root.king == 0.1)
      {
         gotoAndStop(74);
      }
      else if(_root.talkstr.substr(length(talkstr) - 4,1) == "1")
      {
         _root.talkstr = "";
         _root.talk -= 1000;
         _root.talkstr += _root.talk;
         gotoAndStop(39);
      }
      else
      {
         gotoAndStop(59);
      }
   }
   if(_root.nowfloor == 19)
   {
      if(_root.king == 20 and _root.lv >= 35)
      {
         gotoAndStop(103);
      }
      else
      {
         gotoAndStop(44);
      }
   }
   if(_root.nowfloor == -1)
   {
      gotoAndStop(78);
   }
   if(_root.nowfloor == -7)
   {
      gotoAndStop(79);
   }
   if(_root.nowfloor == -8)
   {
      gotoAndStop(127);
   }
   if(_root.nowfloor == -9)
   {
      gotoAndStop(27);
   }
   if(_root.nowfloor == -11)
   {
      gotoAndStop(81);
   }
   if(_root.nowfloor == -14)
   {
      gotoAndStop(101);
   }
   if(_root.nowfloor == -17)
   {
      gotoAndStop(80);
   }
   if(_root.nowfloor == -18)
   {
      gotoAndStop(82);
   }
   if(_root.nowfloor == -19)
   {
      gotoAndStop(83);
   }
   if(_root.nowfloor == -21)
   {
      gotoAndStop(84);
   }
   if(_root.nowfloor == -22)
   {
      gotoAndStop(109);
   }
   if(_root.nowfloor == 105)
   {
      gotoAndStop(108);
   }
}
if(_root.goshop == 132)
{
   if(_root.nowfloor == 2 or _root.nowfloor == 0)
   {
      if(_root.chor == 1)
      {
         gotoAndStop(58);
      }
      else
      {
         gotoAndStop(19);
      }
   }
}
if(_root.goshop == 133)
{
   if(_root.nowfloor == -25)
   {
      gotoAndStop(110);
   }
   if(_root.nowfloor == 108)
   {
      gotoAndStop(123);
   }
}
if(_root.goshop == 134)
{
   if(_root.nowfloor == -2)
   {
      if(_root.talkstr.substr(length(talkstr) - 5,1) == "1")
      {
         _root.talkstr = "";
         _root.talk -= 10000;
         _root.talkstr += _root.talk;
         gotoAndStop(60);
      }
      else if(_root.talkstr.substr(length(talkstr) - 6,1) == "1" and (0 < _root.king or 0 < _root.brave or 0 < _root.intter))
      {
         _root.talkstr = "";
         _root.talk -= 100000;
         _root.talkstr += _root.talk;
         gotoAndStop(63);
      }
      else
      {
         gotoAndStop(65);
      }
   }
}
if(_root.goshop == 991)
{
   gotoAndStop(134);
}
if(_root.goshop == 992)
{
   gotoAndStop(130);
}
if(_root.goshop == 993)
{
   gotoAndStop(128);
}
if(_root.goshop == 994)
{
   if(_root.talkstr.substr(length(talkstr) - 12,1) == "1")
   {
      _root.talkstr = "";
      _root.talk -= 100000000000;
      _root.talkstr += _root.talk;
      gotoAndStop(118);
   }
   else
   {
      _root.control = 0;
      gotoAndStop(1);
   }
}
if(_root.goshop == 995)
{
   if(_root.nowfloor == -24)
   {
      if(_root.talkstr.substr(length(talkstr) - 11,1) == "1")
      {
         _root.talkstr = "";
         _root.talk -= 10000000000;
         _root.talkstr += _root.talk;
         gotoAndStop(117);
      }
      else
      {
         _root.control = 0;
         gotoAndStop(1);
      }
   }
   if(_root.nowfloor == -25)
   {
      if(_root.talkstr.substr(length(talkstr) - 10,1) == "1")
      {
         _root.talkstr = "";
         _root.talk -= 1000000000;
         _root.talkstr += _root.talk;
         gotoAndStop(113);
      }
      else
      {
         _root.control = 0;
         gotoAndStop(1);
      }
   }
}
if(_root.goshop == 996)
{
   if(_root.talkstr.substr(length(talkstr) - 9,1) == "1")
   {
      _root.talkstr = "";
      _root.talk -= 100000000;
      _root.talkstr += _root.talk;
      gotoAndStop(106);
   }
   else
   {
      _root.control = 0;
      gotoAndStop(1);
   }
}
if(_root.goshop == 997)
{
   if(_root.talkstr.substr(length(talkstr) - 3,1) == "1")
   {
      _root.talkstr = "";
      _root.talk -= 100;
      _root.talkstr += _root.talk;
      gotoAndStop(57);
   }
   else
   {
      _root.control = 0;
      gotoAndStop(1);
   }
}
if(_root.goshop == 998)
{
   if(_root.talkstr.substr(length(talkstr) - 1,1) == "1")
   {
      _root.talkstr = "";
      _root.talk -= 1;
      _root.talkstr += _root.talk;
      gotoAndStop(49);
   }
   else
   {
      _root.control = 0;
      gotoAndStop(1);
   }
}
if(_root.goshop == 999)
{
   if(_root.talkstr.substr(length(talkstr) - 2,1) == "1")
   {
      _root.talkstr = "";
      _root.talk -= 10;
      _root.talkstr += _root.talk;
      gotoAndStop(45);
   }
   else
   {
      _root.control = 0;
      gotoAndStop(1);
   }
}
