if(_root.wantgoo < _root.nowfloor)
{
   if(_root.wantgoo >= 0 and 20 >= _root.wantgoo)
   {
      _root.currentx = oridownx[_root.flys.wantgo];
      _root.currenty = oridowny[_root.flys.wantgo];
   }
   else
   {
      _root.currentx = undnx[_root.flys.wantgo];
      _root.currenty = undny[_root.flys.wantgo];
   }
}
else if(_root.nowfloor < _root.wantgoo)
{
   if(_root.wantgoo >= 0 and 20 >= _root.wantgoo)
   {
      _root.currentx = oriupx[_root.flys.wantgo];
      _root.currenty = oriupy[_root.flys.wantgo];
   }
   else
   {
      _root.currentx = unupx[_root.flys.wantgo];
      _root.currenty = unupy[_root.flys.wantgo];
   }
}
else if(_root.nowfloor == _root.wantgoo)
{
   if(_root.wantgoo >= 0 and 20 >= _root.wantgoo)
   {
      _root.currentx = oriupx[_root.flys.wantgo];
      _root.currenty = oriupy[_root.flys.wantgo];
   }
   else
   {
      _root.currentx = undnx[_root.flys.wantgo];
      _root.currenty = undny[_root.flys.wantgo];
   }
}
