package pe.platter.assets.interfaces;

import pe.platter.assets.domain.DishModel;
import pe.platter.shared.config.PlatterProperties;
import pe.platter.shared.web.ApiUrls;

public record ModelResource(String id, String name, String category, String glbUrl,
        DishModel.Dimensions dimensions) {

    public static ModelResource from(DishModel model) {
        return from(model, null);
    }

    public static ModelResource from(DishModel model, PlatterProperties.Assets assets) {
        String url = assets != null && assets.hasCdn()
                ? assets.glbUrl(model.id())
                : ApiUrls.of("/api/v1/assets/models/" + model.id() + ".glb");
        return new ModelResource(model.id(), model.name(), model.category(), url, model.dimensions());
    }
}
