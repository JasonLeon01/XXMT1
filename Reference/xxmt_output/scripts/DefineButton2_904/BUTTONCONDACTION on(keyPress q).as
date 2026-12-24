on(keyPress "q"){
   if(0 < inshp)
   {
      if(inshp < _root.hp)
      {
         _root.hp = this.inshp;
      }
      this.gotoAndStop(1);
      _root.control = 0;
   }
}
