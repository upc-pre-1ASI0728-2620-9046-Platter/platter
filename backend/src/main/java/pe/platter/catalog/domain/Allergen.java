package pe.platter.catalog.domain;

import java.util.Arrays;
import java.util.Locale;
import java.util.Optional;

/** Alérgenos de declaración obligatoria (14 grupos normados). */
public enum Allergen {

    GLUTEN("Gluten", "Gluten", "🌾"),
    CRUSTACEANS("Crustaceans & shellfish", "Crustáceos y mariscos", "🦐"),
    MOLLUSCS("Molluscs", "Moluscos", "🦑"),
    FISH("Fish", "Pescado", "🐟"),
    EGGS("Eggs", "Huevo", "🥚"),
    MILK("Dairy", "Lácteos", "🥛"),
    PEANUTS("Peanuts", "Maní", "🥜"),
    TREE_NUTS("Tree nuts", "Frutos secos", "🌰"),
    SOY("Soy", "Soya", "🫘"),
    SESAME("Sesame", "Ajonjolí", "⚪"),
    CELERY("Celery", "Apio", "🥬"),
    MUSTARD("Mustard", "Mostaza", "🟡"),
    SULPHITES("Sulphites", "Sulfitos", "🍷"),
    LUPIN("Lupin", "Altramuz (tarwi)", "🌼");

    private final String labelEn;
    private final String labelEs;
    private final String icon;

    Allergen(String labelEn, String labelEs, String icon) {
        this.labelEn = labelEn;
        this.labelEs = labelEs;
        this.icon = icon;
    }

    public static Optional<Allergen> parse(String code) {
        if (code == null) {
            return Optional.empty();
        }
        String normalized = code.trim().toUpperCase(Locale.ROOT);
        return Arrays.stream(values()).filter(a -> a.name().equals(normalized)).findFirst();
    }

    public String messageKey() {
        return "allergen." + name().toLowerCase(Locale.ROOT);
    }

    public String label() {
        return labelEn;
    }

    public String label(Locale locale) {
        if (locale != null && "es".equalsIgnoreCase(locale.getLanguage())) {
            return labelEs;
        }
        return labelEn;
    }

    public String icon() {
        return icon;
    }
}
