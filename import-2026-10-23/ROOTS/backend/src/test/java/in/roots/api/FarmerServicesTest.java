package in.roots.api;

import java.net.InetSocketAddress;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.Map;
import java.util.concurrent.TimeUnit;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest(properties="spring.datasource.url=jdbc:h2:mem:farmer-tools;MODE=MySQL;DATABASE_TO_LOWER=TRUE")
@AutoConfigureMockMvc
@ActiveProfiles("demo")
class FarmerServicesTest {
 private static final String AUTH = "Authorization";
 private static final String FARMER = "Bearer test-farmer";
 private static final String ADMIN = "Bearer test-admin";
 private static final String VISITOR = "Bearer test-visitor";
 private static final Map<String,Object> POST = Map.of("crop", "wheat", "title", "Sample video test",
     "body", "This sample clip verifies the upload and moderation flow.", "language", "en");
 @TempDir static Path files;
 private static HttpServer weather;

 @Autowired MockMvc mvc;
 @Autowired JdbcTemplate db;
 @Autowired ObjectMapper json;

 @DynamicPropertySource
 static void config(DynamicPropertyRegistry registry) throws Exception {
  weather = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
  weather.createContext("/places", exchange -> {
   String query = URLDecoder.decode(exchange.getRequestURI().getRawQuery(), StandardCharsets.UTF_8);
   boolean valid = query.contains("countryCode=IN") && query.contains("name=Ludhiana") && query.contains("language=en");
   byte[] result = (valid ? """
       {"results":[{"name":"Ludhiana","admin1":"Punjab","latitude":30.9,"longitude":75.85,"country_code":"IN"}]}
       """ : "{}").getBytes(StandardCharsets.UTF_8);
   exchange.sendResponseHeaders(valid ? 200 : 503, result.length);
   try (var out = exchange.getResponseBody()) { out.write(result); }
  });
  weather.createContext("/forecast", exchange -> {
   byte[] result = """
       {"current":{"temperature_2m":23,"wind_speed_10m":9,"weather_code":0},
       "daily":{"time":["2026-12-05","2026-12-06"],"precipitation_probability_max":[5,62]}}
       """.getBytes(StandardCharsets.UTF_8);
   exchange.sendResponseHeaders(200, result.length);
   try (var out = exchange.getResponseBody()) { out.write(result); }
  });
  weather.start();
  String base = "http://127.0.0.1:" + weather.getAddress().getPort();
  registry.add("roots.weather.geocoding-url", () -> base + "/places");
  registry.add("roots.weather.forecast-url", () -> base + "/forecast");
  registry.add("roots.video.directory", () -> files.resolve("uploads").toString());
 }

 @AfterAll static void stopWeather() { if (weather != null) weather.stop(0); }

 @BeforeEach void sessions() {
  long expiry = System.currentTimeMillis() + 3_600_000;
  if (db.queryForObject("SELECT COUNT(*) FROM app_users WHERE id='visitor'", Integer.class) == 0) {
   db.update("INSERT INTO app_users VALUES(?,?,?,?,?,?)", "visitor", "9888800055", "Second farmer", "Patna", "en", "farmer");
   db.update("INSERT INTO sessions VALUES(?,?,?)", RootsApi.hash("test-farmer"), "demo-farmer", expiry);
   db.update("INSERT INTO sessions VALUES(?,?,?)", RootsApi.hash("test-admin"), "demo-admin", expiry);
   db.update("INSERT INTO sessions VALUES(?,?,?)", RootsApi.hash("test-visitor"), "visitor", expiry);
  }
 }

 @Test void weatherRequiresLoginAndReportsProviderFailure() throws Exception {
  mvc.perform(get("/api/weather/places").param("query", "Ludhiana")).andExpect(status().isUnauthorized());
  mvc.perform(get("/api/weather/places").param("query", "Ludhiana").header(AUTH, FARMER))
      .andExpect(status().isOk()).andExpect(jsonPath("$[0].state").value("Punjab"));
  mvc.perform(get("/api/weather/places").param("query", "Offline").header(AUTH, FARMER))
      .andExpect(status().isServiceUnavailable());
  mvc.perform(get("/api/weather").param("latitude", "NaN").param("longitude", "75.85").header(AUTH, FARMER))
      .andExpect(status().isBadRequest());
  mvc.perform(get("/api/weather").param("latitude", "30.9").param("longitude", "75.85").header(AUTH, FARMER))
      .andExpect(status().isOk()).andExpect(jsonPath("$.current.temperature_2m").value(23))
      .andExpect(jsonPath("$.daily.precipitation_probability_max[1]").value(62));
 }

