package com.cursedbattle.stickman;

import android.app.Activity;
import android.os.Bundle;
import android.view.*;
import android.graphics.*;
import android.content.Context;
import java.util.Random;

public class MainActivity extends Activity {
    @Override public void onCreate(Bundle b) {
        super.onCreate(b);
        getWindow().getDecorView().setSystemUiVisibility(5894 | 1024 | 512 | 4096);
        setContentView(new Arena(this));
    }

    static class Arena extends View {
        final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        final Random random = new Random();

        final String[] names = {
            "ЮДЗИ ИТАДОРИ", "МЭГУМИ ФУШИГУРО", "НОБАРА КУГИСАКИ",
            "САТОРУ ГОДЗЁ", "КЭНТО НАНАМИ", "АОИ ТОДО",
            "МАХИТО", "РЁМЭН СУКУНА", "ЮТА ОККОЦУ",
            "ЧОСО", "ТОДЗИ ФУШИГУРО", "ДЗЮНПЭЙ"
        };
        final String[] styles = {
            "Рукопашный бой", "Сикигами", "Гвозди и молоток",
            "Безграничность", "Техника отношения", "Обмен местами",
            "Преображение душ", "Рассечение", "Меч и Рика",
            "Кровавая техника", "Сверхчеловеческая сила", "Ядовитая медуза"
        };
        // HP, сила, скорость, техника. Значения игровые, для баланса.
        final int[][] stats = {
            {86,88,88,76}, {78,82,78,94}, {72,84,80,88},
            {100,100,96,100}, {88,88,72,82}, {96,94,80,78},
            {92,94,90,98}, {100,100,98,100}, {94,92,90,98},
            {90,90,78,92}, {96,100,100,84}, {54,38,55,62}
        };
        final int[] colors = {
            0xffe85b58, 0xff44485e, 0xffdb8b58, 0xffe6e9f5,
            0xffb49a6c, 0xff6e7ea4, 0xff7c63a8, 0xffb52246,
            0xff6383bf, 0xff7f3f48, 0xffa6a6aa, 0xff5e9d8b
        };
        final String[] maps = {
            "ТОКИЙСКАЯ ШКОЛА", "ЛЕС КИОТО", "МОСТ ЯСОХАТИ",
            "СТАНЦИЯ СИБУЯ", "МЭЙДЗИ-ДЗИНГУМАЭ",
            "ИСПРАВИТЕЛЬНЫЙ ЦЕНТР", "КОЛОНИЯ СЭНДАЙ"
        };
        final String[] mapNotes = {
            "Тренировочная площадка магического колледжа",
            "Обмен между школами: Юдзи против Тодо",
            "Юдзи и Нобара против Эсо и Кэтидзу",
            "Подземная станция: битвы во время инцидента",
            "Юдзи против проклятия-Саранчи",
            "Миссия с проклятым утробой особого уровня",
            "Юта против колдунов и проклятий колонии"
        };

        int screen = 0; // 0 lobby, 1 characters, 2 maps, 3 battle
        int selected = 0, selectedMap = 0, opponent = 6;
        int wins = 0, stage = 1;
        float W=1, H=1, clock=0, last;
        float px=.25f, ex=.75f, playerHp=100, enemyHp=100, playerMax=100, enemyMax=100;
        float energy=0, playerAttack=0, enemyAttack=0, dash=0, hitFlash=0, botSpeed=1, botDamage=10;
        boolean left=false, right=false, playerHitDone=false, enemyHitDone=false;
        boolean resultShown=false;
        float pulse=0;

