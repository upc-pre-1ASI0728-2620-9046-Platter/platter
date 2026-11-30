Feature: US20 Subscription and Simulated Payments
  As a restaurant owner
  I want to manage my masked payment method, upgrade my subscription plan, and review billing history
  So that I can unlock higher table and dish limits safely

  Scenario: Save masked payment method and upgrade plan with billing history
    Given a newly registered restaurant owner
    When the owner fetches their billing overview
    Then the billing plan code is "EMPRENDEDOR"
    And no payment method is saved yet
    And the billing transaction history is empty
    When the owner saves a payment method with holder "Rosa Perez", card "4111 1111 1111 4242", brand "VISA", expMonth 12, expYear 2028
    Then the saved payment method has brand "VISA" and last4 "4242"
    And the response does not expose the full card number "4111111111114242"
    When the owner upgrades to plan "PRO" with holder "Rosa Perez", card "5500 0000 0000 9876", brand "MASTERCARD", expMonth 8, expYear 2029
    Then the restaurant plan code is "PRO"
    When the owner fetches their billing overview
    Then the billing plan code is "PRO"
    And the billing payment method has brand "MASTERCARD" and last4 "9876"
    And the billing transaction history has at least 1 "PAID" transaction for plan "PRO" with amount 129.0
