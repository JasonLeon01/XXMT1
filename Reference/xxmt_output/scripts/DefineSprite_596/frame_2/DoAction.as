if(_root.nowfloor == 12)
{
   if(_root.p10_8._currentFrame == 126 and _root.p11_8._currentFrame == 126 and _root.p10_9._currentFrame == 126 and _root.p11_9._currentFrame == 126)
   {
      play();
   }
   else
   {
      gotoAndStop(1);
   }
}
else if(_root.nowfloor == -11)
{
   if(_root.p9_5._currentFrame == 126 and _root.p11_5._currentFrame == 126)
   {
      play();
   }
   else
   {
      gotoAndStop(1);
   }
}
else if(_root.nowfloor == -12)
{
   if(_root.p7_4._currentFrame == 126 and _root.p9_4._currentFrame == 126)
   {
      play();
   }
   else
   {
      gotoAndStop(1);
   }
}
else if(_root.nowfloor == -18)
{
   if(_root.p1_1._currentFrame == 126 and _root.p1_11._currentFrame == 126 and _root.p11_1._currentFrame == 126 and _root.p11_11._currentFrame == 126)
   {
      play();
   }
   else
   {
      gotoAndStop(1);
   }
}
else if(_root.nowfloor == -22)
{
   if(0 < _root.bigchor)
   {
      _root.bigchor--;
      play();
   }
   else
   {
      gotoAndStop(1);
   }
}
else
{
   gotoAndStop(1);
}
