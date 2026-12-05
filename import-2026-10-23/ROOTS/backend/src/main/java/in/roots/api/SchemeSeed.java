package in.roots.api;

import java.time.Instant;
import org.springframework.boot.CommandLineRunner;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

@Component
class SchemeSeed implements CommandLineRunner {
 private static final long REVIEWED_AT = Instant.parse("2026-12-05T00:00:00Z").toEpochMilli();
 private final JdbcTemplate db;

 SchemeSeed(JdbcTemplate db) { this.db = db; }

 @Override public void run(String... args) {
  add("pm-kisan", "income", "PM-KISAN", "पीएम-किसान",
      "Income support for eligible farming families.",
      "पात्र किसान परिवारों को आय सहायता।",
      "Eligible landholding farmer families.", "पात्र भूमिधारक किसान परिवार।",
      "https://www.pmkisan.gov.in/?open_in_new_tab=true");
  add("pmfby", "insurance", "Pradhan Mantri Fasal Bima Yojana (PMFBY)", "प्रधानमंत्री फसल बीमा योजना (पीएमएफबीवाई)",
      "Insurance against covered crop losses.", "योजना में शामिल फसल नुकसान के लिए बीमा।",
      "Farmers growing notified crops in notified areas.", "अधिसूचित क्षेत्रों में अधिसूचित फसलें उगाने वाले किसान।",
      "https://pmfby.gov.in/");
  add("soil-health-card", "soil", "Soil Health Card", "मृदा स्वास्थ्य कार्ड",
      "Soil test results and nutrient guidance for the field.", "खेत की मिट्टी की जाँच के नतीजे और पोषक तत्वों पर सलाह।",
      "Farmers getting their fields' soil tested.", "अपने खेत की मिट्टी की जाँच कराने वाले किसान।",
      "https://soilhealth.dac.gov.in/");
  add("kisan-credit-card", "credit", "Kisan Credit Card (KCC)", "किसान क्रेडिट कार्ड (केसीसी)",
      "Bank credit for farming and eligible allied activities.", "खेती और पात्र संबद्ध कामों के लिए बैंक ऋण।",
      "Eligible cultivators, including tenant farmers.", "किरायेदार किसानों समेत पात्र खेती करने वाले किसान।",
      "https://www.pib.gov.in/PressReleasePage.aspx?PRID=2238004&lang=1&reg=3");
  add("pm-kusum", "energy", "PM-KUSUM", "पीएम-कुसुम",
      "Support for agricultural solar pumps and solar power.", "खेती के सौर पंप और सौर ऊर्जा के लिए सहायता।",
      "Eligibility depends on the component and state.", "पात्रता योजना के घटक और राज्य पर निर्भर करती है।",
      "https://www.pib.gov.in/PressReleaseIframePage.aspx?PRID=2337251&lang=2&reg=48");
  add("e-nam", "market", "National Agriculture Market (e-NAM)", "राष्ट्रीय कृषि बाज़ार (ई-नाम)",
      "An online trading platform linking participating agricultural markets.", "भाग लेने वाली कृषि मंडियों को जोड़ने वाला ऑनलाइन व्यापार मंच।",
      "Farmers selling through participating markets.", "भाग लेने वाली मंडियों में उपज बेचने वाले किसान।",
      "https://enam.gov.in/web/");
 }

 private void add(String id, String category, String nameEn, String nameHi, String descriptionEn,
     String descriptionHi, String audienceEn, String audienceHi, String officialUrl) {
  try {
   db.update("INSERT INTO schemes (" + FarmerServices.SCHEME_COLUMNS + ") VALUES(?,?,?,?,?,?,?,?,?,?,?)",
       id, category, nameEn, nameHi, descriptionEn, descriptionHi, audienceEn, audienceHi,
       officialUrl, true, REVIEWED_AT);
  } catch (DuplicateKeyException ignored) {
   // A restart preserves edits and visibility set by admins.
  }
 }
}
