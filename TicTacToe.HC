#define CELL		96
#define GRID_T		4
#define BOARD_PX	(3*CELL+2*GRID_T)
#define FRAME		11
#define PAD		10
#define HEADER_H	36

#define EMPTY		0
#define MARK_X		1
#define MARK_O		2
#define RESULT_DRAW	3

#define HUMAN_MARK	MARK_X
#define CPU_MARK	MARK_O

#define GS_TITLE	0
#define GS_PLAY		1
#define GS_OVER		2

#define LCD_BG		LTGREEN
#define LCD_LINE	GREEN
#define LCD_INK		BLACK

I64 win_lines[24]={
  0,1,2, 3,4,5, 6,7,8,
  0,3,6, 1,4,7, 2,5,8,
  0,4,8, 2,4,6
};

I64 board[9],scratch[9];
I64 game_state,turn,starter,cursor,result,win_line;
I64 wins_x,wins_o,draws;
Bool vs_cpu;
F64 cpu_time,round_over_time;

U0 SetPaletteRGB(I64 slot,I64 r,I64 g,I64 b)
{
  CBGR48 bgr;
  MemSet(&bgr,0,sizeof(CBGR48));
  bgr.r=r*0x101;
  bgr.g=g*0x101;
  bgr.b=b*0x101;
  GrPaletteColorSet(slot,bgr);
}

U0 SetLcdPalette()
{
  SetPaletteRGB(LCD_BG,  170,182,68);
  SetPaletteRGB(LCD_LINE,156,168,60);
  SetPaletteRGB(LCD_INK,  28, 30,14);
}

I64 Other(I64 mark)
{
  if (mark==MARK_X)
    return MARK_O;
  return MARK_X;
}

I64 Winner(I64 *b,I64 *line_out)
{
  I64 i,a;

  for (i=0;i<8;i++) {
    a=b[win_lines[i*3]];
    if (a && a==b[win_lines[i*3+1]] && a==b[win_lines[i*3+2]]) {
      if (line_out)
        *line_out=i;
      return a;
    }
  }
  for (i=0;i<9;i++)
    if (!b[i])
      return EMPTY;
  return RESULT_DRAW;
}

I64 Minimax(I64 *b,I64 who,I64 depth)
{
  I64 i,score,best,outcome;

  outcome=Winner(b,NULL);
  if (outcome==CPU_MARK)
    return 10-depth;
  if (outcome==HUMAN_MARK)
    return depth-10;
  if (outcome==RESULT_DRAW)
    return 0;

  if (who==CPU_MARK)
    best=-100;
  else
    best=100;

  for (i=0;i<9;i++) {
    if (!b[i]) {
      b[i]=who;
      score=Minimax(b,Other(who),depth+1);
      b[i]=EMPTY;
      if (who==CPU_MARK) {
        if (score>best)
          best=score;
      } else if (score<best)
        best=score;
    }
  }
  return best;
}

U0 NewRound(Bool swap_starter)
{
  MemSet(board,0,9*sizeof(I64));
  if (swap_starter)
    starter=Other(starter);
  turn=starter;
  cursor=4;
  result=EMPTY;
  win_line=-1;
  game_state=GS_PLAY;
  if (vs_cpu && turn==CPU_MARK)
    cpu_time=tS+0.5;
}

U0 PlaceMark(I64 cell)
{
  I64 line=-1;

  if (board[cell])
    return;
  board[cell]=turn;

  result=Winner(board,&line);
  if (result) {
    win_line=line;
    switch (result) {
      case MARK_X:      wins_x++; break;
      case MARK_O:      wins_o++; break;
      case RESULT_DRAW: draws++;  break;
    }
    game_state=GS_OVER;
    round_over_time=tS;
  } else {
    turn=Other(turn);
    if (vs_cpu && turn==CPU_MARK)
      cpu_time=tS+0.5;
  }
}

U0 CpuMove()
{
  I64 i,score,best=-100,choices[9],num=0;

  MemCpy(scratch,board,9*sizeof(I64));
  for (i=0;i<9;i++) {
    if (!scratch[i]) {
      scratch[i]=CPU_MARK;
      score=Minimax(scratch,HUMAN_MARK,1);
      scratch[i]=EMPTY;
      if (score>best) {
        best=score;
        num=0;
      }
      if (score==best)
        choices[num++]=i;
    }
  }
  if (num)
    PlaceMark(choices[RandU32%num]);
}

Bool HumanTurn()
{
  return game_state==GS_PLAY && !(vs_cpu && turn==CPU_MARK);
}

I64 TextWidth(U8 *s,I64 scale)
{
  return StrLen(s)*FONT_WIDTH*scale;
}

