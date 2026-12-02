package in.roots.api;

import java.net.URI;
import org.slf4j.*;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.core.annotation.Order;
import org.springframework.core.env.Environment;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** Refuses unsafe configurations before the API accepts requests. */
@Component
class StartupGuard {
 private static final Logger log = LoggerFactory.getLogger(StartupGuard.class);
 StartupGuard(Environment env, @Value("${server.address}") String bind, @Value("${roots.allow-demo-non-loopback}") boolean allowRemoteDemo,
   @Value("${roots.sms.url}") String smsUrl, @Value("${roots.sms.token}") String smsToken, @Value("${spring.datasource.url}") String dbUrl) {
  if (env.matchesProfiles("demo")) {
   if (!loopback(bind) && !allowRemoteDemo) throw new IllegalStateException("The demo profile shows fixed codes and must listen on 127.0.0.1. Set ROOTS_ALLOW_DEMO_NON_LOOPBACK=true only inside a private container.");
   log.warn("DEMO PROFILE: fixed verification codes and a seeded admin account are active. Never expose this server.");
   return;
  }
  if (smsUrl.isBlank() || smsToken.isBlank()) throw new IllegalStateException("SMS provider not configured. Set ROOTS_SMS_URL and ROOTS_SMS_TOKEN, or start the local demo with SPRING_PROFILES_ACTIVE=demo.");
  var host = URI.create(smsUrl).getHost();
  if (!smsUrl.startsWith("https://") && !(smsUrl.startsWith("http://") && loopback(host))) throw new IllegalStateException("ROOTS_SMS_URL must use https.");
  if (dbUrl.startsWith("jdbc:h2:")) log.warn("Using the local H2 database. Set DB_URL to MySQL for a pilot.");
 }
 static boolean loopback(String host) {
  return host != null && (host.equals("127.0.0.1") || host.equals("localhost") || host.equals("::1") || host.equals("[::1]"));
 }
}

/** Creates or promotes the admin named by ROOTS_BOOTSTRAP_ADMIN_PHONE. They still sign in with a code sent to that phone. */
@Component
@Order(100)
class AdminBootstrap implements CommandLineRunner {
 private static final Logger log = LoggerFactory.getLogger(AdminBootstrap.class);
 private final JdbcTemplate db; private final String phone, name;
 AdminBootstrap(JdbcTemplate db, @Value("${roots.bootstrap-admin-phone}") String phone, @Value("${roots.bootstrap-admin-name}") String name) {
  this.db = db; this.phone = phone.trim(); this.name = name.trim();
 }
 @Override public void run(String... args) {
  if (phone.isEmpty()) return;
  if (!phone.matches("[6-9][0-9]{9}")) throw new IllegalStateException("ROOTS_BOOTSTRAP_ADMIN_PHONE must be a 10-digit Indian mobile number.");
  var rows = db.queryForList("SELECT role FROM app_users WHERE phone=?", phone);
  if (rows.isEmpty()) db.update("INSERT INTO app_users VALUES(?,?,?,?,?,?)", RootsApi.id(), phone, name.isEmpty() ? "ROOTS reviewer" : name, "Community team", "en", "admin");
  else if (!"admin".equals(rows.getFirst().get("role"))) db.update("UPDATE app_users SET role='admin' WHERE phone=?", phone);
  else return;
  log.warn("Admin access granted to ******{}", phone.substring(6));
 }
}

/** Removes expired codes, sessions and rate-limit buckets. */
@Component
class Maintenance {
 private final JdbcTemplate db; private final RateLimiter limits;
 Maintenance(JdbcTemplate db, RateLimiter limits) { this.db = db; this.limits = limits; }
 @Scheduled(initialDelay = 60000, fixedDelay = 3600000)
 void purge() {
  long now = System.currentTimeMillis();
  db.update("DELETE FROM challenges WHERE expires<?", now - RateLimiter.MAX_WINDOW);
  db.update("DELETE FROM sessions WHERE expires<?", now);
  limits.purge();
 }
}
