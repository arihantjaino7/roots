package in.roots.api;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.web.servlet.config.annotation.*;

@SpringBootApplication
@EnableScheduling
public class RootsApplication {
 public static void main(String[] args) { SpringApplication.run(RootsApplication.class, args); }
 @Bean WebMvcConfigurer cors(@Value("${roots.cors-origins}") String origins) {
  return new WebMvcConfigurer() {
   @Override public void addCorsMappings(CorsRegistry registry) {
    registry.addMapping("/api/**").allowedOrigins(origins.split(","))
      .allowedMethods("GET", "HEAD", "POST", "PUT", "DELETE", "PATCH", "OPTIONS")
      .allowedHeaders("Content-Type", "Authorization", "Range");
   }
  };
 }
}
