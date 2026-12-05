package in.roots.api;

import java.net.URI;
import java.util.List;
import java.util.Map;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;

import static in.roots.api.RootsApi.fail;
import static org.springframework.http.HttpStatus.*;

@RestController
@RequestMapping("/api")
class FarmerServices {
 private static final String AUTH = "Authorization";
 static final String SCHEME_COLUMNS = "id,category,name_en,name_hi,description_en,description_hi,"
     + "audience_en,audience_hi,official_url,visible,updated_at";
 private final RootsApi auth;
 private final JdbcTemplate db;
 private final RateLimiter limits;
 private final OpenMeteo weather;

 FarmerServices(RootsApi auth, JdbcTemplate db, RateLimiter limits, OpenMeteo weather) {
  this.auth = auth;
  this.db = db;
  this.limits = limits;
  this.weather = weather;
 }

 @GetMapping("/weather/places")
 List<OpenMeteo.Place> places(@RequestHeader(value=AUTH, required=false) String token,
     @RequestParam String query, @RequestParam(defaultValue="en") String language) {
  weatherAccess(token);
  if (query.strip().length() < 2 || query.length() > 80 || !language.matches("en|hi")) {
   throw fail(BAD_REQUEST, "Enter a town or district name.");
  }
  return weather.places(query.strip(), language);
 }

 @GetMapping("/weather")
 Map<String,Object> forecast(@RequestHeader(value=AUTH, required=false) String token,
     @RequestParam double latitude, @RequestParam double longitude) {
  weatherAccess(token);
  if (!Double.isFinite(latitude) || !Double.isFinite(longitude)
      || Math.abs(latitude) > 90 || Math.abs(longitude) > 180) {
   throw fail(BAD_REQUEST, "Choose a valid location.");
  }
  return weather.forecast(latitude, longitude);
 }

 private void weatherAccess(String token) {
  var user = auth.user(token);
  if (!limits.allow("weather:" + user.get("id"), 120, RateLimiter.MAX_WINDOW)) {
   throw fail(TOO_MANY_REQUESTS, "Too many weather requests. Try again later.");
  }
 }

 @GetMapping("/schemes")
 List<Map<String,Object>> schemes(@RequestHeader(value=AUTH, required=false) String token) {
  auth.user(token);
  return schemeList("WHERE visible=TRUE");
 }

 @GetMapping("/admin/schemes")
 List<Map<String,Object>> adminSchemes(@RequestHeader(value=AUTH, required=false) String token) {
  auth.admin(token);
  return schemeList("");
 }

 private List<Map<String,Object>> schemeList(String where) {
  return db.queryForList("SELECT " + SCHEME_COLUMNS + " FROM schemes " + where
      + " ORDER BY updated_at DESC, id");
 }

 record Scheme(@NotNull @Pattern(regexp="income|insurance|soil|credit|energy|market|other") String category,
     @NotBlank @Size(max=100) String nameEn, @NotBlank @Size(max=100) String nameHi,
     @NotNull @Size(max=500) String descriptionEn, @NotNull @Size(max=500) String descriptionHi,
     @NotNull @Size(max=250) String audienceEn, @NotNull @Size(max=250) String audienceHi,
     @NotBlank @Size(max=500) String officialUrl, @NotNull Boolean visible) {}

 @PostMapping("/admin/schemes")
 Map<String,Object> addScheme(@RequestHeader(value=AUTH, required=false) String token,
     @Valid @RequestBody Scheme scheme) {
  auth.admin(token);
  String url = officialUrl(scheme.officialUrl());
  String id = RootsApi.id();
  db.update("INSERT INTO schemes (" + SCHEME_COLUMNS + ") VALUES(?,?,?,?,?,?,?,?,?,?,?)",
      id, scheme.category(), scheme.nameEn().strip(), scheme.nameHi().strip(),
      scheme.descriptionEn().strip(), scheme.descriptionHi().strip(), scheme.audienceEn().strip(),
      scheme.audienceHi().strip(), url, scheme.visible(), System.currentTimeMillis());
  return scheme(id);
 }

 @PutMapping("/admin/schemes/{id}")
 Map<String,Object> editScheme(@RequestHeader(value=AUTH, required=false) String token,
     @PathVariable String id, @Valid @RequestBody Scheme scheme) {
  auth.admin(token);
  String url = officialUrl(scheme.officialUrl());
  db.update("UPDATE schemes SET category=?,name_en=?,name_hi=?,description_en=?,description_hi=?,"
          + "audience_en=?,audience_hi=?,official_url=?,visible=?,updated_at=? WHERE id=?",
      scheme.category(), scheme.nameEn().strip(), scheme.nameHi().strip(), scheme.descriptionEn().strip(),
      scheme.descriptionHi().strip(), scheme.audienceEn().strip(), scheme.audienceHi().strip(),
      url, scheme.visible(), System.currentTimeMillis(), id);
  return scheme(id);
 }

 record Visibility(@NotNull Boolean visible) {}

 @PatchMapping("/admin/schemes/{id}/visibility")
 Map<String,Object> visibility(@RequestHeader(value=AUTH, required=false) String token,
     @PathVariable String id, @Valid @RequestBody Visibility request) {
  auth.admin(token);
  db.update("UPDATE schemes SET visible=?, updated_at=? WHERE id=?",
      request.visible(), System.currentTimeMillis(), id);
  return scheme(id);
 }

 private Map<String,Object> scheme(String id) {
  return db.queryForList("SELECT " + SCHEME_COLUMNS + " FROM schemes WHERE id=?", id).stream().findFirst()
      .orElseThrow(() -> fail(NOT_FOUND, "Scheme not found."));
 }

 private static String officialUrl(String value) {
  try {
   var url = URI.create(value.strip());
   var host = url.getHost();
   if ("https".equalsIgnoreCase(url.getScheme()) && host != null
       && host.toLowerCase(java.util.Locale.ROOT).endsWith(".gov.in")
       && url.getUserInfo() == null && (url.getPort() == -1 || url.getPort() == 443)) return url.toString();
  } catch (IllegalArgumentException ignored) {
   // Report the same validation error for malformed and unofficial links.
  }
  throw fail(BAD_REQUEST, "Use an official HTTPS .gov.in link.");
 }

 record Feedback(@NotNull @Min(1) @Max(5) Integer rating,
     @NotNull @Pattern(regexp="bug|idea|other") String category,
     @NotBlank @Size(max=1000) String message) {}

 @PostMapping("/feedback")
 @ResponseStatus(CREATED)
 Map<String,Boolean> submitFeedback(@RequestHeader(value=AUTH, required=false) String token,
     @Valid @RequestBody Feedback value) {
  var user = auth.user(token);
  if (!limits.allow("feedback:" + user.get("id"), 5, RateLimiter.MAX_WINDOW)) {
   throw fail(TOO_MANY_REQUESTS, "Too much feedback sent. Try again in an hour.");
  }
  db.update("INSERT INTO feedback(id,user_id,rating,category,message,created_at) VALUES(?,?,?,?,?,?)",
      RootsApi.id(), user.get("id"), value.rating(), value.category(), value.message().strip(),
      System.currentTimeMillis());
  return Map.of("submitted", true);
 }

 @GetMapping("/admin/feedback")
 List<Map<String,Object>> feedback(@RequestHeader(value=AUTH, required=false) String token) {
  auth.admin(token);
  return db.queryForList("SELECT f.id,u.name,f.rating,f.category,f.message,f.created_at FROM feedback f "
      + "JOIN app_users u ON u.id=f.user_id ORDER BY f.created_at DESC,f.id DESC");
 }
}
