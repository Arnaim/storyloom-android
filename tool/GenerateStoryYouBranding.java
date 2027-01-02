import java.awt.AlphaComposite;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.util.HexFormat;
import javax.imageio.ImageIO;

/** Generates native density variants from the two approved, pinned StoryYou images. */
public class GenerateStoryYouBranding {
    static BufferedImage read(Path p, String sha, int w, int h) throws Exception {
        String hash = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(Files.readAllBytes(p)));
        if (!hash.equals(sha)) throw new IllegalStateException("Unexpected brand artwork: " + p);
        BufferedImage image = ImageIO.read(p.toFile());
        if (image == null || image.getWidth() != w || image.getHeight() != h) throw new IllegalStateException("Invalid brand image: " + p);
        return image;
    }
    static BufferedImage trim(BufferedImage src, boolean icon) {
        int w = src.getWidth(), h = src.getHeight();
        BufferedImage clean = new BufferedImage(w, h, BufferedImage.TYPE_INT_ARGB);
        int left = w, top = h, right = -1, bottom = -1;
        for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
            int p = src.getRGB(x, y), alpha = (p >>> 24);
            if (alpha < 16) alpha = 0;
            if (alpha >= 16) { left = Math.min(left, x); right = Math.max(right, x); top = Math.min(top, y); bottom = Math.max(bottom, y); }
            clean.setRGB(x, y, (p & 0x00ffffff) | (alpha << 24));
        }
        if (right < left || bottom < top) throw new IllegalStateException("Blank brand artwork");
        int pad = icon ? 0 : 8;
        left = Math.max(0, left - pad); top = Math.max(0, top - pad);
        right = Math.min(w - 1, right + pad); bottom = Math.min(h - 1, bottom + pad);
        return clean.getSubimage(left, top, right - left + 1, bottom - top + 1);
    }
    static BufferedImage render(BufferedImage src, int w, int h, int maxW, int maxH) {
        BufferedImage out = new BufferedImage(w, h, BufferedImage.TYPE_INT_ARGB);
        double scale = Math.min((double) maxW / src.getWidth(), (double) maxH / src.getHeight());
        int dw = Math.max(1, (int)Math.round(src.getWidth() * scale));
        int dh = Math.max(1, (int)Math.round(src.getHeight() * scale));
        Graphics2D g = out.createGraphics();
        g.setComposite(AlphaComposite.Src);
        g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
        g.setRenderingHint(RenderingHints.KEY_ALPHA_INTERPOLATION, RenderingHints.VALUE_ALPHA_INTERPOLATION_QUALITY);
        g.drawImage(src, (w-dw)/2, (h-dh)/2, dw, dh, null);
        g.dispose();
        return out;
    }
    static void write(Path dir, String name, BufferedImage im) throws Exception {
        Path target = dir.resolve(name);
        if (!ImageIO.write(im, "png", target.toFile())) throw new IllegalStateException("PNG writer unavailable");
        BufferedImage decoded = ImageIO.read(target.toFile());
        if (decoded == null || decoded.getWidth() != im.getWidth() || decoded.getHeight() != im.getHeight()) throw new IllegalStateException("PNG verification failed: " + target);
    }
    static int px(double density, int dp) { return (int)Math.round(density * dp); }
    public static void main(String[] args) throws Exception {
        if (args.length != 2) throw new IllegalArgumentException("Usage: java GenerateStoryYouBranding.java BRAND_DIR RES_DIR");
        Path source = Path.of(args[0]), res = Path.of(args[1]);
        BufferedImage logo = trim(read(source.resolve("logo.png"), "6cb2142f04bda8a7752885f028c18a365bf539b7ecb746088fe4cb5a1af1a83c", 1448, 1086), false);
        BufferedImage icon = trim(read(source.resolve("app_icon.png"), "26dee0e84891484ecdba0d92cfbf66786e96b76020731dba1425f444dd50040f", 1254, 1254), true);
        String[] names = {"mdpi", "hdpi", "xhdpi", "xxhdpi", "xxxhdpi"};
        double[] scales = {1, 1.5, 2, 3, 4};
        for (int i = 0; i < names.length; i++) {
            double d = scales[i]; Path dir = res.resolve("mipmap-" + names[i]); Files.createDirectories(dir);
            int s = px(d, 48); write(dir, "ic_launcher.png", render(icon, s, s, s, s));
            s = px(d, 108); write(dir, "ic_launcher_foreground.png", render(icon, s, s, px(d, 72), px(d, 72)));
            write(dir, "launch_image.png", render(logo, px(d,236), px(d,185), px(d,236), px(d,185)));
            s = px(d,288); write(dir, "storyyou_splash_logo.png", render(logo, s, s, px(d,150), px(d,150)));
        }
        System.out.println("Verified and generated 20 native StoryYou PNGs from the two approved assets.");
    }
}
