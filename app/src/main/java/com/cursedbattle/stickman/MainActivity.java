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
        Paint p = new Paint(3);
        Random random = new Random();
        long last = System.currentTimeMillis();
        float px=.25f, ex=.75f, hp=100, ehp=100, enemyMax=100, energy=0, attack=0, enemyAttack=0, flash=0, botDamage=9, botSpeed=1;
        String[] botNames={"Махито","Дзюнпэй","Тодо","Нанами","Мэгуми","Чосо","Дзёго","Сукуна"};
        String botName="Махито"; int lastBot=-1;
        boolean left=false, right=false;
        int wins=0, stage=1;
        float W=1,H=1;
        Arena(Context c) { super(c); chooseBot(); }
        void chooseBot() {
            int n; do { n=random.nextInt(botNames.length); } while(n==lastBot && botNames.length>1);
            lastBot=n; botName=botNames[n];
            int tier=random.nextInt(3);
            enemyMax=75+random.nextInt(36)+tier*18; ehp=enemyMax;
            botDamage=6+tier*3+random.nextInt(4); botSpeed=.75f+tier*.22f+random.nextFloat()*.18f;
        }
        void color(int c) { p.setColor(c); p.setStyle(Paint.Style.FILL); }
        void label(Canvas c,String s,float x,float y,float size,int col) {
            color(col); p.setTypeface(Typeface.create("sans-serif-black",Typeface.BOLD));
            p.setTextSize(size); c.drawText(s,x,y,p);
        }
        void bar(Canvas c,float x,float y,float w,float v,int col) {
            color(0xff29283e); c.drawRoundRect(x,y,x+w,y+H*.025f,8,8,p);
            color(col); c.drawRoundRect(x,y,x+w*Math.max(0,Math.min(1,v)),y+H*.025f,8,8,p);
        }
        void line(Canvas c,float x1,float y1,float x2,float y2,float sw,int col) {
            color(col); p.setStrokeWidth(sw); p.setStrokeCap(Paint.Cap.ROUND); c.drawLine(x1,y1,x2,y2,p);
        }
        void fighter(Canvas c,float x,boolean hero,boolean hit) {
            float y=H*.78f, s=H*.23f; int suit=hero?0xffe64b63:0xff392d58;
            color(0x66000000); c.drawOval(x-s*.4f,y,x+s*.4f,y+s*.08f,p);
            line(c,x,y-s*.72f,x,y-s*.3f,s*.12f,suit);
            line(c,x,y-s*.3f,x-s*.18f,y,s*.1f,0xffd6d8e8);
            line(c,x,y-s*.3f,x+s*.19f,y,s*.1f,0xffd6d8e8);
            line(c,x,y-s*.65f,x-s*.25f,y-s*.43f,s*.09f,suit);
            line(c,x,y-s*.65f,x+s*.27f,y-s*.5f,s*.09f,suit);
            color(0xffffc49c); c.drawCircle(x,y-s*.91f,s*.18f,p);
            color(hero?0xffed6a4d:0xff171522);
            Path hair=new Path(); hair.moveTo(x-s*.18f,y-s*.96f); hair.lineTo(x-s*.1f,y-s*1.16f);
            hair.lineTo(x,y-s*1.04f); hair.lineTo(x+s*.12f,y-s*1.15f);
            hair.lineTo(x+s*.19f,y-s*.94f); hair.close(); c.drawPath(hair,p);
            if(hit) { color(0x99fff0a0); c.drawCircle(x+(hero?1:-1)*s*.28f,y-s*.6f,s*.22f,p); }
        }
        void button(Canvas c,float x,float y,float w,float h,String t) {
            color(0xdd302d50); c.drawRoundRect(x,y,x+w,y+h,16,16,p);
            p.setStyle(Paint.Style.STROKE); p.setStrokeWidth(3); p.setColor(0xff9a82dc);
            c.drawRoundRect(x,y,x+w,y+h,16,16,p); p.setStyle(Paint.Style.FILL);
            p.setTextAlign(Paint.Align.CENTER); label(c,t,x+w/2,y+h*.65f,h*.3f,0xffffffff);
            p.setTextAlign(Paint.Align.LEFT);
        }
        void reset() { hp=100; energy=0; px=.25f; ex=.75f; attack=enemyAttack=0; flash=0; chooseBot(); }
        void update(float dt) {
            if(hp<=0 || ehp<=0) return;
            if(left) px=Math.max(.08f,px-dt*.55f);
            if(right) px=Math.min(.55f,px+dt*.55f);
            if(attack>0) { attack-=dt; if(attack<.12f && attack+dt>=.12f && Math.abs(ex-px)<.34f) { ehp-=18; energy=Math.min(100,energy+16); flash=.08f; } }
            if(enemyAttack>0) { enemyAttack-=dt; if(enemyAttack<.12f && enemyAttack+dt>=.12f && Math.abs(ex-px)<.34f) hp-=botDamage; }
            if(flash>0) flash-=dt;
            if(Math.abs(ex-px)>.27f) ex-=Math.signum(ex-px)*dt*.12f;
            else if(random.nextFloat()<dt*.55f*botSpeed) enemyAttack=.35f;
        }
        @Override protected void onDraw(Canvas c) {
            W=getWidth(); H=getHeight(); if(W<1||H<1)return;
            long now=System.currentTimeMillis(); float dt=Math.min(.04f,(now-last)/1000f); last=now; update(dt);
            color(0xff101326); c.drawRect(0,0,W,H,p);
            color(0xff1a1e39); Path bg=new Path(); bg.moveTo(0,H*.57f); bg.lineTo(W*.22f,H*.25f);
            bg.lineTo(W*.38f,H*.57f); bg.lineTo(W*.6f,H*.2f); bg.lineTo(W*.82f,H*.57f);
            bg.lineTo(W,H*.35f); bg.lineTo(W,H); bg.lineTo(0,H); bg.close(); c.drawPath(bg,p);
            color(0xff28233f); c.drawRect(0,H*.79f,W,H,p);
            label(c,"YUJI ITADORI",W*.05f,H*.09f,H*.045f,0xffffffff);
            label(c,"CURSED ENERGY",W*.05f,H*.16f,H*.023f,0xffb7a7ff);
            bar(c,W*.05f,H*.19f,W*.28f,hp/100,0xffed4767);
            bar(c,W*.05f,H*.225f,W*.28f,energy/100,0xff8d62ff);
            label(c,botName.toUpperCase()+"  "+stage,W*.63f,H*.09f,H*.035f,0xffffffff);
            bar(c,W*.68f,H*.14f,W*.27f,ehp/enemyMax,0xffff8a45);
            label(c,"WINS: "+wins,W*.45f,H*.09f,H*.03f,0xfff5d477);
            fighter(c,px*W,true,attack>0); fighter(c,ex*W,false,enemyAttack>0);
            if(attack>0) { color(0x99a86bff); c.drawCircle(px*W+W*.07f,H*.58f,H*.075f,p); }
            if(flash>0) { color(0x66ffffff); c.drawRect(0,0,W,H,p); }
            if(hp<=0||ehp<=0) label(c,ehp<=0?"VICTORY!":"DEFEAT",W*.4f,H*.38f,H*.09f,0xffffdc65);
            button(c,W*.05f,H*.84f,W*.13f,H*.12f,"LEFT");
            button(c,W*.20f,H*.84f,W*.13f,H*.12f,"RIGHT");
            button(c,W*.60f,H*.84f,W*.12f,H*.12f,"HIT");
            button(c,W*.74f,H*.84f,W*.10f,H*.12f,"DASH");
            button(c,W*.86f,H*.84f,W*.12f,H*.12f,"SKILL");
            if(hp<=0||ehp<=0) button(c,W*.4f,H*.55f,W*.2f,H*.1f,"RETRY");
            postInvalidateDelayed(16);
        }
        @Override public boolean onTouchEvent(MotionEvent e) {
            float x=e.getX(), y=e.getY(); int a=e.getActionMasked();
            if(a==MotionEvent.ACTION_UP||a==MotionEvent.ACTION_CANCEL) { left=right=false; return true; }
            if(a==MotionEvent.ACTION_DOWN||a==MotionEvent.ACTION_POINTER_DOWN) {
                if((hp<=0||ehp<=0)&&y>H*.5f&&x>W*.35f&&x<W*.65f) {
                    if(ehp<=0) { wins++; stage++; } reset(); return true;
                }
                if(y>H*.8f) {
                    if(x<W*.18f) left=true;
                    else if(x<W*.36f) right=true;
                    else if(x>W*.58f&&x<W*.73f) { if(attack<=0) attack=.28f; }
                    else if(x>W*.73f&&x<W*.85f) { px=Math.min(.57f,px+.12f); energy=Math.min(100,energy+5); }
                    else if(x>W*.85f&&energy>=35) { energy-=35; ehp-=32; flash=.18f; }
                }
            }
            return true;
        }
    }
}
