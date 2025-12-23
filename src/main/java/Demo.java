

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.*;

import com.google.gson.*;

/**
 * Servlet implementation class Demo
 */
@WebServlet("/Demo")
public class Demo extends HttpServlet {
	private static final String API_URL = "https://chatgpt-42.p.rapidapi.com/matag2";
    private static final String API_KEY = "14bceefcbdmshf7e1cb649f45162p12739fjsn12a24817f01c";
    private static final String API_HOST = "chatgpt-42.p.rapidapi.com";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        if ("true".equals(req.getParameter("clear"))) {
            req.getSession().removeAttribute("chatHistory");
        }
        res.sendRedirect("demo.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws IOException, ServletException {

        String userMsg = req.getParameter("message");
        String aiReply = callAI(userMsg);

        HttpSession session = req.getSession();
        List<Map<String,String>> history =
                (List<Map<String,String>>) session.getAttribute("chatHistory");

        if (history == null) history = new ArrayList<>();

        Map<String,String> chat = new HashMap<>();
        chat.put("user", userMsg);
        chat.put("ai", aiReply);
        history.add(chat);

        session.setAttribute("chatHistory", history);
        req.getRequestDispatcher("demo.jsp").forward(req, res);
    }

    private String callAI(String message) {

        try {
            URL url = new URL(API_URL);
            HttpURLConnection con = (HttpURLConnection) url.openConnection();

            con.setRequestMethod("POST");
            con.setRequestProperty("x-rapidapi-key", API_KEY);
            con.setRequestProperty("x-rapidapi-host", API_HOST);
            con.setRequestProperty("Content-Type", "application/json");
            con.setDoOutput(true);

            // Build payload
            JsonObject payload = new JsonObject();

            JsonArray messages = new JsonArray();
            JsonObject msg = new JsonObject();
            msg.addProperty("role", "user");
            msg.addProperty("content", message);
            messages.add(msg);

            payload.add("messages", messages);
            payload.addProperty("temperature", 0.9);
            payload.addProperty("top_p", 0.9);
            payload.addProperty("max_tokens", 256);

            // Send request
            try (OutputStream os = con.getOutputStream()) {
                os.write(payload.toString().getBytes("UTF-8"));
            }

            // Read response
            BufferedReader br = new BufferedReader(
                    new InputStreamReader(con.getInputStream(), "UTF-8"));

            StringBuilder sb = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) {
                sb.append(line);
            }

            // ✅ OLD-COMPATIBLE GSON PARSING
            JsonParser parser = new JsonParser();
            JsonObject json = parser.parse(sb.toString()).getAsJsonObject();

            return json.get("result").getAsString();

        } catch (Exception e) {
            e.printStackTrace();
            return "⚠️ Unable to connect to AI service.";
        }
    }

}
