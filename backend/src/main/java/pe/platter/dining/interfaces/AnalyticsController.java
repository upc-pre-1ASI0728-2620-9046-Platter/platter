package pe.platter.dining.interfaces;

import java.nio.charset.StandardCharsets;

import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import pe.platter.dining.application.AnalyticsService;
import pe.platter.shared.security.CurrentOwner;

import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;

@Tag(name = "Analytics", description = "Resumen de interacciones de los comensales y exportación CSV para el dueño.")
@SecurityRequirement(name = "bearerAuth")
@RestController
@RequestMapping("/api/v1/analytics")
class AnalyticsController {

    private static final MediaType TEXT_CSV_UTF8 = new MediaType("text", "csv", StandardCharsets.UTF_8);

    private final AnalyticsService analytics;

    AnalyticsController(AnalyticsService analytics) {
        this.analytics = analytics;
    }

    @GetMapping("/summary")
    AnalyticsService.Summary summary(CurrentOwner owner, @RequestParam(defaultValue = "7") int days) {
        return analytics.summary(owner.restaurantId(), Math.clamp(days, 1, 90));
    }

    @GetMapping(value = "/export.csv", produces = "text/csv; charset=UTF-8")
    ResponseEntity<byte[]> exportCsv(CurrentOwner owner, @RequestParam(defaultValue = "7") int days) {
        String csv = analytics.exportCsv(owner.restaurantId(), Math.clamp(days, 1, 90));
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"platter-metrics.csv\"")
                .contentType(TEXT_CSV_UTF8)
                .body(csv.getBytes(StandardCharsets.UTF_8));
    }
}
