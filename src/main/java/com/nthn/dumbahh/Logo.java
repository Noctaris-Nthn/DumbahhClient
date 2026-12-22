package com.nthn.dumbahh;

import com.nthn.dumbahh.ui.Palette;
import net.minecraft.network.chat.Component;
import net.minecraft.network.chat.FontDescription;
import net.minecraft.network.chat.Style;
import net.minecraft.resources.Identifier;

/** The client logo as a font glyph (assets/dumbahh/font/logo.json), so it works inside any Component. */
public final class Logo {
    private Logo() {}
    private static final FontDescription FONT=new FontDescription.Resource(Identifier.fromNamespaceAndPath("dumbahh","logo"));
    public static Component prefix(Component name) {
        Style st=Style.EMPTY.withFont(FONT).withColor(Palette.current().accent()&0xFFFFFF);
        return Component.empty().append(Component.literal("\uE000").withStyle(st)).append(Component.literal(" ")).append(name);
    }
}