        Arena(Context c) { super(c); last=System.currentTimeMillis(); }
        int rankIndex(int i) {
            float a=(stats[i][0]+stats[i][1]+stats[i][2]+stats[i][3])/4f;
            if(a>=99) return 9;
            if(a>=95) return 8;
            if(a>=90) return 7;
            if(a>=84) return 6;
            if(a>=78) return 5;
            if(a>=70) return 4;
            if(a>=62) return 3;
            if(a>=54) return 2;
            if(a>=42) return 1;
            return 0;
        }
        String rank(int i) {
            String[] r={"F","E","D","C","B","A","S","SS","SSS","SSS+"};
            return r[rankIndex(i)];
        }
        void fill(int col) { p.setColor(col); p.setStyle(Paint.Style.FILL); }
        void round(Canvas c,float x,float y,float w,float h,float rad,int col) {
            fill(col); c.drawRoundRect(x*W,y*H,(x+w)*W,(y+h)*H,rad,rad,p);
        }
        void text(Canvas c,String s,float x,float y,float size,int col,Paint.Align align) {
            fill(col); p.setTypeface(Typeface.create("sans-serif-condensed",Typeface.BOLD));
            p.setTextAlign(align); p.setTextSize(size*H); c.drawText(s,x*W,y*H,p); p.setTextAlign(Paint.Align.LEFT);
        }
        void line(Canvas c,float x1,float y1,float x2,float y2,float sw,int col) {
            fill(col); p.setStrokeWidth(sw*H); p.setStrokeCap(Paint.Cap.ROUND);
            c.drawLine(x1*W,y1*H,x2*W,y2*H,p);
        }
        void button(Canvas c,float x,float y,float w,float h,String label,boolean active) {
            round(c,x,y,w,h,17,active?0xff6549a6:0xff26243d);
            p.setStyle(Paint.Style.STROKE); p.setStrokeWidth(2.2f); p.setColor(active?0xffffd477:0xff756b9a);
            c.drawRoundRect(x*W,y*H,(x+w)*W,(y+h)*H,17,17,p); p.setStyle(Paint.Style.FILL);
            text(c,label,x+w/2,y+h*.64f,H>0?Math.min(.033f,.56f*h):.03f,0xffffffff,Paint.Align.CENTER);
        }
        void panel(Canvas c,float x,float y,float w,float h) {
            round(c,x,y,w,h,18,0xe51a1b31);
            p.setStyle(Paint.Style.STROKE); p.setStrokeWidth(1.5f); p.setColor(0xff494361);
            c.drawRoundRect(x*W,y*H,(x+w)*W,(y+h)*H,18,18,p); p.setStyle(Paint.Style.FILL);
        }
        void bar(Canvas c,float x,float y,float w,float h,float value,int color) {
            round(c,x,y,w,h,8,0xff3b3851);
            round(c,x,y,w*Math.max(0,Math.min(1,value)),h,8,color);
        }
        boolean hit(float x,float y,float rx,float ry,float rw,float rh) {
            float nx=x/W, ny=y/H; return nx>=rx && nx<=rx+rw && ny>=ry && ny<=ry+rh;
        }
        void header(Canvas c,String title,String sub) {
            text(c,title,.045f,.095f,.052f,0xffffffff,Paint.Align.LEFT);
            text(c,sub,.047f,.145f,.022f,0xffaaa4c6,Paint.Align.LEFT);
        }

        @Override protected void onDraw(Canvas c) {
            W=getWidth(); H=getHeight(); if(W<1||H<1)return;
            long now=System.currentTimeMillis(); float dt=Math.min(.045f,(now-last)/1000f); last=now; clock+=dt; pulse+=dt;
            if(screen==3) updateBattle(dt);
            if(screen==0) drawLobby(c);
            else if(screen==1) drawCharacters(c);
            else if(screen==2) drawMaps(c);
            else drawBattle(c);
            postInvalidateDelayed(16);
        }

