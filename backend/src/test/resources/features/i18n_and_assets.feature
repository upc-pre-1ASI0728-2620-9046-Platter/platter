Feature: i18n Localization, 3D Asset Caching, and OpenAPI Documentation
  As a global Platter API consumer
  I want localized responses (en_US default and es_419), aggressively cached 3D assets, and public OpenAPI docs
  So that the platform works cleanly across languages and loads AR assets fast

  Scenario: Allergens and auth errors default to en_US and localize to es_419
    When an unauthenticated client requests "/api/v1/allergens" with no Accept-Language header
    Then the response status is 200
    And allergen "FISH" has label "Fish"
    When an unauthenticated client requests "/api/v1/allergens" with Accept-Language "es-419"
    Then the response status is 200
    And allergen "FISH" has label "Pescado"
    When an unauthenticated client requests protected "/api/v1/dishes" with no Accept-Language header
    Then the response status is 401
    And the error message is "Your session is invalid or has expired"
    When an unauthenticated client requests protected "/api/v1/dishes" with Accept-Language "es-419"
    Then the response status is 401
    And the error message is "Tu sesión no es válida o expiró"

  Scenario: 3D GLB assets return immutable cache headers and support ETag conditional requests
    When a client requests the first 3D model GLB asset
    Then the response status is 200
    And the response header "Cache-Control" is "public, max-age=31536000, immutable"
    And the response header "ETag" is present
    When the client re-requests the same GLB asset with If-None-Match set to the ETag
    Then the response status is 304

  Scenario: OpenAPI specification is publicly accessible and documents Sprint 2 endpoints
    When a client requests OpenAPI docs at "/v3/api-docs"
    Then the response status is 200
    And the OpenAPI document lists path "/api/v1/restaurant/billing"
    And the OpenAPI document lists path "/api/v1/restaurant/billing/payment-method"
    And the OpenAPI document lists path "/api/v1/analytics/export.csv"
