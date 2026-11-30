package pe.platter.restaurants.infrastructure;

import java.awt.Color;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.net.URI;
import java.net.URLConnection;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import javax.imageio.ImageIO;

import org.openpdf.text.Document;
import org.openpdf.text.Element;
import org.openpdf.text.Font;
import org.openpdf.text.Image;
import org.openpdf.text.PageSize;
import org.openpdf.text.Paragraph;
import org.openpdf.text.Phrase;
import org.openpdf.text.Rectangle;
import org.openpdf.text.pdf.PdfPCell;
import org.openpdf.text.pdf.PdfPTable;
import org.openpdf.text.pdf.PdfWriter;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Component;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.EncodeHintType;
import com.google.zxing.WriterException;
import com.google.zxing.client.j2se.MatrixToImageConfig;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import com.google.zxing.qrcode.decoder.ErrorCorrectionLevel;

/** Genera QR (PNG) y la PrintableQRTemplate (PDF A4, 4 tarjetas por página) listas para imprenta. */
@Component
public class QrRenderer {

    private static final Logger log = LoggerFactory.getLogger(QrRenderer.class);
    private static final Color INK = new Color(0x2B, 0x1D, 0x16);
    private static final Color TERRACOTTA = new Color(0xC2, 0x5B, 0x34);
    private static final Color CREAM = new Color(0xFA, 0xF5, 0xEF);
    private static final Color BORDER = new Color(0xE5, 0xD9, 0xCC);
    private static final Color MUTED = new Color(0x55, 0x48, 0x40);
    private static final int MAX_LOGO_BYTES = 2 * 1024 * 1024;
    private static final String DEFAULT_TAGLINE = "PLATTER · AR MENU";
    private static final String DEFAULT_HINT =
            "Scan with your phone camera to preview dishes on your table in Augmented Reality.\n"
                    + "No app download or sign-up required.";

    private final MessageSource messages;

    @Autowired
    public QrRenderer(MessageSource messages) {
        this.messages = messages;
    }

