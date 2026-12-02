package in.roots.api;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.concurrent.*;
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.WebApplicationType;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.test.context.*;
import org.springframework.test.web.servlet.MockMvc;
import com.fasterxml.jackson.databind.ObjectMapper;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import static org.assertj.core.api.Assertions.*;

/** No profile: the production path, with a fake SMS gateway on localhost. */
@SpringBootTest(properties={"spring.datasource.url=jdbc:h2:mem:roots-prod;MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1", "roots.sms.token=gateway-secret", "roots.bootstrap-admin-phone=9222222222", "roots.limits.start-per-ip-hour=5"})
@AutoConfigureMockMvc
class RootsApiProductionTest {
 static final BlockingQueue<Map<?,?>> sent = new LinkedBlockingQueue<>();
 static volatile int gatewayStatus = 200;
 static HttpServer gateway;
 @Autowired MockMvc mvc; @Autowired ObjectMapper json; @Autowired org.springframework.jdbc.core.JdbcTemplate db;
 @DynamicPropertySource static void sms(DynamicPropertyRegistry r) throws Exception {
  gateway = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
  gateway.createContext("/send", ex -> {
   var body = new String(ex.getRequestBody().readAllBytes(), StandardCharsets.UTF_8);
   if ("Bearer gateway-secret".equals(ex.getRequestHeaders().getFirst("Authorization")) && gatewayStatus == 200) sent.add(new ObjectMapper().readValue(body, Map.class));
   ex.sendResponseHeaders("Bearer gateway-secret".equals(ex.getRequestHeaders().getFirst("Authorization")) ? gatewayStatus : 401, -1); ex.close();
  });
  gateway.start();
  r.add("roots.sms.url", () -> "http://127.0.0.1:" + gateway.getAddress().getPort() + "/send");
 }
 @AfterAll static void stop() { gateway.stop(0); }
 @BeforeEach void reset() { sent.clear(); gatewayStatus = 200; }
 Map<?,?> call(String path, Map<String,Object> body, int status, String ip) throws Exception {
  var response = mvc.perform(post("/api"+path).with(r -> { r.setRemoteAddr(ip); return r; }).contentType("application/json").content(json.writeValueAsString(body))).andExpect(status().is(status)).andReturn().getResponse();
  return json.readValue(response.getContentAsString(), Map.class);
 }
 String smsCode(String phone) throws Exception {
  var message = sent.poll(5, TimeUnit.SECONDS);
  assertThat(message).isNotNull();
  assertThat(message.get("to")).isEqualTo("+91" + phone);
  var matcher = java.util.regex.Pattern.compile("\\b(\\d{6})\\b").matcher(message.get("message").toString());
  assertThat(matcher.find()).isTrue();
  return matcher.group(1);
 }

 @Test void codesAreSentBySmsAndNeverReturned() throws Exception {
  var c = call("/auth/start", Map.of("phone","9333300001","language","en","register",true,"name","Asha"), 200, "10.0.0.1");
  assertThat(c.containsKey("demoCode")).isFalse();
  assertThat(c.get("delivery")).isEqualTo("sms");
  String code = smsCode("9333300001");
  call("/auth/verify", Map.of("challengeId", c.get("challengeId"), "code", code.equals("000000") ? "000001" : "000000"), 400, "10.0.0.1");
  var user = (Map<?,?>)call("/auth/verify", Map.of("challengeId", c.get("challengeId"), "code", code), 200, "10.0.0.1").get("user");
  assertThat(user.get("role")).isEqualTo("farmer");
 }

 @Test void demoAccountsDoNotExistAndBootstrapAdminDoes() throws Exception {
  var demoAdmin = call("/auth/start", Map.of("phone","9000000001","language","en","register",false), 200, "10.0.0.2");
  call("/auth/verify", Map.of("challengeId", demoAdmin.get("challengeId"), "code", smsCode("9000000001")), 404, "10.0.0.2");
  var admin = call("/auth/start", Map.of("phone","9222222222","language","en","register",false), 200, "10.0.0.2");
  var user = (Map<?,?>)call("/auth/verify", Map.of("challengeId", admin.get("challengeId"), "code", smsCode("9222222222")), 200, "10.0.0.2").get("user");
  assertThat(user.get("role")).isEqualTo("admin");
 }

 @Test void unknownAndKnownNumbersLookTheSame() throws Exception {
  var unknown = call("/auth/start", Map.of("phone","9333300003","language","en","register",false), 200, "10.0.0.3");
  db.update("INSERT INTO app_users VALUES(?,?,?,?,?,?)","known-farmer","9333300099","Known farmer","Patna","en","farmer");
  var known = call("/auth/start", Map.of("phone","9333300099","language","en","register",true,"name","Someone"), 200, "10.0.0.3");
  assertThat(unknown.keySet()).isEqualTo(known.keySet());
  assertThat(unknown.get("message")).isEqualTo(known.get("message"));
 }

 @Test void gatewayFailureIsReportedAndDoesNotStartCooldown() throws Exception {
  gatewayStatus = 500;
  call("/auth/start", Map.of("phone","9333300004","language","en","register",true,"name","Ravi"), 503, "10.0.0.4");
  gatewayStatus = 200;
  call("/auth/start", Map.of("phone","9333300004","language","en","register",true,"name","Ravi"), 200, "10.0.0.4");
  call("/auth/start", Map.of("phone","9333300004","language","en","register",true,"name","Ravi"), 429, "10.0.0.4");
 }

 @Test void perConnectionLimit() throws Exception {
  for (int i = 0; i < 5; i++) call("/auth/start", Map.of("phone","94444000" + (10 + i),"language","en","register",true,"name","Test"), 200, "10.0.0.5");
  var blocked = call("/auth/start", Map.of("phone","9444400020","language","en","register",true,"name","Test"), 429, "10.0.0.5");
  assertThat(blocked.get("message").toString()).contains("connection");
  call("/auth/start", Map.of("phone","9444400021","language","en","register",true,"name","Test"), 200, "10.0.0.6");
 }

 static void boots(String... properties) {
  var args = new ArrayList<>(List.of("--spring.datasource.url=jdbc:h2:mem:guard-" + UUID.randomUUID() + ";MODE=MySQL;DATABASE_TO_LOWER=TRUE"));
  for (var p : properties) args.add("--" + p);
  new SpringApplicationBuilder(RootsApplication.class).web(WebApplicationType.NONE).run(args.toArray(String[]::new)).close();
 }
 @Test void unsafeConfigurationsRefuseToStart() {
  assertThatThrownBy(() -> boots()).hasStackTraceContaining("SMS provider not configured");
  assertThatThrownBy(() -> boots("roots.sms.url=http://sms.example.com/send", "roots.sms.token=x")).hasStackTraceContaining("must use https");
  assertThatThrownBy(() -> boots("spring.profiles.active=demo", "server.address=0.0.0.0")).hasStackTraceContaining("must listen on 127.0.0.1");
  assertThatCode(() -> boots("spring.profiles.active=demo")).doesNotThrowAnyException();
 }
}
