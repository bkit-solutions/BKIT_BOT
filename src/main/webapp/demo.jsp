<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.*,org.apache.commons.text.StringEscapeUtils" %>
<!DOCTYPE html>
<html>
<head>
    <title>BKIT AI Assistant</title>

    <!-- Tailwind -->
    <script src="https://cdn.tailwindcss.com"></script>

    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <style>
        pre {
            background: #0f172a;
            color: #e5e7eb;
            padding: 1rem;
            border-radius: 0.5rem;
            overflow-x: auto;
            position: relative;
            font-size: 0.85rem;
        }
        .copy-btn {
            position: absolute;
            top: 6px;
            right: 8px;
            background: #2563eb;
            color: #fff;
            padding: 4px 8px;
            border-radius: 4px;
            font-size: 0.7rem;
            cursor: pointer;
        }
        .fade-in {
            animation: fade 0.4s ease-in;
        }
        @keyframes fade {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }
    </style>
</head>

<body class="bg-gray-100 h-screen flex overflow-hidden">

<!-- Sidebar -->
<aside class="w-64 bg-white border-r p-5 space-y-4">
    <h2 class="text-xl font-bold text-blue-600">🎓 BKIT AI</h2>

    <form action="Demo" method="get">
        <button name="clear" value="true"
                class="w-full bg-red-500 text-white py-2 rounded hover:bg-red-600">
            New Chat
        </button>
    </form>

    <button onclick="toggleTheme()"
            class="w-full bg-gray-800 text-white py-2 rounded">
        Toggle Theme
    </button>

    <div class="text-sm pt-3">
        <p class="font-semibold mb-2">Quick Prompts</p>
        <button onclick="insertPrompt('Explain REST API with example')"
                class="text-blue-600 block mb-1">Explain REST API</button>
        <button onclick="insertPrompt('Write Java Bubble Sort program')"
                class="text-blue-600 block mb-1">Bubble Sort (Java)</button>
    </div>
</aside>

<!-- Main Chat -->
<div class="flex-1 flex flex-col">

    <!-- Header -->
    <header class="bg-blue-600 text-white p-4 text-center shadow">
        <h1 class="text-2xl font-semibold">🤖 BKIT AI Learning Assistant</h1>
        <p class="text-sm opacity-90">Ask coding, exams, projects & concepts</p>
    </header>

    <!-- Chat Area -->
    <main id="chatArea" class="flex-1 overflow-y-auto p-6">
        <div class="max-w-4xl mx-auto space-y-6">

            <!-- Welcome -->
            <div class="bg-blue-50 border border-blue-200 p-4 rounded-lg text-sm">
                👋 Welcome to <b>BKIT AI</b>!  
                Ask anything related to programming, exams, projects & careers.
            </div>

            <%
                HttpSession sessionObj = request.getSession();
                List<Map<String,String>> history =
                        (List<Map<String,String>>) sessionObj.getAttribute("chatHistory");

                if (history != null) {
                    for (Map<String,String> chat : history) {
                        String user = StringEscapeUtils.escapeHtml4(chat.get("user"));
                        String ai = StringEscapeUtils.escapeHtml4(chat.get("ai"));
                        ai = ai.replaceAll("(?s)```(.*?)```",
                            "<pre><button class='copy-btn' onclick='copyCode(this)'>Copy</button><code>$1</code></pre>");
            %>

            <!-- User -->
            <div class="flex justify-end fade-in">
                <div class="bg-blue-600 text-white px-4 py-2 rounded-lg max-w-[70%] text-sm">
                    <%= user %>
                </div>
            </div>

            <!-- AI -->
            <div class="flex justify-start fade-in">
                <div class="bg-white border px-4 py-3 rounded-lg max-w-[80%] text-sm leading-relaxed">
                    <b class="text-blue-600">BKIT AI:</b><br>
                    <%= ai %>
                </div>
            </div>

            <%
                    }
                }
            %>
        </div>
    </main>

    <!-- Input -->
    <footer class="bg-white border-t p-4">
        <form action="Demo" method="post"
              class="max-w-4xl mx-auto flex gap-2"
              onsubmit="showLoader()">

            <textarea name="message" required rows="2"
                      class="flex-1 border rounded p-3 text-sm"
                      placeholder="Type your question here..."></textarea>

            <button class="bg-blue-600 text-white px-6 rounded flex items-center gap-2">
                <span id="btnText">Send</span>
                <span id="loader"
                      class="hidden animate-spin h-4 w-4 border-2 border-white border-t-transparent rounded-full"></span>
            </button>
        </form>
    </footer>
</div>

<script>
    function showLoader() {
        document.getElementById("btnText").innerText = "Thinking";
        document.getElementById("loader").classList.remove("hidden");
    }

    function copyCode(btn) {
        navigator.clipboard.writeText(btn.nextElementSibling.innerText);
        btn.innerText = "Copied!";
        setTimeout(() => btn.innerText = "Copy", 1500);
    }

    function insertPrompt(text) {
        document.querySelector("textarea").value = text;
    }

    function toggleTheme() {
        document.body.classList.toggle("bg-gray-900");
        document.body.classList.toggle("text-white");
    }

    window.onload = () => {
        const chat = document.getElementById("chatArea");
        chat.scrollTop = chat.scrollHeight;
    };
</script>

</body>
</html>
