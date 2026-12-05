package in.roots.api;

import java.nio.charset.StandardCharsets;
import java.security.*;
import java.time.Duration;
import java.util.*;
import java.net.URI;
import java.net.http.*;
import java.util.function.Function;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.annotation.Order;
import org.springframework.core.env.Environment;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.CannotCreateTransactionException;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.core.io.Resource;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import com.fasterxml.jackson.databind.ObjectMapper;
import static org.springframework.http.HttpStatus.*;

@RestController
@RequestMapping("/api")
public class RootsApi {
 private final JdbcTemplate db;
 private final boolean demo;
 private final String aiUrl;
 private final ObjectMapper json;
 private final HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(3)).build();
 private final SecureRandom random = new SecureRandom();
 private final SmsSender sms;
 private final RateLimiter limits;
 private final String smsTemplate;
 private final VideoStorage videos;
 private final TransactionTemplate transactions;
 private final int startPerIp, startPerPhone, verifyPerIp;
 static final Set<String> CROPS = Set.of("wheat", "rice", "apple", "coffee");
 public RootsApi(JdbcTemplate db, Environment env, ObjectMapper json, @Value("${roots.ai-url}") String aiUrl, SmsSender sms, RateLimiter limits,
   @Value("${roots.sms.template}") String smsTemplate, @Value("${roots.limits.start-per-ip-hour}") int startPerIp,
   @Value("${roots.limits.start-per-phone-hour}") int startPerPhone, @Value("${roots.limits.verify-per-ip-10min}") int verifyPerIp,
   VideoStorage videos, PlatformTransactionManager transactionManager) {
  this.db = db; this.demo = env.matchesProfiles("demo"); this.json = json; this.aiUrl = aiUrl; this.sms = sms; this.limits = limits;
  this.videos = videos; this.transactions = new TransactionTemplate(transactionManager);
  this.smsTemplate = smsTemplate; this.startPerIp = startPerIp; this.startPerPhone = startPerPhone; this.verifyPerIp = verifyPerIp;
 }
 static ResponseStatusException fail(org.springframework.http.HttpStatus status, String message) { return new ResponseStatusException(status, message); }
 static String hash(String value) {
  try { return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8))); }
  catch (NoSuchAlgorithmException ex) { throw new IllegalStateException(ex); }
 }
 static String id() { return UUID.randomUUID().toString(); }
 Map<String,Object> user(String authorization) {
  if (authorization == null || !authorization.startsWith("Bearer ")) throw fail(UNAUTHORIZED, "Please sign in again.");
  var rows = db.queryForList("SELECT u.* FROM app_users u JOIN sessions s ON s.user_id=u.id WHERE s.token_hash=? AND s.expires>?", hash(authorization.substring(7)), System.currentTimeMillis());
  if (rows.isEmpty()) throw fail(UNAUTHORIZED, "Your session has expired. Please sign in again.");
  return rows.getFirst();
 }
 Map<String,Object> admin(String auth) {
  var user = user(auth);
  if (!"admin".equals(user.get("role"))) throw fail(FORBIDDEN, "Only community admins can review experiences.");
  return user;
 }
 Map<String,Object> publicUser(Map<String,Object> row) {
  return Map.of("id", row.get("id"), "name", row.get("name"), "village", row.get("village"), "language", row.get("language"), "role", row.get("role"));
 }
 @GetMapping("/health") Map<String,Object> health() {
  db.queryForObject("SELECT 1", Integer.class);
  return Map.of("status", "up", "mode", demo ? "local-demo" : "service", "version", "0.2.0", "database", db.getDataSource() == null ? "unknown" : "connected");
 }
 public record Start(@Pattern(regexp="[6-9][0-9]{9}") String phone, @Size(max=60) String name, @Size(max=80) String village, @Pattern(regexp="en|hi") String language, boolean register) {}
 @PostMapping("/auth/start")
 // The response never reveals whether a number is registered; that is decided after the code is verified.
 synchronized Map<String,Object> start(@Valid @RequestBody Start request, HttpServletRequest http) {
  if (request.phone() == null || request.language() == null) throw fail(BAD_REQUEST, "Phone and language are required.");
  if (request.register() && (request.name() == null || request.name().isBlank())) throw fail(BAD_REQUEST, "Tell us your name.");
  if (!limits.allow("start:" + http.getRemoteAddr(), startPerIp, 3600000L)) throw fail(TOO_MANY_REQUESTS, "Too many code requests from this connection. Try again later.");
  long now = System.currentTimeMillis();
  int recent = db.queryForObject("SELECT COUNT(*) FROM challenges WHERE phone=? AND expires>?", Integer.class, request.phone(), now+270000);
  if (recent > 0) throw fail(TOO_MANY_REQUESTS, "Wait 30 seconds before requesting another code.");
  int lastHour = db.queryForObject("SELECT COUNT(*) FROM challenges WHERE phone=? AND expires>?", Integer.class, request.phone(), now-3300000);
  if (lastHour >= startPerPhone) throw fail(TOO_MANY_REQUESTS, "Too many codes for this number. Try again in an hour.");
  String challenge = id();
  String code = demo ? (request.phone().equals("9000000001") ? "654321" : "123456") : String.format("%06d", random.nextInt(1_000_000));
  db.update("INSERT INTO challenges VALUES(?,?,?,?,?,?,?,?,?)", challenge, request.phone(), hash(challenge+code), request.name() == null ? "" : request.name().trim(), request.village() == null ? "" : request.village().trim(), request.language(), now+300000, 0, false);
  if (demo) return Map.of("challengeId", challenge, "demoCode", code, "expiresIn", 300, "delivery", "local-demo", "message", "Local demo: no SMS is sent. Use the code shown here.");
  try {
   sms.send(request.phone(), smsTemplate.replace("{code}", code));
  } catch (Exception ex) {
   db.update("DELETE FROM challenges WHERE id=?", challenge);
   if (ex instanceof InterruptedException) Thread.currentThread().interrupt();
   throw fail(SERVICE_UNAVAILABLE, "We could not send the code. Please try again in a moment.");
  }
  return Map.of("challengeId", challenge, "expiresIn", 300, "delivery", "sms", "message", "We sent a 6-digit code by SMS.");
 }
 public record Verify(@NotBlank String challengeId, @Pattern(regexp="[0-9]{6}") String code) {}
 @PostMapping("/auth/verify")
 synchronized Map<String,Object> verify(@Valid @RequestBody Verify request, HttpServletRequest http) {
  if (!limits.allow("verify:" + http.getRemoteAddr(), verifyPerIp, 600000L)) throw fail(TOO_MANY_REQUESTS, "Too many attempts from this connection. Try again later.");
  var rows = db.queryForList("SELECT * FROM challenges WHERE id=?", request.challengeId());
  if (rows.isEmpty()) throw fail(BAD_REQUEST, "Request a new code.");
  var c = rows.getFirst();
  if ((Boolean)c.get("consumed") || ((Number)c.get("expires")).longValue()<System.currentTimeMillis()) throw fail(BAD_REQUEST, "This code has expired or was already used. Request a new code.");
  if (((Number)c.get("attempts")).intValue()>=5) throw fail(TOO_MANY_REQUESTS, "Too many attempts. Request a new code.");
  db.update("UPDATE challenges SET attempts=attempts+1 WHERE id=?", request.challengeId());
  if (!MessageDigest.isEqual(hash(request.challengeId()+request.code()).getBytes(StandardCharsets.UTF_8), c.get("code_hash").toString().getBytes(StandardCharsets.UTF_8))) throw fail(BAD_REQUEST, "That code does not match. Try again.");
  var users = db.queryForList("SELECT * FROM app_users WHERE phone=?", c.get("phone"));
  if (users.isEmpty()) {
   if (c.get("name").toString().isBlank()) {
    db.update("UPDATE challenges SET consumed=TRUE WHERE id=?", request.challengeId());
    throw fail(NOT_FOUND, "This number has not joined yet. Create an account first.");
   }
   db.update("INSERT INTO app_users VALUES(?,?,?,?,?,?)", id(), c.get("phone"), c.get("name"), c.get("village"), c.get("language"), "farmer");
  }
  db.update("UPDATE challenges SET consumed=TRUE WHERE id=?", request.challengeId());
  var u = db.queryForList("SELECT * FROM app_users WHERE phone=?", c.get("phone")).getFirst();
  byte[] bytes = new byte[32]; random.nextBytes(bytes);
  String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
  db.update("INSERT INTO sessions VALUES(?,?,?)", hash(token), u.get("id"), System.currentTimeMillis()+604800000);
  return Map.of("token", token, "user", publicUser(u));
 }
 @GetMapping("/me") Map<String,Object> me(@RequestHeader(value="Authorization", required=false) String auth) { return publicUser(user(auth)); }
 public record Profile(@NotBlank @Size(max=60) String name, @NotNull @Size(max=80) String village, @Pattern(regexp="en|hi") @NotNull String language) {}
 @PatchMapping("/me") Map<String,Object> profile(@RequestHeader(value="Authorization", required=false) String auth, @Valid @RequestBody Profile request) {
  var u = user(auth);
  db.update("UPDATE app_users SET name=?,village=?,language=? WHERE id=?", request.name().trim(), request.village().trim(), request.language(), u.get("id"));
  return me(auth);
 }
 @PostMapping("/auth/logout") Map<String,Boolean> logout(@RequestHeader(value="Authorization", required=false) String auth) {
  user(auth); db.update("DELETE FROM sessions WHERE token_hash=?", hash(auth.substring(7))); return Map.of("ok", true);
 }
 static final String POST_SELECT = "SELECT p.id,p.user_id,p.crop,p.title,p.body,p.language,p.photo,p.status,p.reason,p.created_at,p.sample,u.name,u.village,v.file_name AS video FROM posts p JOIN app_users u ON u.id=p.user_id LEFT JOIN post_videos v ON v.post_id=p.id ";
 List<Map<String,Object>> posts(String where, Object... args) {
  var rows = db.queryForList(POST_SELECT+where+" ORDER BY p.created_at DESC", args);
  return rows.stream().map(row -> {
   Map<String,Object> result = new LinkedHashMap<>(row);
   Object photo = result.get("photo");
   if (photo instanceof java.sql.Clob clob) {
    try { result.put("photo", clob.getSubString(1, (int)clob.length())); } catch (Exception ex) { result.remove("photo"); }
   }
   return result;
  }).toList();
 }
 @GetMapping("/posts") List<Map<String,Object>> feed(@RequestHeader(value="Authorization", required=false) String auth) { user(auth); return posts("WHERE p.status='approved'"); }
 @GetMapping("/posts/mine") List<Map<String,Object>> mine(@RequestHeader(value="Authorization", required=false) String auth) { return posts("WHERE p.user_id=?", user(auth).get("id")); }
 public record NewPost(@NotBlank @Size(max=20) String crop, @NotBlank @Size(max=120) String title, @NotBlank @Size(min=10,max=4000) String body, @NotNull @Pattern(regexp="en|hi") String language, @Size(max=4200000) String photo, boolean removeVideo) {}
 @PostMapping("/posts")
 @Transactional
 Map<String,Object> create(@RequestHeader(value="Authorization", required=false) String auth, @Valid @RequestBody NewPost p) {
  var owner = user(auth).get("id");
  validatePost(p);
  return createPost(owner, p, null);
 }
 @PostMapping(value="/posts/with-video", consumes=MediaType.MULTIPART_FORM_DATA_VALUE)
 Map<String,Object> createWithVideo(@RequestHeader(value="Authorization", required=false) String auth,
    @Valid @RequestPart("post") NewPost p, @RequestPart("video") MultipartFile video) {
  var owner = user(auth).get("id");
  validatePost(p);
  return saveWithVideo(owner, video, fileName -> createPost(owner, p, fileName));
 }
 private Map<String,Object> createPost(Object owner, NewPost p, String fileName) {
  String postId = id();
  db.update("INSERT INTO posts VALUES(?,?,?,?,?,?,?,?,?,?,?)", postId, owner, p.crop(), p.title().trim(),
      p.body().trim(), p.language(), p.photo(), "pending", "", System.currentTimeMillis(), false);
  if (fileName != null) db.update("INSERT INTO post_videos VALUES(?,?)", postId, fileName);
  return posts("WHERE p.id=?", postId).getFirst();
 }
 @PatchMapping("/posts/{id}")
 @Transactional
 Map<String,Object> edit(@RequestHeader(value="Authorization", required=false) String auth,
    @PathVariable String id, @Valid @RequestBody NewPost p) {
  var owner = user(auth).get("id");
  validatePost(p);
  return editPost(owner, id, p, null);
 }
 @PostMapping(value="/posts/{id}/with-video", consumes=MediaType.MULTIPART_FORM_DATA_VALUE)
 Map<String,Object> editWithVideo(@RequestHeader(value="Authorization", required=false) String auth,
    @PathVariable String id, @Valid @RequestPart("post") NewPost p, @RequestPart("video") MultipartFile video) {
  var owner = user(auth).get("id");
  validatePost(p);
  checkEditable(owner, id, false);
  return saveWithVideo(owner, video, fileName -> editPost(owner, id, p, fileName));
 }
 private Map<String,Object> saveWithVideo(Object owner, MultipartFile video,
     Function<String,Map<String,Object>> save) {
  if (!limits.allow("video:" + owner, 15, RateLimiter.MAX_WINDOW)) {
   throw fail(TOO_MANY_REQUESTS, "Too many video uploads. Try again in an hour.");
  }
  String fileName = videos.store(video);
  try {
   return transactions.execute(tx -> {
    discardOnRollback(fileName);
    return save.apply(fileName);
   });
  } catch (CannotCreateTransactionException ex) {
   videos.discard(fileName);
   throw ex;
  }
 }
 private void checkEditable(Object owner, String id, boolean lock) {
  var rows = db.queryForList("SELECT user_id,status FROM posts WHERE id=?" + (lock ? " FOR UPDATE" : ""), id);
  if (rows.isEmpty()) throw fail(NOT_FOUND, "Experience not found.");
  var existing = rows.getFirst();
  if (!owner.equals(existing.get("user_id"))) throw fail(FORBIDDEN, "You can only edit your own experience.");
  if ("approved".equals(existing.get("status"))) throw fail(CONFLICT, "Approved experiences cannot be edited. Share a new experience instead.");
 }
 private Map<String,Object> editPost(Object owner, String id, NewPost p, String fileName) {
  checkEditable(owner, id, true);
  db.update("UPDATE posts SET crop=?,title=?,body=?,language=?,photo=?,status='pending',reason='' WHERE id=?",
      p.crop(), p.title().trim(), p.body().trim(), p.language(), p.photo(), id);
  if (fileName != null || p.removeVideo()) {
   var oldFiles = db.queryForList("SELECT file_name FROM post_videos WHERE post_id=?", String.class, id);
   db.update("DELETE FROM post_videos WHERE post_id=?", id);
   if (fileName != null) db.update("INSERT INTO post_videos VALUES(?,?)", id, fileName);
   TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
    @Override public void afterCommit() { oldFiles.forEach(videos::discard); }
   });
  }
  return posts("WHERE p.id=?", id).getFirst();
 }
 private void discardOnRollback(String fileName) {
  TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
   @Override public void afterCompletion(int status) {
    if (status == STATUS_ROLLED_BACK) videos.discard(fileName);
   }
  });
 }
 private void validatePost(NewPost p) {
  if (!CROPS.contains(p.crop())) throw fail(BAD_REQUEST, "Choose a supported crop.");
  if (p.body().trim().length()<10) throw fail(BAD_REQUEST, "Describe your experience in at least 10 characters.");
  validatePhoto(p.photo());
 }
 @GetMapping("/posts/{id}/video")
 ResponseEntity<Resource> video(@RequestHeader(value="Authorization", required=false) String auth, @PathVariable String id) {
  var viewer = user(auth);
  var rows = db.queryForList("SELECT p.user_id,p.status,v.file_name FROM post_videos v "
      + "JOIN posts p ON p.id=v.post_id WHERE p.id=?", id);
  if (rows.isEmpty()) throw fail(NOT_FOUND, "Video not found.");
  var row = rows.getFirst();
  if (!"approved".equals(row.get("status")) && !viewer.get("id").equals(row.get("user_id"))
      && !"admin".equals(viewer.get("role"))) throw fail(NOT_FOUND, "Video not found.");
  var resource = videos.resource(row.get("file_name").toString());
  if (!resource.isReadable()) throw fail(NOT_FOUND, "Video not found.");
  return ResponseEntity.ok().cacheControl(CacheControl.noStore())
      .contentType(MediaType.valueOf("video/mp4")).header("X-Content-Type-Options", "nosniff").body(resource);
 }
 void validatePhoto(String photo) {
  if (photo == null || photo.isBlank()) return;
  try {
   boolean png = photo.startsWith("data:image/png;base64,"), jpg = photo.startsWith("data:image/jpeg;base64,");
   if (!png && !jpg) throw new IllegalArgumentException();
   byte[] bytes = Base64.getDecoder().decode(photo.substring(photo.indexOf(',')+1));
   if (bytes.length>3*1024*1024 || bytes.length<8) throw new IllegalArgumentException();
   if (png && !(bytes[0]==(byte)137 && bytes[1]==80 && bytes[2]==78 && bytes[3]==71)) throw new IllegalArgumentException();
   if (jpg && !(bytes[0]==(byte)255 && bytes[1]==(byte)216 && bytes[2]==(byte)255)) throw new IllegalArgumentException();
  } catch (IllegalArgumentException ex) { throw fail(BAD_REQUEST, "Choose a JPEG or PNG photo smaller than 3 MB."); }
 }
 @GetMapping("/saved") List<Map<String,Object>> saved(@RequestHeader(value="Authorization", required=false) String auth) {
  return posts("WHERE p.status='approved' AND p.id IN (SELECT post_id FROM bookmarks WHERE user_id=?)", user(auth).get("id"));
 }
 @PutMapping("/saved/{id}") synchronized Map<String,Boolean> save(@RequestHeader(value="Authorization", required=false) String auth, @PathVariable String id) {
  var u = user(auth);
  if (db.queryForObject("SELECT COUNT(*) FROM posts WHERE id=? AND status='approved'", Integer.class, id)==0) throw fail(NOT_FOUND, "This story is unavailable.");
  if (db.queryForObject("SELECT COUNT(*) FROM bookmarks WHERE user_id=? AND post_id=?", Integer.class, u.get("id"),id)==0) db.update("INSERT INTO bookmarks VALUES(?,?)",u.get("id"),id);
  return Map.of("saved", true);
 }
 @DeleteMapping("/saved/{id}") Map<String,Boolean> unsave(@RequestHeader(value="Authorization", required=false) String auth, @PathVariable String id) {
  db.update("DELETE FROM bookmarks WHERE user_id=? AND post_id=?", user(auth).get("id"),id); return Map.of("saved", false);
 }
 @GetMapping("/admin/posts") List<Map<String,Object>> queue(@RequestHeader(value="Authorization", required=false) String auth) { admin(auth); return posts(""); }
 public record Review(@NotNull @Pattern(regexp="approved|changes") String status, @NotNull @Size(max=240) String reason) {}
 @PatchMapping("/admin/posts/{id}") Map<String,Object> review(@RequestHeader(value="Authorization", required=false) String auth, @PathVariable String id, @Valid @RequestBody Review r) {
  admin(auth);
  if (r.status().equals("changes") && r.reason().isBlank()) throw fail(BAD_REQUEST, "Tell the farmer what needs changing.");
  int changed = db.update("UPDATE posts SET status=?,reason=? WHERE id=? AND status='pending'", r.status(), r.reason().trim(), id);
  if (changed==0) throw fail(CONFLICT, "This experience was already reviewed. Refresh the queue.");
  return posts("WHERE p.id=?",id).getFirst();
 }
 public record Question(@NotBlank @Size(max=1000) String question, @NotNull @Pattern(regexp="en|hi") String language) {}
 @PostMapping("/assistant") Map<?,?> assistant(@RequestHeader(value="Authorization", required=false) String auth, @Valid @RequestBody Question q) {
  user(auth);
  try {
   var request = HttpRequest.newBuilder(URI.create(aiUrl+"/ask")).timeout(Duration.ofSeconds(12)).header("Content-Type","application/json").POST(HttpRequest.BodyPublishers.ofString(json.writeValueAsString(q))).build();
   var response = client.send(request, HttpResponse.BodyHandlers.ofString());
   if (response.statusCode()!=200) throw new IllegalStateException();
   return json.readValue(response.body(), Map.class);
  } catch (Exception ex) { throw fail(SERVICE_UNAVAILABLE, "Beej is resting. Please try again in a moment."); }
 }
 @GetMapping("/communities") List<Map<String,Object>> communities(@RequestHeader(value="Authorization", required=false) String auth) {
  user(auth);
  return List.of(Map.of("name","Wheat growers · Ludhiana","latitude",30.90,"longitude",75.85,"crop","wheat"), Map.of("name","Rice growers · Patna","latitude",25.61,"longitude",85.14,"crop","rice"), Map.of("name","Apple growers · Shimla","latitude",31.10,"longitude",77.17,"crop","apple"), Map.of("name","Coffee growers · Kodagu","latitude",12.42,"longitude",75.74,"crop","coffee"));
 }
}

