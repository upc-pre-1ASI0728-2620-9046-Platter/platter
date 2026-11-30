package pe.platter.assets.application;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.api.Test;

import tools.jackson.databind.json.JsonMapper;

class ModelLibraryTest {

    private final ModelLibrary library = new ModelLibrary(JsonMapper.builder().build());

    @Test
    void loadsEveryModelListedInTheCatalog() {
        assertThat(library.all()).hasSize(27);
        assertThat(library.all()).allSatisfy(model -> assertThat(library.asset(model.id())).isPresent());
    }

    @ParameterizedTest(name = "{0} ({1}) → {2}")
    @CsvSource({
            "Cebiche de corvina, Ceviches, ceviche",
            "Lomo saltado, Fondos, lomo-saltado",
            "Tallarín saltado, Fondos, tallarines",
            "Arroz chaufa de pollo, Chifa, arroz-chaufa",
            "Arroz con pollo, Criollos, arroz-con-pollo",
            "Ají de gallina, Criollos, aji-de-gallina",
            "Pollo a la brasa, Pollos, pollo-a-la-brasa",
            "Anticuchos de corazón, Parrillas, anticuchos",
            "Papa a la huancaína, Entradas, papa-huancaina",
            "Chicharrón de cerdo, Fondos, chicharron",
            "Chicharrón de pescado, Fondos, pescado-frito",
            "Pan con chicharrón, Sánguches, sanguche",
            "Hamburguesa royal, Sánguches, hamburguesa",
            "Chupe de camarones, Sopas, sopa",
            "Maki acevichado, Makis, makis",
            "Alitas BBQ, Piqueos, alitas",
            "Picarones, Postres, picarones",
            "Copa de helado, Postres, helado",
            "Arroz con leche, Postres, postre",
            "Café americano, Bebidas, cafe",
            "Pisco sour, Bebidas, pisco-sour",
            "Cerveza Cusqueña, Bebidas, cerveza",
            "Chicha morada, Bebidas, bebida",
            "Trucha frita, Fondos, pescado-frito",
            "Pizza margarita, Pizzas, pizza",
    })
    void suggestsTheMostSpecificModel(String name, String category, String expected) {
        assertThat(library.suggest(name, category)).contains(expected);
    }

    @Test
    void fallsBackToCategoryThenGeneric() {
        assertThat(library.suggest("Tequeños", "Entradas")).contains("causa");
        assertThat(library.suggest("Plato del día", "Sopas")).contains("sopa");
        assertThat(library.suggest("Plato del día", "Especiales")).contains(ModelLibrary.GENERIC_MODEL_ID);
    }
}
