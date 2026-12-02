package in.roots.api;

import java.io.IOException;
import java.net.URI;
import java.net.http.*;
import java.time.Duration;
import java.util.Map;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import com.fasterxml.jackson.databind.ObjectMapper;

/** Delivers verification codes. Add a class per gateway; the webhook one fits relays and most HTTP SMS APIs. */
public interface SmsSender {
 void send(String phone, String message) throws IOException, InterruptedException;
}

/** POSTs {"to","message","sender"} as JSON with a bearer token to ROOTS_SMS_URL. */
@Component
class WebhookSmsSender implements SmsSender {
 private final HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(5)).followRedirects(HttpClient.Redirect.NEVER).build();
 private final String url, token, sender;
 private final ObjectMapper json;
 WebhookSmsSender(@Value("${roots.sms.url}") String url, @Value("${roots.sms.token}") String token, @Value("${roots.sms.sender}") String sender, ObjectMapper json) {
  this.url = url; this.token = token; this.sender = sender; this.json = json;
 }
 @Override public void send(String phone, String message) throws IOException, InterruptedException {
  if (url.isBlank() || token.isBlank()) throw new IOException("SMS provider is not configured");
  var body = json.writeValueAsString(Map.of("to", "+91" + phone, "message", message, "sender", sender));
  var request = HttpRequest.newBuilder(URI.create(url)).timeout(Duration.ofSeconds(8))
    .header("Content-Type", "application/json").header("Authorization", "Bearer " + token)
    .POST(HttpRequest.BodyPublishers.ofString(body)).build();
  int status = client.send(request, HttpResponse.BodyHandlers.discarding()).statusCode();
  if (status < 200 || status >= 300) throw new IOException("SMS provider returned " + status);
 }
}
