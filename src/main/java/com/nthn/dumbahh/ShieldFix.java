package com.nthn.dumbahh;
import com.nthn.dumbahh.shield.EnvironmentEffectShieldManager;
/** Integration bridge for the supplied Walksy ShieldFixes implementation. */
public final class ShieldFix {
    private ShieldFix() {}
    public static boolean on() { return Feature.SHIELD_FIXES.on(); }
    public static boolean factorDelay() { return ClientConfig.get().shieldFactorDelay; }
    private static final class Effects {
        private static final EnvironmentEffectShieldManager INSTANCE = new EnvironmentEffectShieldManager();
    }
    public static EnvironmentEffectShieldManager getEnvironmentEffectShieldManager() { return Effects.INSTANCE; }
}