 @Test void schemesAreSeededAndOnlyAdminsCanChangeVisibility() throws Exception {
  mvc.perform(get("/api/schemes")).andExpect(status().isUnauthorized());
  mvc.perform(get("/api/schemes").header(AUTH, FARMER)).andExpect(status().isOk())
      .andExpect(jsonPath("$[*].id", hasItems("pm-kisan", "pmfby", "soil-health-card", "kisan-credit-card", "pm-kusum", "e-nam")));
  var scheme = new java.util.HashMap<String,Object>(Map.of("category", "soil",
      "nameEn", "Sample scheme test", "nameHi", "नमूना योजना", "descriptionEn", "", "descriptionHi", "",
      "audienceEn", "", "audienceHi", "", "officialUrl", "https://soilhealth.dac.gov.in/", "visible", true));
  mvc.perform(body(post("/api/admin/schemes"), FARMER, scheme)).andExpect(status().isForbidden());
  scheme.put("officialUrl", "https://soilhealth.dac.gov.in.example.com/");
  mvc.perform(body(post("/api/admin/schemes"), ADMIN, scheme)).andExpect(status().isBadRequest());
  scheme.put("officialUrl", "https://soilhealth.dac.gov.in/");
  var created = mvc.perform(body(post("/api/admin/schemes"), ADMIN, scheme)).andExpect(status().isOk())
      .andExpect(jsonPath("$.updated_at").isNumber()).andReturn().getResponse().getContentAsString();
  String id = json.readTree(created).get("id").asText();
  scheme.put("nameEn", "Edited sample scheme test");
  mvc.perform(body(put("/api/admin/schemes/" + id), ADMIN, scheme)).andExpect(status().isOk())
      .andExpect(jsonPath("$.name_en").value("Edited sample scheme test"));
  mvc.perform(body(patch("/api/admin/schemes/" + id + "/visibility"), ADMIN, Map.of("visible", false)))
      .andExpect(status().isOk()).andExpect(jsonPath("$.visible").value(false));
  mvc.perform(get("/api/schemes").header(AUTH, FARMER)).andExpect(jsonPath("$[*].id", not(hasItem(id))));
  mvc.perform(get("/api/admin/schemes").header(AUTH, ADMIN)).andExpect(jsonPath("$[*].id", hasItem(id)));
 }

 @Test void feedbackIsValidatedRateLimitedAndNewestFirstForAdmins() throws Exception {
  var valid = Map.of("rating", 5, "category", "idea", "message", "Test feedback");
  mvc.perform(body(post("/api/feedback"), null, valid)).andExpect(status().isUnauthorized());
  mvc.perform(body(post("/api/feedback"), FARMER, Map.of("rating", 6, "category", "idea", "message", "Test")))
      .andExpect(status().isBadRequest());
  mvc.perform(body(post("/api/feedback"), FARMER, Map.of("rating", 5, "category", "bug", "message", "x".repeat(1001))))
      .andExpect(status().isBadRequest());
  for (int i = 0; i < 4; i++) {
   mvc.perform(body(post("/api/feedback"), FARMER, valid)).andExpect(status().isCreated());
  }
  // Set deterministic earlier timestamps before submitting the newest entry.
  db.update("UPDATE feedback SET created_at=1 WHERE message='Test feedback'");
  mvc.perform(body(post("/api/feedback"), FARMER, Map.of("rating", 4, "category", "bug", "message", "Newest test")))
      .andExpect(status().isCreated());
  mvc.perform(body(post("/api/feedback"), FARMER, valid)).andExpect(status().isTooManyRequests());
  mvc.perform(get("/api/admin/feedback").header(AUTH, FARMER)).andExpect(status().isForbidden());
  mvc.perform(get("/api/admin/feedback").header(AUTH, ADMIN)).andExpect(status().isOk())
      .andExpect(jsonPath("$[0].message").value("Newest test"))
      .andExpect(jsonPath("$[0].rating").value(4));
 }

 @Test void videoTypeSizeAndDurationAreCheckedBeforePosting() throws Exception {
  var route = "/api/posts/with-video";
  mvc.perform(upload(route, FARMER, "fake.mp4", new byte[256])).andExpect(status().isBadRequest());
  mvc.perform(upload(route, FARMER, "large.mp4", new byte[25 * 1024 * 1024 + 1]))
      .andExpect(status().isPayloadTooLarge());
  mvc.perform(upload(route, FARMER, "long.mp4", clip("mp4", 61))).andExpect(status().isBadRequest())
      .andExpect(jsonPath("$.message", containsString("60 seconds")));
 }

