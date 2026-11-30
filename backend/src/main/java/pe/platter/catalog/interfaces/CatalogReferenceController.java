package pe.platter.catalog.interfaces;

import java.util.Arrays;
import java.util.List;
import java.util.Locale;

import org.springframework.context.MessageSource;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import pe.platter.catalog.domain.Allergen;

import io.swagger.v3.oas.annotations.tags.Tag;

@Tag(name = "Catalog Reference", description = "Alérgenos normados y categorías sugeridas (público).")
@RestController
@RequestMapping("/api/v1")
class CatalogReferenceController {

    static final List<String> CATEGORIES = List.of("Entradas", "Ceviches", "Fondos", "Criollos", "Sánguches",
            "Hamburguesas", "Pizzas", "Ensaladas", "Postres", "Bebidas");

    private final MessageSource messages;

    CatalogReferenceController(MessageSource messages) {
        this.messages = messages;
    }

    @GetMapping("/allergens")
    List<AllergenResource> allergens(Locale locale) {
        Locale effective = locale == null ? Locale.US : locale;
        return Arrays.stream(Allergen.values())
                .map(a -> new AllergenResource(
                        a.name(),
                        messages.getMessage(a.messageKey(), null, a.label(effective), effective),
                        a.icon()))
                .toList();
    }

    @GetMapping("/categories")
    List<String> categories() {
        return CATEGORIES;
    }

    record AllergenResource(String code, String label, String icon) {
    }
}