        void drawLobby(Canvas c) {
            fill(0xff101222); c.drawRect(0,0,W,H,p);
            drawLobbyBackdrop(c);
            text(c,"JUJUTSU",.075f,.18f,.105f,0xffffffff,Paint.Align.LEFT);
            text(c,"STICKMAN  BATTLES",.08f,.245f,.047f,0xffc7a8ff,Paint.Align.LEFT);
            text(c,"ПРОКЛЯТАЯ ЭНЕРГИЯ ЖДЁТ ТЕБЯ",.085f,.30f,.023f,0xffb8b2cd,Paint.Align.LEFT);
            button(c,.08f,.43f,.31f,.105f,"БОЙ С БОТОМ",true);
            button(c,.08f,.565f,.31f,.095f,"ВЫБРАТЬ ПЕРСОНАЖА",false);
            button(c,.08f,.69f,.31f,.095f,"ВЫБРАТЬ КАРТУ",false);
            panel(c,.60f,.18f,.32f,.64f);
            drawFighter(c,.76f,.75f,selected,true,false,clock);
            text(c,names[selected],.76f,.30f,.034f,0xffffffff,Paint.Align.CENTER);
            text(c,"РАНГ  "+rank(selected),.76f,.355f,.03f,0xffffd477,Paint.Align.CENTER);
            text(c,"ПОБЕДЫ: "+wins+"     СЕРИЯ: "+stage,.76f,.76f,.026f,0xffc9c4df,Paint.Align.CENTER);
            text(c,"ТВОЙ БОЕЦ",.76f,.23f,.022f,0xffaaa4c6,Paint.Align.CENTER);
            text(c,"Выбери бойца, арену и побеждай ботов",.08f,.91f,.025f,0xff928daa,Paint.Align.LEFT);
        }
        void drawLobbyBackdrop(Canvas c) {
            fill(0xff171a30); c.drawRect(0,0,W,H,p);
            fill(0xff252746);
            Path mountain=new Path(); mountain.moveTo(0,.78f*H); mountain.lineTo(.18f*W,.42f*H);
            mountain.lineTo(.35f*W,.77f*H); mountain.lineTo(.54f*W,.36f*H);
            mountain.lineTo(.72f*W,.78f*H); mountain.lineTo(W,.48f*H); mountain.lineTo(W,H); mountain.lineTo(0,H); mountain.close();
            c.drawPath(mountain,p);
            for(int i=0;i<8;i++) {
                float x=(.42f+i*.075f)*W, h=(.12f+(i%3)*.06f)*H;
                fill(0xff20233a); c.drawRect(x,H*.58f-h,x+W*.045f,H*.78f,p);
                fill(0xff8e75bc); for(int j=0;j<3;j++) c.drawRect(x+W*.01f+j*W*.012f,H*.62f-h*.6f,x+W*.017f+j*W*.012f,H*.64f-h*.6f,p);
            }
        }

        void drawCharacters(Canvas c) {
            fill(0xff111426); c.drawRect(0,0,W,H,p);
            header(c,"ВЫБОР ПЕРСОНАЖА","Выбери бойца и изучи его игровые характеристики");
            panel(c,.04f,.19f,.32f,.68f);
            drawFighter(c,.20f,.75f,selected,true,false,clock);
            text(c,names[selected],.20f,.30f,.034f,0xffffffff,Paint.Align.CENTER);
            text(c,styles[selected],.20f,.35f,.024f,0xffc0b9d8,Paint.Align.CENTER);
            text(c,"РАНГ  "+rank(selected),.20f,.43f,.044f,0xffffd477,Paint.Align.CENTER);
            panel(c,.40f,.19f,.56f,.48f);
            text(c,"ХАРАКТЕРИСТИКИ",.45f,.27f,.032f,0xffffffff,Paint.Align.LEFT);
            String[] sn={"ЗДОРОВЬЕ","СИЛА","СКОРОСТЬ","ТЕХНИКА"};
            for(int i=0;i<4;i++) {
                float y=.36f+i*.075f;
                text(c,sn[i],.45f,y,.024f,0xffc7c1dc,Paint.Align.LEFT);
                bar(c,.64f,y-.025f,.24f,.025f,stats[selected][i]/100f,new int[]{0xffe35a6c,0xffffa04c,0xff69c8ae,0xff9a78ef}[i]);
                text(c,""+stats[selected][i],.91f,y,.025f,0xffffffff,Paint.Align.RIGHT);
            }
            text(c,"ТЕХНИКА: "+styles[selected],.45f,.62f,.025f,0xffd5c6ff,Paint.Align.LEFT);
            panel(c,.40f,.71f,.56f,.16f);
            text(c,"БОЙЦЫ",.44f,.755f,.023f,0xffaaa4c6,Paint.Align.LEFT);
            text(c,"‹",.46f,.83f,.055f,0xffffffff,Paint.Align.CENTER);
            for(int i=0;i<names.length;i++) {
                float x=.50f+i*.038f;
                if(x>.89f) break;
                round(c,x,.785f,.032f,.055f,8,i==selected?0xff7154b0:0xff38354f);
                text(c,""+(i+1),x+.016f,.823f,.022f,0xffffffff,Paint.Align.CENTER);
            }
            text(c,"›",.92f,.83f,.055f,0xffffffff,Paint.Align.CENTER);
            button(c,.04f,.90f,.20f,.075f,"НАЗАД",false);
            button(c,.72f,.90f,.24f,.075f,"К ВЫБОРУ КАРТЫ",true);
        }

