on(keyPress "f"){
   if(_root.fly != 1 and _root.control != 0 or _root.nowfloor == 20 or _root.nowfloor >= 100 or _root.nowfloor == 10 or -24 >= _root.nowfloor)
   {
      _root.sound.gotoAndPlay(10);
   }
   else if(_root.fly == 1 and _root.control == 0)
   {
      _root.flys.gotoAndPlay(2);
   }
   if(_root.control == 5)
   {
      _root.control = 0;
      _root.fly = 1;
      _root.valuex = 1;
      _root.valuey = 1;
      _root.flys.gotoAndStop(1);
   }
}