U0 DrawText(CDC *dc,I64 x,I64 y,U8 *s,I64 scale)
{
  I64 i,row,col,w=scale+scale/2;
  U64 glyph;

  for (i=0;s[i];i++) {
    glyph=text.font[s[i]];
    for (row=0;row<FONT_HEIGHT;row++)
      for (col=0;col<FONT_WIDTH;col++)
        if ((glyph>>(row*FONT_WIDTH+col))&1)
          GrRect(dc,x+(i*FONT_WIDTH+col)*scale,y+row*scale,w,scale);
  }
}

U0 DrawCentered(CDC *dc,I64 cx,I64 y,U8 *s,I64 scale)
{
  DrawText(dc,cx-TextWidth(s,scale)/2,y,s,scale);
}

U0 DrawRing(CDC *dc,I64 x,I64 y,I64 w,I64 h,I64 t)
{
  GrRect(dc,x,y,w,t);
  GrRect(dc,x,y+h-t,w,t);
  GrRect(dc,x,y,t,h);
  GrRect(dc,x+w-t,y,t,h);
}

U0 DrawMark(CDC *dc,I64 x,I64 y,I64 mark)
{
  I64 i,j,dx,dy,d2;
  Bool on;

  for (j=0;j<12;j++)
    for (i=0;i<12;i++) {
      dx=2*i-11;
      dy=2*j-11;
      if (mark==MARK_X) {
        on=(AbsI64(dx-dy)<=2 || AbsI64(dx+dy)<=2);
        if (AbsI64(dx)>9 || AbsI64(dy)>9)
          on=FALSE;
      } else {
        d2=dx*dx+dy*dy;
        on=(d2>=41 && d2<=92);
      }
      if (on)
        GrRect(dc,x+i*8+1,y+j*8+1,6,6);
    }
}

U0 DrawCursor(CDC *dc,I64 x,I64 y)
{
  I64 a=2,l=16,t=3,s=CELL-4;

  GrRect(dc,x+a,y+a,l,t);
  GrRect(dc,x+a,y+a,t,l);
  GrRect(dc,x+a+s-l,y+a,l,t);
  GrRect(dc,x+a+s-t,y+a,t,l);
  GrRect(dc,x+a,y+a+s-t,l,t);
  GrRect(dc,x+a,y+a+s-l,t,l);
  GrRect(dc,x+a+s-l,y+a+s-t,l,t);
  GrRect(dc,x+a+s-t,y+a+s-l,t,l);
}

Bool InWinLine(I64 cell)
{
  if (win_line<0)
    return FALSE;
  return cell==win_lines[win_line*3] ||
         cell==win_lines[win_line*3+1] ||
         cell==win_lines[win_line*3+2];
}

U0 DrawHeader(CDC *dc,I64 x,I64 y,I64 w)
{
  U8 buf[32];

  dc->color=LCD_INK;
  StrPrint(buf,"X %d",wins_x);
  DrawText(dc,x+2,y,buf,2);

  StrPrint(buf,"DRAW %d",draws);
  DrawCentered(dc,x+w/2,y,buf,2);

  StrPrint(buf,"O %d",wins_o);
  DrawText(dc,x+w-TextWidth(buf,2)-4,y,buf,2);
}

U0 DrawBoard(CDC *dc,I64 bx,I64 by,I64 w,I64 h)
{
  I64 i,y,gx=bx+FRAME+PAD,gy=by+FRAME+PAD,cx,cy;
  Bool blink=ToI64(tS*3)&1;

  dc->color=LCD_INK;
  DrawRing(dc,bx,by,w,h,3);
  DrawRing(dc,bx+6,by+6,w-12,h-12,2);

  dc->color=LCD_LINE;
  for (y=by+8;y<by+h-8;y+=3)
    GrRect(dc,bx+8,y,w-16,1);

  if (game_state==GS_TITLE)
    return;

  dc->color=LCD_INK;
  for (i=1;i<3;i++) {
    GrRect(dc,gx+i*CELL+(i-1)*GRID_T,gy,GRID_T,BOARD_PX);
    GrRect(dc,gx,gy+i*CELL+(i-1)*GRID_T,BOARD_PX,GRID_T);
  }

  for (i=0;i<9;i++) {
    cx=gx+(i%3)*(CELL+GRID_T);
    cy=gy+(i/3)*(CELL+GRID_T);
    if (board[i] && !(game_state==GS_OVER && InWinLine(i) && blink))
      DrawMark(dc,cx,cy,board[i]);
    if (i==cursor && HumanTurn)
      DrawCursor(dc,cx,cy);
  }
}

U0 DrawTitle(CDC *dc,I64 cx,I64 cy)
{
  dc->color=LCD_INK;
  DrawCentered(dc,cx,cy-80,"TIC TAC TOE",3);
  DrawCentered(dc,cx,cy-20,"1  PLAYER VS CPU",2);
  DrawCentered(dc,cx,cy+8,"2  TWO PLAYERS",2);
  if (ToI64(tS*2)&1)
    DrawCentered(dc,cx,cy+50,"PRESS 1 OR 2",1);
  DrawCentered(dc,cx,cy+80,"ARROWS MOVE  ENTER PLACE  ESC QUIT",1);
}