 @Test void videoFilesFollowReviewAndSupportReplacementAndRemoval() throws Exception {
  byte[] mp4 = clip("mp4", 1);
  mvc.perform(upload("/api/posts/with-video", null, "sample.mp4", mp4))
      .andExpect(status().isUnauthorized());
  var result = mvc.perform(upload("/api/posts/with-video", FARMER, "sample.mp4", mp4))
      .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("pending"))
      .andReturn().getResponse().getContentAsString();
  var created = json.readTree(result);
  String id = created.path("id").asText();
  String first = created.path("video").asText();
  Path folder = files.resolve("uploads");
  assertThat(Files.size(folder.resolve(first))).isPositive();
  String post = "/api/posts/" + id;
  String video = post + "/video";
  mvc.perform(get(video)).andExpect(status().isUnauthorized());
  mvc.perform(get(video).header(AUTH, VISITOR)).andExpect(status().isNotFound());
  mvc.perform(get(video).header(AUTH, FARMER)).andExpect(status().isOk()).andExpect(content().contentType("video/mp4"));
  mvc.perform(get(video).header(AUTH, ADMIN).header("Range", "bytes=0-11"))
      .andExpect(status().isPartialContent()).andExpect(header().string("Cache-Control", "no-store"));

  mvc.perform(body(patch("/api/admin/posts/" + id), ADMIN, Map.of("status", "changes", "reason", "Sample correction.")))
      .andExpect(status().isOk());
  var replacement = mvc.perform(upload(post + "/with-video", FARMER, "sample.webm", clip("webm", 1)))
      .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("pending"))
      .andExpect(jsonPath("$.video", not(first))).andReturn().getResponse().getContentAsString();
  assertThat(folder.resolve(first)).doesNotExist();
  String second = json.readTree(replacement).path("video").asText();
  mvc.perform(body(patch(post), FARMER, POST)).andExpect(status().isOk()).andExpect(jsonPath("$.video").value(second));
  var removal = new java.util.HashMap<>(POST);
  removal.put("removeVideo", true);
  mvc.perform(body(patch(post), FARMER, removal)).andExpect(status().isOk()).andExpect(jsonPath("$.video").doesNotExist());
  assertThat(folder.resolve(second)).doesNotExist();

  mvc.perform(upload(post + "/with-video", FARMER, "sample.mov", clip("mov", 1))).andExpect(status().isOk());
  mvc.perform(body(patch("/api/admin/posts/" + id), ADMIN, Map.of("status", "approved", "reason", "")))
      .andExpect(status().isOk());
  mvc.perform(get(video).header(AUTH, VISITOR)).andExpect(status().isOk());
  mvc.perform(get(video)).andExpect(status().isUnauthorized());
  mvc.perform(body(patch(post), FARMER, removal)).andExpect(status().isConflict());
 }

 private MockHttpServletRequestBuilder body(MockHttpServletRequestBuilder request, String token,
     Map<String,?> data) throws Exception {
  if (token != null) request.header(AUTH, token);
  return request.contentType("application/json").content(json.writeValueAsBytes(data));
 }

 private MockHttpServletRequestBuilder upload(String route, String token, String name, byte[] data) throws Exception {
  var request = multipart(route)
      .file(new MockMultipartFile("post", "", "application/json", json.writeValueAsBytes(POST)))
      .file(new MockMultipartFile("video", name, "application/octet-stream", data));
  if (token != null) request.header(AUTH, token);
  return request;
 }

 private byte[] clip(String format, int seconds) throws Exception {
  Path path = files.resolve("sample-" + seconds + "." + format);
  var command = List.of("ffmpeg", "-v", "error", "-y", "-f", "lavfi", "-i", "color=c=green:s=96x64:r=5",
      "-t", Integer.toString(seconds), "-c:v", format.equals("webm") ? "libvpx" : "libx264",
      "-pix_fmt", "yuv420p", path.toString());
  var process = new ProcessBuilder(command).inheritIO().start();
  assertThat(process.waitFor(15, TimeUnit.SECONDS)).isTrue();
  assertThat(process.exitValue()).isZero();
  return Files.readAllBytes(path);
 }
}
