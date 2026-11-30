Feature: T19.3 Analytics CSV Export
  As a restaurant owner
  I want to export my restaurant metrics as a CSV file
  So that I can analyze engagement offline in spreadsheets

  Scenario: Export analytics metrics as UTF-8 CSV attachment
    Given the demo restaurant has logged QR scan, dish view, and AR launch events
    When the demo owner exports analytics CSV for 7 days
    Then the response status is 200
    And the response content type starts with "text/csv"
    And the response Content-Disposition header contains "platter-metrics.csv"
    And the CSV body contains header "section,date,name,qr_scans,dish_views,ar_launches,avg_ar_seconds"
    And the CSV body contains a "SUMMARY" row and a "DISH" row