        void drawMaps(Canvas c) {
            fill(0xff111426); c.drawRect(0,0,W,H,p);
            header(c,"ВЫБОР АРЕНЫ","Места и сражения из событий аниме");
            for(int i=0;i<maps.length;i++) {
                int col=i%4, row=i/4;
                float x=.035f+col*.242f, y=.195f+row*.315f;
                float w=.222f, h=.285f;
                panel(c,x,y,w,h);
                if(i==selectedMap) {
                    p.setStyle(Paint.Style.STROKE); p.setStrokeWidth(3); p.setColor(0xffffd477);
                    c.drawRoundRect(x*W,y*H,(x+w)*W,(y+h)*H,18,18,p); p.setStyle(Paint.Style.FILL);
                }
                drawMapThumb(c,i,x+.012f,y+.014f,w-.024f,.145f);
                text(c,maps[i],x+w/2,y+.195f,.023f,i==selectedMap?0xffffd477:0xffffffff,Paint.Align.CENTER);
                text(c,mapNotes[i],x+w/2,y+.242f,.017f,0xffaaa5c2,Paint.Align.CENTER);
            }
            button(c,.04f,.86f,.18f,.085f,"НАЗАД",false);
            button(c,.75f,.86f,.21f,.085f,"НАЧАТЬ БОЙ",true);
            text(c,"АРЕНА "+(selectedMap+1)+" / "+maps.length,.50f,.91f,.022f,0xffaaa4c6,Paint.Align.CENTER);
        }

        void drawMapThumb(Canvas c,int map,float x,float y,float w,float h) {
            round(c,x,y,w,h,10,0xff292943);
            float bx=x*W, by=y*H, bw=w*W, bh=h*H;
            c.save(); c.clipRect(bx,by,bx+bw,by+bh);
            if(map==1) {
                fill(0xff294b43); c.drawRect(bx,by,bx+bw,by+bh,p);
                for(int i=0;i<7;i++) { float tx=bx+i*bw/6f; fill(0xff17372f); Path tr=new Path(); tr.moveTo(tx,by+bh*.78f);tr.lineTo(tx+bw*.09f,by+bh*.10f);tr.lineTo(tx+bw*.18f,by+bh*.78f);tr.close();c.drawPath(tr,p); }
                fill(0xff716044); c.drawRect(bx,by+bh*.79f,bx+bw,by+bh,p);
            } else if(map==2) {
                fill(0xff334a59);c.drawRect(bx,by,bx+bw,by+bh,p);
                fill(0xff7c6d62);c.drawRect(bx,by+bh*.38f,bx+bw,by+bh*.55f,p);
                fill(0xff423e43);c.drawRect(bx,by+bh*.57f,bx+bw,by+bh,p);
                for(int i=0;i<5;i++) line(c,(bx/W+i*bw/W/4f), (by/H+bh/H*.4f),(bx/W+i*bw/W/4f),(by/H+bh/H*.55f),.006f,0xffd0b38b);
            } else if(map==3 || map==4 || map==6) {
                fill(map==3?0xff26233e:0xff39485c);c.drawRect(bx,by,bx+bw,by+bh,p);
                for(int i=0;i<6;i++) {
                    float xx=bx+i*bw/6f, hh=bh*(.35f+(i%3)*.16f);
                    fill(0xff171b2d);c.drawRect(xx,by+bh-hh,xx+bw*.14f,by+bh*.75f,p);
                    fill(map==3?0xffa94c80:0xffe1b46c);
                    for(int j=0;j<2;j++) c.drawRect(xx+bw*.025f+j*bw*.05f,by+bh-hh*.7f,xx+bw*.045f+j*bw*.05f,by+bh-hh*.55f,p);
                }
                if(map==3||map==4) { fill(0xff171722);c.drawRect(bx,by+bh*.78f,bx+bw,by+bh,p); }
            } else {
                fill(map==5?0xff55515d:0xff374c54); c.drawRect(bx,by,bx+bw,by+bh,p);
                for(int i=0;i<4;i++) { fill(map==5?0xff393844:0xff5e776e); c.drawRect(bx+i*bw/4f,by+bh*.15f,bx+bw*.12f+i*bw/4f,by+bh*.86f,p); }
                fill(0xff292a38); c.drawRect(bx,by+bh*.78f,bx+bw,by+bh,p);
            }
            c.restore();
        }

