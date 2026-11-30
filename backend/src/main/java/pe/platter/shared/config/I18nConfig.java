package pe.platter.shared.config;

import java.util.List;
import java.util.Locale;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.LocaleResolver;
import org.springframework.web.servlet.i18n.AcceptHeaderLocaleResolver;

/** Resolución de idioma desde Accept-Language con inglés (en_US) por defecto y soporte para es_419. */
@Configuration
public class I18nConfig {

    @Bean
    LocaleResolver localeResolver() {
        AcceptHeaderLocaleResolver resolver = new AcceptHeaderLocaleResolver();
        resolver.setDefaultLocale(Locale.US);
        resolver.setSupportedLocales(List.of(
                Locale.US,
                Locale.ENGLISH,
                Locale.forLanguageTag("es-419"),
                Locale.forLanguageTag("es")));
        return resolver;
    }
}
