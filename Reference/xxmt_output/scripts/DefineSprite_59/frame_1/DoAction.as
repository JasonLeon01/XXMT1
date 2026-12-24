sx = new Array();
sy = new Array();
dx = new Array();
dy = new Array();
if(_root.gostates == 0)
{
   sx[0] = crs._x - _xmouse;
   sy[0] = crs._y - _ymouse;
   dx[0] = sx[0] / 4;
   dy[0] = sy[0] / 4;
   crs._x -= dx[0];
   crs._y -= dy[0];
   sx[1] = bor1._x - _xmouse + 20;
   sy[1] = bor1._y - _ymouse + 15;
   dx[1] = sx[1] / 5;
   dy[1] = sy[1] / 5;
   sx[2] = bor2._x - _xmouse - 20;
   sy[2] = bor2._y - _ymouse + 15;
   dx[2] = sx[2] / 6;
   dy[2] = sy[2] / 6;
   sx[3] = bor3._x - _xmouse + 20;
   sy[3] = bor3._y - _ymouse - 15;
   dx[3] = sx[3] / 5.5;
   dy[3] = sy[3] / 5.5;
   sx[4] = bor4._x - _xmouse - 20;
   sy[4] = bor4._y - _ymouse - 15;
   dx[4] = sx[4] / 6.5;
   dy[4] = sy[4] / 6.5;
   i = 1;
   while(4 >= i)
   {
      _root.moo["bor" + i]._x -= dx[i];
      _root.moo["bor" + i]._y -= dy[i];
      i++;
   }
   sx[5] = sqe._x - _xmouse;
   sy[5] = sqe._y - _ymouse;
   dx[5] = sx[5] / 6;
   dy[5] = sy[5] / 6;
   sqe._x -= dx[5];
   sqe._y -= dy[5];
   sqe._width = Math.abs(bor1._x - bor4._x);
   sqe._height = Math.abs(bor1._y - bor4._y);
}
else if(_root.gostates == 1)
{
   sx[0] = crs._x - _root.gox;
   sy[0] = crs._y - _root.goy;
   dx[0] = sx[0] / 2;
   dy[0] = sy[0] / 2;
   crs._x -= dx[0];
   crs._y -= dy[0];
   sx[1] = bor1._x - _root.gox + 75;
   sy[1] = bor1._y - _root.goy + 23;
   dx[1] = sx[1] / 3;
   dy[1] = sy[1] / 3;
   sx[2] = bor2._x - _root.gox - 75;
   sy[2] = bor2._y - _root.goy + 23;
   dx[2] = sx[2] / 4;
   dy[2] = sy[2] / 4;
   sx[3] = bor3._x - _root.gox + 75;
   sy[3] = bor3._y - _root.goy - 23;
   dx[3] = sx[3] / 3.5;
   dy[3] = sy[3] / 3.5;
   sx[4] = bor4._x - _root.gox - 75;
   sy[4] = bor4._y - _root.goy - 23;
   dx[4] = sx[4] / 4.5;
   dy[4] = sy[4] / 4.5;
   i = 1;
   while(4 >= i)
   {
      _root.moo["bor" + i]._x -= dx[i];
      _root.moo["bor" + i]._y -= dy[i];
      i++;
   }
   sx[5] = sqe._x - _root.gox;
   sy[5] = sqe._y - _root.goy;
   dx[5] = sx[5] / 3;
   dy[5] = sy[5] / 3;
   sqe._x -= dx[5];
   sqe._y -= dy[5];
   sqe._width = Math.abs(bor1._x - bor4._x);
   sqe._height = Math.abs(bor1._y - bor4._y);
}