        void chooseOpponent() {
            do { opponent=random.nextInt(names.length); } while(opponent==selected);
            botSpeed=.78f+random.nextFloat()*.48f;
            botDamage=6+stats[opponent][1]*.095f;
            enemyMax=stats[opponent][0]*1.65f;
            playerMax=stats[selected][0]*1.65f;
        }
        void startBattle() {
            chooseOpponent(); px=.23f; ex=.77f;
            playerHp=playerMax; enemyHp=enemyMax; energy=0;
            playerAttack=enemyAttack=dash=hitFlash=0;
            playerHitDone=enemyHitDone=false; left=right=false; screen=3;
        }
        void updateBattle(float dt) {
            if(playerHp<=0 || enemyHp<=0) return;
            float speed=.43f+stats[selected][2]*.004f;
            if(left) px=Math.max(.06f,px-dt*speed);
            if(right) px=Math.min(.61f,px+dt*speed);
            if(dash>0) { px=Math.min(.72f,px+dt*.85f); dash-=dt; }
            float distance=Math.abs(ex-px);
            if(distance>.30f) ex-=Math.signum(ex-px)*dt*(.12f+botSpeed*.10f);
            else if(enemyAttack<=0 && random.nextFloat()<dt*(.75f+botSpeed*.35f)) {
                enemyAttack=.38f; enemyHitDone=false;
            }
            if(playerAttack>0) {
                float before=playerAttack; playerAttack-=dt;
                if(!playerHitDone && before>.17f && playerAttack<=.17f) {
                    if(Math.abs(ex-px)<.38f) {
                        float damage=8+stats[selected][1]*.115f;
                        if(energy>=100) damage*=1.25f;
                        enemyHp=Math.max(0,enemyHp-damage);
                        energy=Math.min(100,energy+14); hitFlash=.15f;
                    }
                    playerHitDone=true;
                }
            }
            if(enemyAttack>0) {
                float before=enemyAttack; enemyAttack-=dt;
                if(!enemyHitDone && before>.14f && enemyAttack<=.14f) {
                    if(Math.abs(ex-px)<.38f) {
                        playerHp=Math.max(0,playerHp-botDamage);
                        hitFlash=.12f;
                    }
                    enemyHitDone=true;
                }
            }
            if(hitFlash>0) hitFlash-=dt;
        }

        void drawBattle(Canvas c) {
            drawArena(c,selectedMap);
            // HUD
            round(c,.025f,.025f,.36f,.15f,14,0xd91b1a2c);
            round(c,.615f,.025f,.36f,.15f,14,0xd91b1a2c);
            text(c,names[selected]+"  ["+rank(selected)+"]",.045f,.073f,.027f,0xffffffff,Paint.Align.LEFT);
            text(c,names[opponent]+"  ["+rank(opponent)+"]",.955f,.073f,.027f,0xffffffff,Paint.Align.RIGHT);
            bar(c,.045f,.095f,.31f,.025f,playerHp/playerMax,0xffe45068);
            bar(c,.645f,.095f,.31f,.025f,enemyHp/enemyMax,0xffff984e);
            text(c,"ПРОКЛЯТАЯ ЭНЕРГИЯ",.045f,.145f,.017f,0xffc4aaff,Paint.Align.LEFT);
            bar(c,.20f,.128f,.15f,.018f,energy/100f,0xff9870f5);
            text(c,"ПОБЕДЫ "+wins+"  •  БОЙ "+stage,.50f,.07f,.023f,0xffffdf93,Paint.Align.CENTER);

            float floor=.79f;
            drawFighter(c,px,floor,selected,true,playerAttack>0||dash>0,clock);
            drawFighter(c,ex,floor,opponent,false,enemyAttack>0,clock);
            if(playerAttack>0) {
                fill(0x887f68ff); c.drawCircle((px+.10f)*W,(floor-.16f)*H,H*.065f,p);
                fill(0x55d7d0ff); c.drawCircle((px+.10f)*W,(floor-.16f)*H,H*.095f,p);
            }
            if(hitFlash>0) { fill(0x33ffffff); c.drawRect(0,0,W,H,p); }
            // Controls
            button(c,.025f,.85f,.12f,.115f,"◀",false);
            button(c,.155f,.85f,.12f,.115f,"▶",false);
            button(c,.565f,.85f,.12f,.115f,"УДАР",true);
            button(c,.695f,.85f,.12f,.115f,"РЫВОК",false);
            button(c,.825f,.85f,.15f,.115f,"ТЕХНИКА",energy>=35);
            button(c,.025f,.025f,.085f,.055f,"ВЫХОД",false);
            if(playerHp<=0 || enemyHp<=0) drawResultOverlay(c);
        }

