package com.nthn.dumbahh;

import com.mojang.blaze3d.platform.NativeImage;
import com.mojang.blaze3d.systems.RenderSystem;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.entity.ItemRenderer;
import net.minecraft.resources.Identifier;

/** Tints the enchantment glint textures in place on the GPU; re-applies itself after resource reloads. */
public final class Glint {
    private Glint() {}
    private static final Identifier[] IDS={ItemRenderer.ENCHANTED_GLINT_ITEM,ItemRenderer.ENCHANTED_GLINT_ARMOR};
    private static final Object[] gpu=new Object[2];
    private static final int[] color=new int[2];
    public static void tick(Minecraft mc) {
        var cfg=ClientConfig.get();
        int target=Feature.GLINT.on()&&cfg.glintColor>0?(0xFF000000|Colors.rgb(cfg.glintColor)):0;
        for(int i=0;i<2;i++) {
            try {
                var tex=mc.getTextureManager().getTexture(IDS[i]);if(tex==null)continue;
                var g=tex.getTexture();if(g==null)continue;
                if(g==gpu[i]&&color[i]==target)continue;
                if(g!=gpu[i]&&target==0){gpu[i]=g;color[i]=0;continue;}   // fresh vanilla texture, nothing to do
                var res=mc.getResourceManager().getResource(IDS[i]);if(res.isEmpty())continue;
                try(var in=res.get().open();NativeImage img=NativeImage.read(in)) {
                    if(target!=0)tint(img,target);
                    RenderSystem.getDevice().createCommandEncoder().writeToTexture(g,img);
                }
                gpu[i]=g;color[i]=target;
            } catch(Throwable t) { gpu[i]=null;color[i]=target; }   // never crash the game over a glint tint
        }
    }
    private static void tint(NativeImage img,int rgb) {
        int w=img.getWidth(),h=img.getHeight();double max=1;
        for(int y=0;y<h;y++)for(int x=0;x<w;x++)max=Math.max(max,lum(img.getPixel(x,y)));
        int tr=(rgb>>16)&255,tg=(rgb>>8)&255,tb=rgb&255;
        for(int y=0;y<h;y++)for(int x=0;x<w;x++) {
            int p=img.getPixel(x,y);double k=lum(p)/max;
            img.setPixel(x,y,(p&0xFF000000)|((int)(tr*k)<<16)|((int)(tg*k)<<8)|(int)(tb*k));
        }
    }
    private static double lum(int p){return ((p>>16)&255)*.3+((p>>8)&255)*.59+(p&255)*.11;}
}
