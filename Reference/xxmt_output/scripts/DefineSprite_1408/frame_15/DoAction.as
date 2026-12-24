if(_root.vsmode.monshp == 0)
{
   gotoAndPlay(29);
}
else if(_root.vsmode.instimes == 0)
{
   _root.vsmode.instimes = _root.attimes;
   play();
}
else
{
   gotoAndPlay(3);
}
