package in.roots.api;
import java.util.*;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import com.fasterxml.jackson.databind.ObjectMapper;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import static org.assertj.core.api.Assertions.*;

@SpringBootTest(properties={"spring.datasource.url=jdbc:h2:mem:roots-test;MODE=MySQL;DATABASE_TO_LOWER=TRUE;DB_CLOSE_DELAY=-1", "roots.limits.start-per-ip-hour=1000", "roots.limits.verify-per-ip-10min=1000"})
@AutoConfigureMockMvc @ActiveProfiles("demo")
class RootsApiTest {
 @Autowired MockMvc mvc; @Autowired ObjectMapper json; @Autowired org.springframework.jdbc.core.JdbcTemplate db;
 Map<?,?> postJson(String path, Map<String,Object> body, int status) throws Exception {
  var response = mvc.perform(post("/api"+path).contentType("application/json").content(json.writeValueAsString(body))).andExpect(status().is(status)).andReturn().getResponse();
  return json.readValue(response.getContentAsString(),Map.class);
 }
 String login(String phone, String code) throws Exception {
  var challenge = postJson("/auth/start",Map.of("phone",phone,"language","en","register",false),200);
  return (String)postJson("/auth/verify",Map.of("challengeId",challenge.get("challengeId"),"code",code),200).get("token");
 }
 @Test void farmerSubmissionApprovalAndPersistence() throws Exception {
  mvc.perform(get("/api/posts")).andExpect(status().isUnauthorized());
  String farmer=login("9876543210","123456"), admin=login("9000000001","654321");
  mvc.perform(get("/api/admin/posts").header("Authorization","Bearer "+farmer)).andExpect(status().isForbidden());
  var response = mvc.perform(post("/api/posts").header("Authorization","Bearer "+farmer).contentType("application/json").content(json.writeValueAsString(Map.of("crop","wheat","title","My real field experience","body","I recorded my observations every morning this week.","language","en")))).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("pending")).andReturn().getResponse();
  String id = (String)json.readValue(response.getContentAsString(),Map.class).get("id");
  var feed=mvc.perform(get("/api/posts").header("Authorization","Bearer "+farmer)).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
  assertThat(feed).doesNotContain(id);
  mvc.perform(patch("/api/admin/posts/"+id).header("Authorization","Bearer "+farmer).contentType("application/json").content("{\"status\":\"approved\",\"reason\":\"\"}")).andExpect(status().isForbidden());
  mvc.perform(patch("/api/admin/posts/"+id).header("Authorization","Bearer "+admin).contentType("application/json").content("{\"status\":\"approved\",\"reason\":\"\"}")).andExpect(status().isOk());
  mvc.perform(patch("/api/admin/posts/"+id).header("Authorization","Bearer "+admin).contentType("application/json").content("{\"status\":\"changes\",\"reason\":\"test\"}")).andExpect(status().isConflict());
  for (int i=0;i<2;i++) mvc.perform(put("/api/saved/"+id).header("Authorization","Bearer "+farmer)).andExpect(status().isOk());
  mvc.perform(get("/api/saved").header("Authorization","Bearer "+farmer)).andExpect(status().isOk()).andExpect(jsonPath("$[0].id").value(id));
  mvc.perform(get("/api/posts").header("Authorization","Bearer "+farmer)).andExpect(status().isOk()).andExpect(jsonPath("$[0].id").value(id));
  mvc.perform(patch("/api/me").header("Authorization","Bearer "+farmer).contentType("application/json").content("{\"name\":\"Mohan Singh\",\"village\":\"Ludhiana\",\"language\":\"hi\"}")).andExpect(status().isOk()).andExpect(jsonPath("$.language").value("hi"));
  mvc.perform(patch("/api/admin/posts/sample-pending").header("Authorization","Bearer "+admin).contentType("application/json").content("{\"status\":\"changes\",\"reason\":\"\"}")).andExpect(status().isBadRequest());
  mvc.perform(patch("/api/admin/posts/sample-pending").header("Authorization","Bearer "+admin).contentType("application/json").content("{\"status\":\"changes\",\"reason\":\"Please explain more.\"}")).andExpect(status().isOk());
  var edited = json.writeValueAsString(Map.of("crop","rice","title","Updated field diary","body","More detail about my observations in the rice field.","language","en"));
  mvc.perform(patch("/api/posts/sample-pending").header("Authorization","Bearer "+admin).contentType("application/json").content(edited)).andExpect(status().isForbidden());
  mvc.perform(patch("/api/posts/sample-pending").header("Authorization","Bearer "+farmer).contentType("application/json").content(edited)).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("pending")).andExpect(jsonPath("$.reason").value(""));
  mvc.perform(post("/api/posts").header("Authorization","Bearer "+farmer).contentType("application/json").content(json.writeValueAsString(Map.of("crop","wheat","title","Invalid image","body","Some field observations today.","language","en","photo","data:image/png;base64,bm90YW5pbWFnZQ==")))).andExpect(status().isBadRequest());
  mvc.perform(post("/api/auth/logout").header("Authorization","Bearer "+farmer)).andExpect(status().isOk());
  mvc.perform(get("/api/me").header("Authorization","Bearer "+farmer)).andExpect(status().isUnauthorized());
 }
 @Test void registrationAndCodesAreValidated() throws Exception {
  postJson("/auth/start",Map.of("phone","123","language","en","register",true,"name","Test"),400);
  // Registering an existing number looks identical to a new one and signs in to the existing account.
  db.update("INSERT INTO app_users VALUES(?,?,?,?,?,?)","existing-farmer","9888800004","Existing farmer","Patna","en","farmer");
  var existing=postJson("/auth/start",Map.of("phone","9888800004","language","en","register",true,"name","Someone else"),200);
  var signedIn=postJson("/auth/verify",Map.of("challengeId",existing.get("challengeId"),"code","123456"),200);
  assertThat(((Map<?,?>)signedIn.get("user")).get("name")).isEqualTo("Existing farmer");
  // An unknown number gets a code too; only after verifying it does the owner learn it has not joined.
  var unknown=postJson("/auth/start",Map.of("phone","9888800003","language","en","register",false),200);
  postJson("/auth/verify",Map.of("challengeId",unknown.get("challengeId"),"code","123456"),404);
  postJson("/auth/verify",Map.of("challengeId",unknown.get("challengeId"),"code","123456"),400);
  var c=postJson("/auth/start",Map.of("phone","9888800001","language","hi","register",true,"name","किसान साथी","village","गाँव"),200);
  postJson("/auth/verify",Map.of("challengeId",c.get("challengeId"),"code","000000"),400);
  var verified=postJson("/auth/verify",Map.of("challengeId",c.get("challengeId"),"code","123456"),200);
  assertThat(((Map<?,?>)verified.get("user")).get("role")).isEqualTo("farmer");
  assertThat(((Map<?,?>)verified.get("user")).get("name")).isEqualTo("किसान साथी");
  postJson("/auth/verify",Map.of("challengeId",c.get("challengeId"),"code","123456"),400);
 }
 @Test void codeAttemptLimitAndResendCooldown() throws Exception {
  var c=postJson("/auth/start",Map.of("phone","9888800002","language","en","register",true,"name","Test"),200);
  postJson("/auth/start",Map.of("phone","9888800002","language","en","register",true,"name","Test"),429);
  for(int i=0;i<5;i++)postJson("/auth/verify",Map.of("challengeId",c.get("challengeId"),"code","000000"),400);
  postJson("/auth/verify",Map.of("challengeId",c.get("challengeId"),"code","123456"),429);
 }
}