        void drawResultOverlay(Canvas c) {
            fill(0xaa080913); c.drawRect(0,0,W,H,p);
            panel(c,.30f,.25f,.40f,.50f);
            boolean win=enemyHp<=0;
            text(c,win?"ПОБЕДА!":"ПОРАЖЕНИЕ",.50f,.39f,.075f,win?0xffffd477:0xffff7082,Paint.Align.CENTER);
            text(c,win?"Ты победил "+names[opponent]:"Тебя победил "+names[opponent],.50f,.48f,.029f,0xffffffff,Paint.Align.CENTER);
            text(c,"РАНГ БОЙЦА: "+rank(selected)+"     ПОБЕДЫ: "+wins,.50f,.55f,.025f,0xffc8c0df,Paint.Align.CENTER);
            button(c,.34f,.62f,.16f,.09f,"ЕЩЁ БОЙ",true);
            button(c,.52f,.62f,.14f,.09f,"В ЛОББИ",false);
        }

        void drawArena(Canvas c,int map) {
            int sky=map==3?0xff17182e:(map==1?0xff1d403b:0xff202840);
            fill(sky); c.drawRect(0,0,W,H,p);
            if(map==0) {
                fill(0xff34445f); Path hills=new Path();hills.moveTo(0,.62f*H);hills.lineTo(.25f*W,.28f*H);hills.lineTo(.48f*W,.62f*H);hills.lineTo(.72f*W,.3f*H);hills.lineTo(W,.62f*H);hills.lineTo(W,H);hills.lineTo(0,H);hills.close();c.drawPath(hills,p);
                fill(0xff37354b); c.drawRect(.04f*W,.4f*H,.20f*W,.76f*H,p); c.drawRect(.80f*W,.42f*H,.95f*W,.76f*H,p);
                fill(0xffb58b70); c.drawRect(0,.77f*H,W,H,p);
            } else if(map==1) {
                fill(0xff183c32); c.drawRect(0,0,W,H,p);
                for(int i=0;i<13;i++) { float x=i*W/12f; fill(i%2==0?0xff102f28:0xff214b3a); c.drawRect(x,.30f*H,x+.045f*W,.79f*H,p); fill(0xff214b38); c.drawCircle(x+.02f*W,.30f*H,.11f*H,p); }
                fill(0xff76634a); c.drawRect(0,.78f*H,W,H,p);
            } else if(map==2) {
                fill(0xff263c50); c.drawRect(0,.57f*H,W,.80f*H,p);
                fill(0xff8c8176); c.drawRect(0,.40f*H,W,.54f*H,p);
                fill(0xff504e5a); c.drawRect(0,.55f*H,W,.80f*H,p);
                for(int i=0;i<7;i++) line(c,i/6f,.40f,(i/6f),.54f,.012f,0xffc6b6a1);
                fill(0xff6c5a51); c.drawRect(0,.80f*H,W,H,p);
            } else if(map==3 || map==6) {
                fill(map==3?0xff24223e:0xff364254); c.drawRect(0,0,W,H,p);
                for(int i=0;i<12;i++) {
                    float x=i*W/11f, hh=(.28f+(i%4)*.11f)*H;
                    fill(0xff171b2d); c.drawRect(x,.70f*H-hh,x+.085f*W,.70f*H,p);
                    fill(map==3?0xffd44f87:0xffbb9a66);
                    for(int j=0;j<3;j++) c.drawRect(x+.02f*W,.40f*H+j*.07f*H,x+.035f*W,.43f*H+j*.07f*H,p);
                }
                fill(0xff33313a); c.drawRect(0,.72f*H,W,H,p);
                if(map==3) { fill(0xff673a70); c.drawRect(.25f*W,.30f*H,.49f*W,.37f*H,p); text(c,"SHIBUYA",.37f,.35f,.035f,0xffffffff,Paint.Align.CENTER); }
            } else if(map==4) {
                fill(0xff30384d); c.drawRect(0,0,W,H,p);
                fill(0xff596176); c.drawRect(0,.58f*H,W,.68f*H,p);
                fill(0xff20202d); c.drawRect(0,.70f*H,W,H,p);
                line(c,0,.70f,1,.70f,.01f,0xffa9a8b8); line(c,0,.80f,1,.80f,.01f,0xffa9a8b8);
                for(int i=0;i<8;i++) { fill(0xffb3a77c); c.drawRect(i*.15f*W,.30f*H,(i*.15f+.02f)*W,.58f*H,p); }
            } else {
                fill(0xff454454); c.drawRect(0,0,W,H,p);
                for(int i=0;i<5;i++) { fill(0xff30313f); c.drawRect(i*.22f*W,.12f*H,(i*.22f+.16f)*W,.78f*H,p); fill(0xff857e7a); c.drawRect((i*.22f+.03f)*W,.25f*H,(i*.22f+.13f)*W,.29f*H,p); }
                fill(0xff292b39); c.drawRect(0,.78f*H,W,H,p);
            }
            fill(0x77000000); c.drawRect(0,.78f*H,W,.80f*H,p);
            text(c,maps[map],.5f,.22f,.035f,0x88ffffff,Paint.Align.CENTER);
        }