    public byte[] png(String content, int size) {
        try {
            BufferedImage image = MatrixToImageWriter.toBufferedImage(matrix(content, size),
                    new MatrixToImageConfig(INK.getRGB(), Color.WHITE.getRGB()));
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            ImageIO.write(image, "png", out);
            return out.toByteArray();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    public byte[] sheet(String restaurantName, List<Card> cards) {
        return sheet(restaurantName, (String) null, cards, LocaleContextHolder.getLocale());
    }

    public byte[] sheet(String restaurantName, String logoUrl, List<Card> cards, Locale locale) {
        byte[] logoBytes = loadLogoSafely(logoUrl);
        return sheet(restaurantName, logoBytes, cards, locale);
    }

    public byte[] sheet(String restaurantName, byte[] logoBytes, List<Card> cards, Locale locale) {
        Locale effectiveLocale = locale == null ? Locale.US : locale;
        String tagline = msg("qr.card.tagline", DEFAULT_TAGLINE, effectiveLocale);
        String hintText = msg("qr.card.hint", DEFAULT_HINT, effectiveLocale);

        ByteArrayOutputStream out = new ByteArrayOutputStream();
        Document document = new Document(PageSize.A4, 28, 28, 28, 28);
        PdfWriter.getInstance(document, out);
        document.open();
        PdfPTable grid = new PdfPTable(2);
        grid.setWidthPercentage(100);

        Font title = new Font(Font.HELVETICA, 14, Font.BOLD, INK);
        Font badgeMark = new Font(Font.HELVETICA, 7, Font.BOLD, TERRACOTTA);
        Font monogramFont = new Font(Font.HELVETICA, 12, Font.BOLD, Color.WHITE);
        Font tableFont = new Font(Font.HELVETICA, 22, Font.BOLD, TERRACOTTA);
        Font hintFont = new Font(Font.HELVETICA, 9, Font.NORMAL, MUTED);

        for (Card card : cards) {
            PdfPCell cell = new PdfPCell();
            cell.setFixedHeight(380);
            cell.setPadding(14);
            cell.setBorder(Rectangle.BOX);
            cell.setBorderColor(BORDER);

            addBrandHeader(cell, restaurantName, logoBytes, tagline, title, badgeMark, monogramFont);
            cell.addElement(centered(new Paragraph(card.label(), tableFont)));
            try {
                Image qr = Image.getInstance(png(card.url(), 600));
                qr.scaleAbsolute(175, 175);
                qr.setAlignment(Element.ALIGN_CENTER);
                cell.addElement(qr);
            } catch (IOException e) {
                throw new UncheckedIOException(e);
            }
            Paragraph hint = centered(new Paragraph(hintText, hintFont));
            hint.setSpacingBefore(6);
            cell.addElement(hint);
            grid.addCell(cell);
        }
        grid.completeRow();
        document.add(grid);
        document.close();
        return out.toByteArray();
    }

    private static void addBrandHeader(PdfPCell container, String restaurantName, byte[] logoBytes, String tagline,
            Font titleFont, Font badgeMarkFont, Font monogramFont) {
        Image logo = toOpenPdfImage(logoBytes);
        if (logo != null) {
            logo.scaleToFit(96, 32);
            logo.setAlignment(Element.ALIGN_CENTER);
            container.addElement(logo);
            Paragraph name = centered(new Paragraph(restaurantName, titleFont));
            name.setSpacingBefore(4);
            name.setSpacingAfter(2);
            container.addElement(name);
            Paragraph mark = centered(new Paragraph(tagline, badgeMarkFont));
            mark.setSpacingAfter(4);
            container.addElement(mark);
            return;
        }

        // Offline-safe branded header badge: monogram mark + restaurant name + Platter mark.
        PdfPTable header = new PdfPTable(new float[] {1f, 4.5f});
        header.setWidthPercentage(100);
        header.setSpacingAfter(6);

        PdfPCell monoCell = new PdfPCell(new Phrase(monogram(restaurantName), monogramFont));
        monoCell.setHorizontalAlignment(Element.ALIGN_CENTER);
        monoCell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        monoCell.setBackgroundColor(TERRACOTTA);
        monoCell.setBorderColor(TERRACOTTA);
        monoCell.setPadding(6);
        header.addCell(monoCell);

        PdfPCell infoCell = new PdfPCell();
        infoCell.setBackgroundColor(CREAM);
        infoCell.setBorderColor(BORDER);
        infoCell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        infoCell.setPaddingLeft(8);
        infoCell.setPaddingTop(4);
        infoCell.setPaddingBottom(4);
        Paragraph name = new Paragraph(restaurantName, titleFont);
        name.setLeading(15);
        infoCell.addElement(name);
        Paragraph mark = new Paragraph(tagline, badgeMarkFont);
        mark.setLeading(10);
        infoCell.addElement(mark);
        header.addCell(infoCell);

        container.addElement(header);
    }

    private static String monogram(String restaurantName) {
        if (restaurantName == null || restaurantName.isBlank()) {
            return "P";
        }
        String[] parts = restaurantName.trim().split("\\s+");
        if (parts.length == 1) {
            String word = parts[0];
            return word.substring(0, Math.min(2, word.length())).toUpperCase(Locale.ROOT);
        }
        return ("" + parts[0].charAt(0) + parts[1].charAt(0)).toUpperCase(Locale.ROOT);
    }

    private static Image toOpenPdfImage(byte[] logoBytes) {
        if (logoBytes == null || logoBytes.length == 0) {
            return null;
        }
        try {
            return Image.getInstance(logoBytes);
        } catch (Exception e) {
            log.debug("Could not decode restaurant logo bytes for QR PDF, using branded badge fallback", e);
            return null;
        }
    }

    private static byte[] loadLogoSafely(String logoUrl) {
        if (logoUrl == null || logoUrl.isBlank()) {
            return null;
        }
        try {
            URI uri = URI.create(logoUrl.trim());
            String scheme = uri.getScheme();
            if (!"http".equalsIgnoreCase(scheme) && !"https".equalsIgnoreCase(scheme)) {
                return null;
            }
            URLConnection conn = uri.toURL().openConnection();
            conn.setConnectTimeout(1500);
            conn.setReadTimeout(1500);
            try (InputStream in = conn.getInputStream()) {
                ByteArrayOutputStream buffer = new ByteArrayOutputStream();
                byte[] chunk = new byte[4096];
                int read;
                int total = 0;
                while ((read = in.read(chunk)) != -1) {
                    total += read;
                    if (total > MAX_LOGO_BYTES) {
                        return null;
                    }
                    buffer.write(chunk, 0, read);
                }
                return buffer.toByteArray();
            }
        } catch (Exception e) {
            log.debug("Could not fetch restaurant logo from {}, using branded badge fallback", logoUrl, e);
            return null;
        }
    }

    private String msg(String key, String fallback, Locale locale) {
        return messages == null ? fallback : messages.getMessage(key, null, fallback, locale);
    }

    private static Paragraph centered(Paragraph p) {
        p.setAlignment(Element.ALIGN_CENTER);
        p.setSpacingAfter(6);
        return p;
    }

    private static BitMatrix matrix(String content, int size) {
        try {
            return new QRCodeWriter().encode(content, BarcodeFormat.QR_CODE, size, size,
                    Map.of(EncodeHintType.ERROR_CORRECTION, ErrorCorrectionLevel.M, EncodeHintType.MARGIN, 2));
        } catch (WriterException e) {
            throw new IllegalArgumentException("Could not generate QR code", e);
        }
    }

    public record Card(String label, String url) {
    }
}
