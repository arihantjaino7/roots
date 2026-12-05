package in.roots.api;

import java.io.IOException;
import java.net.http.*;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.springframework.web.util.UriComponentsBuilder;

import static in.roots.api.RootsApi.fail;
import static org.springframework.http.HttpStatus.SERVICE_UNAVAILABLE;

@Component
class OpenMeteo {
 private final HttpClient client = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(4)).build();
 private final ObjectMapper json;
 private final String geocodingUrl;
 private final String forecastUrl;

 OpenMeteo(ObjectMapper json, @Value("${roots.weather.geocoding-url}") String geocodingUrl,
     @Value("${roots.weather.forecast-url}") String forecastUrl) {
  this.json = json;
  this.geocodingUrl = geocodingUrl;
  this.forecastUrl = forecastUrl;
 }

 record Place(String name, String district, String state, double latitude, double longitude) {}

 List<Place> places(String query, String language) {
  var response = get(geocodingUrl, Map.of("name", query, "countryCode", "IN", "count", "10", "language", language));
  var places = new ArrayList<Place>();
  for (var row : response.path("results")) {
   if ("IN".equals(row.path("country_code").asText()) && row.path("latitude").isNumber()
       && row.path("longitude").isNumber() && row.path("name").isTextual()) {
    places.add(new Place(row.path("name").asText(), row.path("admin2").asText(),
        row.path("admin1").asText(), row.path("latitude").asDouble(), row.path("longitude").asDouble()));
   }
  }
  return places;
 }

 Map<String,Object> forecast(double latitude, double longitude) {
  var response = get(forecastUrl, Map.of("latitude", latitude, "longitude", longitude,
      "timezone", "auto", "forecast_days", 7,
      "current", "temperature_2m,weather_code,wind_speed_10m",
      "daily", "weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max"));
  if (!response.path("current").isObject() || !response.path("daily").path("time").isArray()) {
   throw fail(SERVICE_UNAVAILABLE, "Weather is temporarily unavailable.");
  }
  return Map.of("current", response.get("current"), "daily", response.get("daily"));
 }

 private JsonNode get(String url, Map<String,?> parameters) {
  var uri = UriComponentsBuilder.fromUriString(url);
  parameters.forEach((key, value) -> uri.queryParam(key, "{" + key + "}"));
  var request = HttpRequest.newBuilder(uri.encode().buildAndExpand(parameters).toUri())
      .timeout(Duration.ofSeconds(8)).GET().build();
  try {
   var response = client.send(request, HttpResponse.BodyHandlers.ofString());
   if (response.statusCode() == 200) {
    var data = json.readTree(response.body());
    if (data != null && data.isObject() && !data.path("error").asBoolean()) return data;
   }
  } catch (InterruptedException ex) {
   Thread.currentThread().interrupt();
  } catch (IOException ignored) {
   // The client can offer a retry without needing upstream details.
  }
  throw fail(SERVICE_UNAVAILABLE, "Weather is temporarily unavailable.");
 }
}
