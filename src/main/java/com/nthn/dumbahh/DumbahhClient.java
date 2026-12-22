package com.nthn.dumbahh;

import net.fabricmc.api.ClientModInitializer;
import net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientTickEvents;
import net.fabricmc.fabric.api.client.rendering.v1.hud.HudElementRegistry;
import net.fabricmc.fabric.api.event.player.AttackEntityCallback;
import net.minecraft.client.Minecraft;
import net.minecraft.resources.Identifier;
import net.minecraft.world.InteractionResult;
import java.util.ArrayDeque;

public final class DumbahhClient implements ClientModInitializer {
    public static double attackDistance=-1;
    public static float lastFov=70f;
    public static volatile boolean fullbright,noPumpkin,noFire;
    private static final ArrayDeque<Long> left=new ArrayDeque<>(),right=new ArrayDeque<>();
    private static long lastTick=System.nanoTime(),playNanos,stopwatchNanos;
    private static boolean timerRunning;
    private static double zoomBlend;
    private static boolean zoomHeld;
    private static double scrollZoomFov=25, smoothZoomFov=25;
    private static long lastFovTime=System.nanoTime();
    private static boolean wasInWorld;
    private static Boolean lastHitbox;
    // combo counter
    public static int combo;
    private static net.minecraft.world.entity.LivingEntity comboTarget,pendingTarget;
    private static int pendingHurt,lastSelfHurt;
    private static long pendingAt,comboAt;
    @Override public void onInitializeClient() {
        com.nthn.dumbahh.protection.IntegrityBootstrap.check();
        boolean approved = com.nthn.dumbahh.access.AccessControl.initialize();
        net.fabricmc.fabric.api.client.screen.v1.ScreenEvents.AFTER_INIT.register((mc,screen,w,h)->
            net.fabricmc.fabric.api.client.screen.v1.ScreenEvents.afterRender(screen).register(
                (s,g,mx,my,dt)->com.nthn.dumbahh.access.AccessControl.drawNotice(g)));
        if (!approved) return;
        ClientConfig.load();
        ClientTickEvents.END_CLIENT_TICK.register(DumbahhClient::tick);
        net.fabricmc.fabric.api.client.rendering.v1.world.WorldRenderEvents.END_MAIN.register(c->MoneyEffect.render(c.matrices()));
        net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientLifecycleEvents.CLIENT_STOPPING.register(c->MoneyEffect.close());
        net.fabricmc.fabric.api.client.rendering.v1.world.WorldRenderEvents.END_MAIN.register(c->WaypointBeams.render(c.matrices()));
        net.fabricmc.fabric.api.client.rendering.v1.world.WorldRenderEvents.END_MAIN.register(c->RealisticRain.render(c.matrices()));
        net.fabricmc.fabric.api.client.rendering.v1.world.WorldRenderEvents.END_MAIN.register(c->SnowFx.render(c.matrices()));
        net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientLifecycleEvents.CLIENT_STOPPING.register(c->SnowFx.close());
        net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientLifecycleEvents.CLIENT_STOPPING.register(c->RealisticRain.close());
        net.fabricmc.fabric.api.client.event.lifecycle.v1.ClientLifecycleEvents.CLIENT_STOPPING.register(c->WaypointBeams.close());
        HudElementRegistry.addLast(Identifier.fromNamespaceAndPath("dumbahh","hud"),(g,d)->{HudRenderer.partial=d.getGameTimeDeltaPartialTick(false);HudRenderer.render(g,false);});
        // Watermark on every screen (pause menu, multiplayer, loading, title, inventories...) except our own and chat.
        net.fabricmc.fabric.api.client.screen.v1.ScreenEvents.AFTER_INIT.register((mc,screen,w,h)->{
            if(screen instanceof com.nthn.dumbahh.ui.ClientScreen||screen instanceof com.nthn.dumbahh.ui.HudEditorScreen||screen instanceof net.minecraft.client.gui.screens.ChatScreen)return;
            net.fabricmc.fabric.api.client.screen.v1.ScreenEvents.afterRender(screen).register((s,g,mx,my,dt)->com.nthn.dumbahh.ui.Watermark.draw(g));
        });
        AttackEntityCallback.EVENT.register((p,w,h,e,hit)->{
            if (!com.nthn.dumbahh.access.AccessControl.allowed()) return InteractionResult.PASS;
            if(w.isClientSide() && p==Minecraft.getInstance().player) {
                if(e instanceof net.minecraft.world.entity.LivingEntity le){pendingTarget=le;pendingHurt=le.hurtTime;pendingAt=System.nanoTime();}
                var eye=p.getEyePosition(); var box=e.getBoundingBox();
                double x=Math.max(box.minX,Math.min(box.maxX,eye.x));double y=Math.max(box.minY,Math.min(box.maxY,eye.y));double z=Math.max(box.minZ,Math.min(box.maxZ,eye.z));
                attackDistance=eye.distanceTo(new net.minecraft.world.phys.Vec3(x,y,z));
            }
            return InteractionResult.PASS;
        });
    }
    private static void tick(Minecraft mc) {
        if (!com.nthn.dumbahh.access.AccessControl.allowed()) { fullbright=false; noPumpkin=false; noFire=false; zoomBlend=0; Freelook.active=false; return; }
        long now=System.nanoTime(),dt=Math.min(now-lastTick,1_000_000_000L);lastTick=now;
        WeatherControl.tick(mc);RealisticRain.tick(mc);SnowFx.tick(mc);RainScreenDrops.tick(mc);
        AutoReconnect.tick(mc);
        Waypoints.tick(mc);
        var cfg=ClientConfig.get();boolean fp=Feature.FIRST_PERSON.on();
        fullbright=fp&&cfg.fpFullbright;noPumpkin=fp&&cfg.fpNoPumpkin;noFire=fp&&cfg.fpNoFire;
        syncZoomState();
        Freelook.tick(mc);PingTracker.tick(mc);MediaSession.tick(mc);HitColor.tick();Glint.tick(mc);WorldAmbience.tick(mc);KeepSprint.tick(mc);
        if(mc.player==null || mc.level==null) { wasInWorld=false;zoomBlend=0;combo=0;pendingTarget=null;return; }
        if(!wasInWorld) attackDistance=-1;
        wasInWorld=true;
        long nowN=System.nanoTime();
        if(pendingTarget!=null){
            if(pendingTarget.hurtTime>pendingHurt){
                combo=(pendingTarget==comboTarget&&combo>0)?combo+1:1;comboTarget=pendingTarget;comboAt=nowN;pendingTarget=null;
            } else if(nowN-pendingAt>1_000_000_000L||pendingTarget.isRemoved())pendingTarget=null;
        }
        if(mc.player.hurtTime>lastSelfHurt)combo=0;
        lastSelfHurt=mc.player.hurtTime;
        if(combo>0&&(nowN-comboAt)/1e9>cfg.comboTimeout)combo=0;
        playNanos+=dt;if(timerRunning)stopwatchNanos+=dt;
        boolean hitbox=Feature.HITBOX.on();
        if((lastHitbox==null && hitbox)||(lastHitbox!=null && lastHitbox!=hitbox))setDebug(mc,net.minecraft.client.gui.components.debug.DebugScreenEntries.ENTITY_HITBOXES,hitbox);
        lastHitbox=hitbox;
    }
    public static void activate(Feature f) {
        if (!com.nthn.dumbahh.access.AccessControl.allowed()) return;
        if(f==Feature.STOPWATCH){if(f.on())timerRunning=!timerRunning;}
        else f.toggle();
    }
    private static void setDebug(Minecraft mc,Identifier id,boolean on) { mc.debugEntries.setStatus(id,on?net.minecraft.client.gui.components.debug.DebugScreenEntryStatus.ALWAYS_ON:net.minecraft.client.gui.components.debug.DebugScreenEntryStatus.NEVER); }
    public static String worldKey() {
        var mc=Minecraft.getInstance();
        if(mc.getCurrentServer()!=null)return mc.getCurrentServer().ip;
        if(mc.getSingleplayerServer()!=null)return "local:"+mc.getSingleplayerServer().getWorldData().getLevelName();
        return "local";
    }
    public static void mousePress(int button) {
        if (!com.nthn.dumbahh.access.AccessControl.allowed()) return;
        if(Minecraft.getInstance().screen!=null || Minecraft.getInstance().player==null)return;
        if(button==0)left.addLast(System.nanoTime());if(button==1)right.addLast(System.nanoTime());
    }
    public static int cps(boolean primary) { var q=primary?left:right;long cutoff=System.nanoTime()-1_000_000_000L;while(!q.isEmpty()&&q.peekFirst()<cutoff)q.removeFirst();return q.size(); }
    public static long playSeconds(){return playNanos/1_000_000_000L;}
    public static long timerSeconds(){return stopwatchNanos/1_000_000_000L;}
    public static boolean timerRunning(){return timerRunning;}
    public static void resetTimer(){stopwatchNanos=0;timerRunning=false;}
    public static boolean isZooming() {
        var mc=Minecraft.getInstance();
        return mc.level!=null&&Feature.ZOOM.on()&&ClientBindings.down(Feature.ZOOM);
    }
    public static boolean zoomCinematicActive() { return ClientConfig.get().zoomCinematic&&isZooming(); }
    private static boolean syncZoomState() {
        boolean held=isZooming();
        if(held&&!zoomHeld) {
            scrollZoomFov=ClientConfig.get().zoomFov;
            smoothZoomFov=scrollZoomFov;
        }
        zoomHeld=held;
        return held;
    }
    /** Consume vertical scrolling only during gameplay zoom, leaving menus untouched. */
    public static boolean scrollZoom(double amount) {
        if(!syncZoomState()||!Double.isFinite(amount)||amount==0)return false;
        // Multiplicative steps also support fractional trackpad input.
        scrollZoomFov=Math.max(5,Math.min(60,scrollZoomFov*Math.pow(0.85,Math.max(-20,Math.min(20,amount)))));
        return true;
    }
    public static double fov(double vanilla) {
        if (!com.nthn.dumbahh.access.AccessControl.allowed()) return vanilla;
        long now=System.nanoTime();double dt=Math.min(.1,(now-lastFovTime)/1e9);lastFovTime=now;
        double target=syncZoomState()?1:0;
        smoothZoomFov+=(scrollZoomFov-smoothZoomFov)*(1-Math.exp(-dt*18));
        zoomBlend+=(target-zoomBlend)*(1-Math.exp(-dt*14));
        double base=vanilla;
        return base+(Math.min(base,smoothZoomFov)-base)*zoomBlend;
    }
}