        void drawFighter(Canvas c,float nx,float floor,int id,boolean hero,boolean attacking,float time) {
            float x=nx*W, ground=floor*H, s=H*.27f;
            float walk=(float)Math.sin(time*10+(hero?0:1.6f))*.22f;
            if(Math.abs(ex-px)<.34f) walk*=.25f;
            float bob=(float)Math.abs(Math.sin(time*10))*H*.008f;
            if(attacking) { x+=(hero?1:-1)*H*.045f; bob-=H*.015f; }
            // shadow
            fill(0x66000000); c.drawOval(x-s*.42f,ground+H*.005f,x+s*.42f,ground+H*.065f,p);
            // aura and dash motion
            if(attacking) {
                fill(hero?0x447f6aff:0x44ff7744); c.drawCircle(x,ground-s*.52f,s*.70f,p);
                if(dash>0 && hero) for(int i=1;i<=3;i++) line(c,nx-i*.025f,floor-.2f,nx-i*.05f,floor-.2f,.012f,0x887b6aff);
            }
            int suit=colors[id], skin=0xffffc49c;
            float torsoY=ground-s*.68f+bob;
            line(c,x/W,torsoY/H,(x-s*.10f)/W,(ground-s*.30f)/H,.105f,suit);
            // legs animate
            float legA=walk*(attacking?-.4f:1f);
            line(c,x/W,(ground-s*.31f)/H,(x-s*.15f+legA*s)/W,(ground-s*.02f)/H,.075f,0xffd1d2de);
            line(c,x/W,(ground-s*.31f)/H,(x+s*.16f-legA*s)/W,ground/H,.075f,0xffd1d2de);
            // arms
            float armSwing=walk*s*.75f;
            line(c,x/W,(ground-s*.62f+bob)/H,(x-s*.24f-armSwing)/W,(ground-s*.40f)/H,.062f,suit);
            float handX=x+s*.28f+armSwing;
            float handY=ground-s*.43f;
            if(attacking) { handX=x+(hero?1:-1)*s*.55f; handY=ground-s*.62f; }
            line(c,x/W,(ground-s*.62f+bob)/H,handX/W,handY/H,.065f,suit);
            fill(skin); c.drawCircle(handX,handY,H*.018f,p);
            // head and hair silhouette
            fill(skin); c.drawCircle(x,ground-s*.86f+bob,H*.047f,p);
            fill(id==3?0xffe5e9ef:(id==6?0xff8e81b2:(id==7?0xff35172a:(id==0?0xffdd654d:0xff20202b))));
            Path hair=new Path();
            hair.moveTo(x-s*.17f,ground-s*.88f+bob); hair.lineTo(x-s*.15f,ground-s*1.10f+bob);
            hair.lineTo(x-s*.02f,ground-s*1.02f+bob); hair.lineTo(x+s*.07f,ground-s*1.13f+bob);
            hair.lineTo(x+s*.19f,ground-s*.92f+bob); hair.lineTo(x+s*.12f,ground-s*.82f+bob); hair.close(); c.drawPath(hair,p);
            if(id==3) { fill(0xff171727); c.drawRoundRect(x-s*.17f,ground-s*.91f+bob,x+s*.17f,ground-s*.84f+bob,8,8,p); }
            if(id==7) { fill(0xffd94e64); line(c,x/W,(ground-s*.91f)/H,(x+s*.18f)/W,(ground-s*.88f)/H,.015f,0xffd94e64); }
            if(attacking) {
                fill(0x88ffffff); c.drawCircle(x+(hero?1:-1)*s*.48f,ground-s*.60f,s*.16f,p);
            }
        }