@Component
@Order(1)
class DemoSeed implements CommandLineRunner {
 private final JdbcTemplate db; private final Environment env;
 DemoSeed(JdbcTemplate db, Environment env) { this.db=db; this.env=env; }
 @Override @Transactional public void run(String... args) {
  if (!env.matchesProfiles("demo")) return;
  if (db.queryForObject("SELECT COUNT(*) FROM app_users",Integer.class)>0) return;
  db.update("INSERT INTO app_users VALUES(?,?,?,?,?,?)","demo-farmer","9876543210","Mohan Singh","Ludhiana, Punjab","en","farmer");
  db.update("INSERT INTO app_users VALUES(?,?,?,?,?,?)","demo-admin","9000000001","ROOTS reviewer","Community team","en","admin");
  String[][] samples = {{"wheat","A little lesson from my wheat field.","This season I kept a notebook of sowing dates and watering days. Comparing it with last year helped me ask better questions at the local agriculture centre."}, {"rice","What I learned this rice season.","I took a photograph from the same spot every week. The pictures made it easier to discuss uneven growth with the extension officer."}, {"apple","A day in the apple orchard.","We labelled the rows and recorded the dates of orchard work. It has been easier for the family to keep track of what is already done."}, {"coffee","From our coffee farm.","I started recording rainfall and field observations in one place. These are my personal observations, not recommendations for another farm."}};
  for (int i=0;i<samples.length;i++) db.update("INSERT INTO posts VALUES(?,?,?,?,?,?,?,?,?,?,?)","sample-"+i,"demo-farmer",samples[i][0],samples[i][1],samples[i][2],"en",null,"approved","",System.currentTimeMillis()-(i+1)*86400000L,true);
  db.update("INSERT INTO posts VALUES(?,?,?,?,?,?,?,?,?,?,?)","sample-pending","demo-farmer","wheat","My field diary is ready to share.","I have started noting the dates and taking photos of the same row. This is a sample submission for demonstrating the review process.","en",null,"pending","",System.currentTimeMillis(),true);
 }
}