U0 DrawStatus(CDC *dc,I64 cx,I64 y)
{
  U8 buf[32];

  dc->color=LCD_INK;
  switch (game_state) {
    case GS_PLAY:
      if (vs_cpu && turn==CPU_MARK)
        StrPrint(buf,"CPU IS THINKING");
      else if (vs_cpu)
        StrPrint(buf,"YOUR MOVE");
      else if (turn==MARK_X)
        StrPrint(buf,"X TO MOVE");
      else
        StrPrint(buf,"O TO MOVE");
      DrawCentered(dc,cx,y,buf,2);
      break;

    case GS_OVER:
      if (result==RESULT_DRAW)
        StrPrint(buf,"DRAW");
      else if (vs_cpu && result==HUMAN_MARK)
        StrPrint(buf,"YOU WIN");
      else if (vs_cpu)
        StrPrint(buf,"CPU WINS");
      else if (result==MARK_X)
        StrPrint(buf,"X WINS");
      else
        StrPrint(buf,"O WINS");
      DrawCentered(dc,cx,y,buf,2);
      if (ToI64(tS*2)&1)
        DrawCentered(dc,cx,y+24,"PRESS ANY KEY",1);
      break;
  }
}

U0 DrawIt(CTask *task,CDC *dc)
{
  I64 w=BOARD_PX+2*(FRAME+PAD),h=w,bx,by;

  bx=(task->pix_width-w)/2;
  by=(task->pix_height-h-HEADER_H-44)/2+HEADER_H;

  dc->color=LCD_BG;
  GrRect(dc,0,0,task->pix_width,task->pix_height);

  DrawHeader(dc,bx,by-HEADER_H+10,w);
  DrawBoard(dc,bx,by,w,h);
  if (game_state==GS_TITLE)
    DrawTitle(dc,bx+w/2,by+h/2);
  else
    DrawStatus(dc,bx+w/2,by+h+12);
}

U0 MoveCursor(I64 dx,I64 dy)
{
  I64 x=cursor%3+dx,y=cursor/3+dy;

  if (x<0 || x>2 || y<0 || y>2)
    return;
  cursor=y*3+x;
}

U0 HandleKey(I64 ch,I64 sc)
{
  switch (game_state) {
    case GS_TITLE:
      if (ch=='1' || ch=='2') {
        vs_cpu=(ch=='1');
        wins_x=0;
        wins_o=0;
        draws=0;
        starter=MARK_X;
        NewRound(FALSE);
      }
      break;

    case GS_OVER:
      if (tS-round_over_time>0.4)
        NewRound(TRUE);
      break;

    case GS_PLAY:
      if (!HumanTurn)
        break;
      if (ch>='1' && ch<='9') {
        cursor=ch-'1';
        PlaceMark(cursor);
        break;
      }
      if (ch=='\n' || ch==' ') {
        PlaceMark(cursor);
        break;
      }
      switch (sc.u8[0]) {
        case SC_CURSOR_UP:    MoveCursor(0,-1); break;
        case SC_CURSOR_DOWN:  MoveCursor(0,1);  break;
        case SC_CURSOR_LEFT:  MoveCursor(-1,0); break;
        case SC_CURSOR_RIGHT: MoveCursor(1,0);  break;
      }
      switch (ToUpper(ch)) {
        case 'W': MoveCursor(0,-1); break;
        case 'S': MoveCursor(0,1);  break;
        case 'A': MoveCursor(-1,0); break;
        case 'D': MoveCursor(1,0);  break;
      }
      break;
  }
}

U0 TicTacToe()
{
  I64 ch,sc;
  Bool running=TRUE;

  SettingsPush;
  AutoComplete;
  WinBorder;
  WinMax;
  DocCursor;
  SetLcdPalette;
  Fs->text_attr=LCD_BG<<4+LCD_INK;
  DocClear;

  MemSet(board,0,9*sizeof(I64));
  win_line=-1;
  game_state=GS_TITLE;
  Fs->draw_it=&DrawIt;

  try {
    while (running) {
      while (ScanKey(&ch,&sc)) {
        if (ch==CH_ESC || ch==CH_SHIFT_ESC) {
          running=FALSE;
          break;
        }
        HandleKey(ch,sc);
      }
      if (game_state==GS_PLAY && vs_cpu && turn==CPU_MARK && tS>=cpu_time)
        CpuMove;
      Sleep(10);
    }
  } catch
    PutExcept;

  Fs->draw_it=NULL;
  DocClear;
  SettingsPop;
}

TicTacToe;