        @Override public boolean onTouchEvent(MotionEvent e) {
            float x=e.getX(), y=e.getY(); int a=e.getActionMasked();
            if(a==MotionEvent.ACTION_UP || a==MotionEvent.ACTION_CANCEL) { left=right=false; return true; }
            if(a!=MotionEvent.ACTION_DOWN && a!=MotionEvent.ACTION_POINTER_DOWN) return true;
            if(screen==0) {
                if(hit(x,y,.08f,.43f,.31f,.105f)) { screen=2; }
                else if(hit(x,y,.08f,.565f,.31f,.095f)) screen=1;
                else if(hit(x,y,.08f,.69f,.31f,.095f)) screen=2;
            } else if(screen==1) {
                if(hit(x,y,.04f,.90f,.20f,.075f)) screen=0;
                else if(hit(x,y,.72f,.90f,.24f,.075f)) screen=2;
                else if(hit(x,y,.43f,.77f,.07f,.12f)) selected=(selected+names.length-1)%names.length;
                else if(hit(x,y,.88f,.77f,.08f,.12f)) selected=(selected+1)%names.length;
                else if(y/H>.78f && y/H<.86f && x/W>=.50f && x/W<.90f) {
                    int n=(int)((x/W-.50f)/.038f); if(n>=0 && n<names.length && .50f+n*.038f<.90f) selected=n;
                }
            } else if(screen==2) {
                if(hit(x,y,.04f,.86f,.18f,.085f)) screen=1;
                else if(hit(x,y,.75f,.86f,.21f,.085f)) startBattle();
                else {
                    for(int i=0;i<maps.length;i++) {
                        int col=i%4,row=i/4; float mx=.035f+col*.242f,my=.195f+row*.315f;
                        if(hit(x,y,mx,my,.222f,.285f)) selectedMap=i;
                    }
                }
            } else if(screen==3) {
                if(playerHp<=0 || enemyHp<=0) {
                    if(hit(x,y,.34f,.62f,.16f,.09f)) {
                        if(enemyHp<=0) { wins++; stage++; }
                        startBattle();
                    } else if(hit(x,y,.52f,.62f,.14f,.09f)) screen=0;
                } else if(hit(x,y,.025f,.025f,.085f,.055f)) screen=0;
                else if(hit(x,y,.025f,.85f,.12f,.115f)) left=true;
                else if(hit(x,y,.155f,.85f,.12f,.115f)) right=true;
                else if(hit(x,y,.565f,.85f,.12f,.115f)) { if(playerAttack<=0) { playerAttack=.32f; playerHitDone=false; } }
                else if(hit(x,y,.695f,.85f,.12f,.115f)) { dash=.16f; energy=Math.min(100,energy+6); }
                else if(hit(x,y,.825f,.85f,.15f,.115f) && energy>=35) {
                    energy-=35; enemyHp=Math.max(0,enemyHp-(20+stats[selected][3]*.22f)); hitFlash=.2f;
                }
            }
            invalidate(); return true;
        }
    }
}