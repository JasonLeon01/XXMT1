dybox._width -= 5;
dybox._height -= 5;
h = dybox._height - fixbox._height;
w = dybox._width - fixbox._width;
if(h >= -5 and 5 >= h and w >= -5 and 5 >= w)
{
   pressspace.gotoAndStop(2);
   dybox.gotoAndStop(15);
   match.gotoAndPlay(2);
}
else
{
   pressspace.gotoAndStop(1);
   dybox.gotoAndStop(14);
}
if(5 >= dybox._height and 5 >= dybox._width)
{
   gotoAndPlay(120);
}
else
{
   gotoAndPlay(116);
}
