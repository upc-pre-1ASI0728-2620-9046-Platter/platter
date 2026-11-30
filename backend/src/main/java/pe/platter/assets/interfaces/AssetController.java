package pe.platter.assets.interfaces;

import java.net.URI;
import java.util.List;

import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import pe.platter.assets.application.ModelLibrary;
import pe.platter.shared.api.PlatterException;
import pe.platter.shared.config.PlatterProperties;

import io.swagger.v3.oas.annotations.tags.Tag;

/** US22 / T22.2: despacho de activos 3D con soporte CDN opcional, caché inmutable y validación condicional (ETag). */
@Tag(name = "3D Models", description = "Biblioteca de modelos 3D a escala real y descarga GLB con caché inmutable y ETag.")
@RestController
@RequestMapping("/api/v1")
class AssetController {

    static final MediaType GLTF_BINARY = MediaType.parseMediaType("model/gltf-binary");
    private static final String CACHE_CONTROL_IMMUTABLE = "public, max-age=31536000, immutable";

    private final ModelLibrary library;
    private final PlatterProperties.Assets assets;

    AssetController(ModelLibrary library, PlatterProperties properties) {
        this.library = library;
        this.assets = properties.assets();
    }

    @GetMapping("/models")
    List<ModelResource> models() {
        return library.all().stream().map(m -> ModelResource.from(m, assets)).toList();
    }

    @GetMapping("/assets/models/{id}.glb")
    ResponseEntity<byte[]> glb(@PathVariable String id,
            @RequestHeader(value = HttpHeaders.IF_NONE_MATCH, required = false) String ifNoneMatch) {
        ModelLibrary.Asset asset = library.asset(id).orElseThrow(() -> PlatterException.notFound("Modelo 3D"));
        if (assets.hasCdn()) {
            return ResponseEntity.status(HttpStatus.FOUND)
                    .location(URI.create(assets.glbUrl(id)))
                    .eTag(asset.etag())
                    .header(HttpHeaders.CACHE_CONTROL, CACHE_CONTROL_IMMUTABLE)
                    .build();
        }
        if (ifNoneMatch != null && ifNoneMatch.contains(asset.etag())) {
            return ResponseEntity.status(HttpStatus.NOT_MODIFIED)
                    .eTag(asset.etag())
                    .header(HttpHeaders.CACHE_CONTROL, CACHE_CONTROL_IMMUTABLE)
                    .build();
        }
        return ResponseEntity.ok()
                .eTag(asset.etag())
                .header(HttpHeaders.CACHE_CONTROL, CACHE_CONTROL_IMMUTABLE)
                .contentType(GLTF_BINARY)
                .body(asset.bytes());
    }
}
