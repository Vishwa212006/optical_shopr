<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
        response.sendRedirect("index.html");
        return;
    }
%>
<%@ page import="java.sql.*" %>
<%
Class.forName("com.mysql.cj.jdbc.Driver");
// Ensure you replace "your_db_password" with your actual MySQL password
Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");

%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ClearVision Optics - Home</title>
    <style>
        * { box-sizing: border-box; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; margin: 0; padding: 0; }
        body { color: #333; background-color: #f4f7f6; overflow-x: hidden; scroll-behavior: smooth; }

        .bg-image {
            position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: linear-gradient(rgba(255, 255, 255, 0.65), rgba(255, 255, 255, 0.65)), 
                        url('https://images.unsplash.com/photo-1511499767150-a48a237f0083?ixlib=rb-1.2.1&auto=format&fit=crop&w=1920&q=80') no-repeat center center/cover;
            z-index: -1; animation: bgZoom 40s infinite alternate ease-in-out;
        }
        @keyframes bgZoom { 0% { transform: scale(1); } 100% { transform: scale(1.05); } }

        .navbar {
            background: rgba(255, 255, 255, 0.98); padding: 15px 40px;
            display: flex; justify-content: space-between; align-items: center;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05); position: sticky; top: 0; z-index: 100;
        }
        .navbar .logo { color: #222; font-size: 26px; font-weight: 800; text-decoration: none; letter-spacing: 1px;}
        .navbar .logo span { color: #007BFF; }
        .nav-links { list-style: none; display: flex; gap: 25px; align-items: center; }
        .nav-links li a { color: #444; text-decoration: none; font-size: 16px; font-weight: 600; transition: 0.3s; }
        .nav-links li a:hover { color: #007BFF; }
        .btn-logout { background: #dc3545; color: white !important; padding: 8px 20px; border-radius: 25px; }
        .btn-logout:hover { background: #c82333; }

        .container { max-width: 1300px; margin: 0 auto; padding: 0 20px; position: relative; }

        .corner-stats {
            position: absolute; top: 30px; right: 20px;
            background: white; padding: 15px 25px; border-radius: 10px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1); border-left: 5px solid #007BFF; text-align: right; z-index: 10;
        }
        .corner-stats h3 { color: #007BFF; font-size: 18px; margin-bottom: 5px; }
        .corner-stats p { font-size: 14px; color: #555; margin-bottom: 3px; }
        .corner-stats strong { color: #222; }
        .corner-stats .time { font-size: 12px; color: #888; }

        .hero { padding: 80px 0 60px; max-width: 700px; }
        .hero h1 { font-size: 48px; color: #111; margin-bottom: 20px; line-height: 1.2; }
        .hero p { font-size: 18px; color: #444; margin-bottom: 30px; line-height: 1.6; font-weight: 500;}
        .btn-hero { background: #007BFF; color: white; padding: 15px 30px; text-decoration: none; font-size: 18px; font-weight: bold; border-radius: 30px; box-shadow: 0 10px 20px rgba(0,123,255,0.3); transition: 0.3s; display: inline-block; }
        .btn-hero:hover { background: #0056b3; transform: translateY(-3px); }

        .section-title { text-align: center; font-size: 32px; margin: 60px 0 40px; color: #222; font-weight: 800; }
        .section-title span { color: #007BFF; }

        .category-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 30px; margin-bottom: 60px; }
        .category-card { background: white; padding: 30px; border-radius: 15px; text-align: center; box-shadow: 0 5px 20px rgba(0,0,0,0.05); transition: 0.3s; cursor: pointer; border: 1px solid #eee; }
        .category-card:hover { transform: translateY(-10px); border-color: #007BFF; box-shadow: 0 15px 30px rgba(0,123,255,0.1); }
        .category-card h3 { font-size: 22px; color: #222; margin-bottom: 10px; }
        .category-card p { color: #777; font-size: 15px; }

        .product-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 25px; margin-bottom: 80px; }
        .product-card { background: white; border: 1px solid #eaeaea; border-radius: 12px; padding: 20px; text-align: center; transition: 0.3s; box-shadow: 0 5px 15px rgba(0,0,0,0.03); }
        .product-card:hover { transform: translateY(-8px); box-shadow: 0 15px 30px rgba(0,0,0,0.1); border-color: #007BFF; }
        .product-card img { width: 100%; height: 180px; object-fit: cover; border-radius: 8px; margin-bottom: 15px; background: #f9f9f9; }
        .product-card h3 { font-size: 18px; margin-bottom: 8px; color: #222; font-weight: 700; }
        .product-card .price { font-size: 22px; color: #007BFF; font-weight: 800; margin-bottom: 15px; }
        .product-actions { display: flex; gap: 10px; justify-content: center; }
        .btn-buy, .btn-cart { padding: 10px 15px; border: none; border-radius: 6px; cursor: pointer; font-weight: bold; transition: 0.3s; font-size: 14px; flex: 1; }
        .btn-buy { background: #222; color: white; } .btn-buy:hover { background: #444; }
        .btn-cart { background: #007BFF; color: white; } .btn-cart:hover { background: #0056b3; }

        .features-banner { background: #fff; border-radius: 15px; padding: 40px; display: flex; justify-content: space-around; text-align: center; box-shadow: 0 10px 30px rgba(0,0,0,0.05); margin-bottom: 80px; border: 1px solid #eee; }
        .feature-item h4 { color: #007BFF; font-size: 20px; margin-bottom: 10px; }
        .feature-item p { color: #666; font-size: 15px; }

        .info-section { display: flex; gap: 40px; margin-bottom: 80px; }
        .info-box { flex: 1; background: white; padding: 40px; border-radius: 15px; box-shadow: 0 10px 30px rgba(0,0,0,0.05); border: 1px solid #eee; }
        .info-box h3 { color: #222; margin-bottom: 20px; font-size: 26px; }
        .info-box p { line-height: 1.7; color: #555; margin-bottom: 15px; font-size: 16px; }
        
        footer { background: #222; color: white; padding: 50px 20px; text-align: center; }
        footer h2 { margin-bottom: 15px; color: #007BFF; }
        footer p { color: #aaa; margin-bottom: 20px; }
        
        .alert { background: #d4edda; color: #155724; border: 1px solid #c3e6cb; text-align: center; padding: 15px; border-radius: 8px; margin: 20px 0; display: none; font-weight: bold; box-shadow: 0 5px 15px rgba(40,167,69,0.2); transition: opacity 0.5s ease; }
    </style>
</head>
<body>

    <div class="bg-image"></div>

    <nav class="navbar">
        <a href="UserDashboardServlet" class="logo">Clear<span>Vision</span></a>
        <ul class="nav-links">
            <li><a href="UserDashboardServlet" style="color: #007BFF;">Home</a></li>
            <li><a href="store.jsp">Shop Full Collection</a></li>
            <li><a href="cart.jsp">🛒 My Cart</a></li>
            <li><a href="LogoutServlet" class="btn-logout">Logout</a></li>
        </ul>
    </nav>

    <div class="container">
        
        <div class="corner-stats">
            <h3>Hi, <%= session.getAttribute("username") %></h3>
            <p>Total Visits: <strong><%= request.getAttribute("visitCount") != null ? request.getAttribute("visitCount") : "1" %></strong></p>
            <p class="time">Last Visit: <%= request.getAttribute("lastVisit") != null ? request.getAttribute("lastVisit") : "First Time" %></p>
        </div>

        <% if ("true".equals(request.getParameter("cartSuccess"))) { %>
            <div id="successAlert" class="alert" style="display:block;">🛒 Item successfully added to your cart!</div>
            <script>
                setTimeout(function() {
                    var alertBox = document.getElementById('successAlert');
                    if(alertBox) {
                        alertBox.style.opacity = '0';
                        setTimeout(function() { alertBox.style.display = 'none'; }, 500);
                        var cleanUrl = window.location.protocol + "//" + window.location.host + window.location.pathname;
                        window.history.replaceState({path: cleanUrl}, '', cleanUrl);
                    }
                }, 3000);
            </script>
        <% } %>

        <div class="hero">
            <h1>See the World Clearly.<br>Look Good Doing It.</h1>
            <p>Upgrade your vision with our premium collection of optical frames, polarized sunglasses, and advanced computer glasses. Precision lenses crafted for your exact prescription.</p>
            <a href="store.jsp" class="btn-hero">Shop the Collection</a>
        </div>

        <h2 class="section-title">Shop by <span>Category</span></h2>
        <div class="category-grid">
            <div class="category-card" onclick="window.location.href='store.jsp'">
                <h3>Men's Collection</h3>
                <p>Bold, durable, and lightweight frames designed for everyday wear.</p>
            </div>
            <div class="category-card" onclick="window.location.href='store.jsp'">
                <h3>Women's Collection</h3>
                <p>Elegant designs from classic cat-eyes to modern geometric shapes.</p>
            </div>
            <div class="category-card" onclick="window.location.href='store.jsp'">
                <h3>Computer Glasses</h3>
                <p>Advanced blue-light blocking technology to reduce digital eye strain.</p>
            </div>
        </div>

        <h2 class="section-title">Featured <span>Eyewear</span></h2>
        
        <div class="product-grid">
            <%
                try {
                    // Fetch up to 4 products from the database to display on the homepage
                    PreparedStatement psProducts = con.prepareStatement("SELECT * FROM products LIMIT 4");
                    ResultSet rsProducts = psProducts.executeQuery();
                    
                    while (rsProducts.next()) {
                        String productName = rsProducts.getString("product_name"); 
                        double price = rsProducts.getDouble("price");
                        
                        // NEW: Fetch the image from the database! (Change "image" to your actual column name if different)
                        String imageUrl = rsProducts.getString("image_url"); 
            %>
            <div class="product-card">
                <img src="<%= imageUrl %>" alt="<%= productName %>">
                
                <h3><%= productName %></h3>
                <div class="price">₹<%= String.format("%.2f", price) %></div>
                <form action="AddToCartServlet" method="POST" class="product-actions">
                    <input type="hidden" name="productName" value="<%= productName %>">
                    <input type="hidden" name="price" value="<%= price %>">
                    <input type="hidden" name="redirectPage" value="UserDashboardServlet">
                    
                    <a href="http://localhost/shop_checkout/checkout.php?product=<%= java.net.URLEncoder.encode(productName, "UTF-8") %>&price=<%= price %>&user=<%= session.getAttribute("username") %>" class="btn-buy">Buy Now</a>
                    <button type="submit" class="btn-cart">Add to Cart</button>
                </form>
            </div>
            <%
                    }
                    rsProducts.close();
                    psProducts.close();
                } catch (Exception e) {
                    out.println("<p style='color:red;'>Error loading products: " + e.getMessage() + "</p>");
                }
            %>
        </div>
        
        
            <style>
    /* Chatbot Button */
    #chat-btn {
        position: fixed; bottom: 30px; right: 30px;
        background: #007BFF; color: white; border: none;
        border-radius: 50%; width: 60px; height: 60px;
        font-size: 24px; cursor: pointer; box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        z-index: 1000; transition: 0.3s;
    }
    #chat-btn:hover { background: #0056b3; transform: scale(1.1); }

    /* Chatbot Window */
    #chat-window {
        position: fixed; bottom: 100px; right: 30px;
        width: 320px; height: 400px; background: white;
        border-radius: 12px; box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        display: none; flex-direction: column; overflow: hidden;
        z-index: 1000; border: 1px solid #ddd;
    }
    
    .chat-header {
        background: #007BFF; color: white; padding: 15px;
        font-weight: bold; display: flex; justify-content: space-between;
    }
    .chat-header span { cursor: pointer; font-size: 18px; }
    
    .chat-body {
        flex: 1; padding: 15px; overflow-y: auto;
        display: flex; flex-direction: column; gap: 10px; background: #f9f9f9;
    }
    
    .msg { padding: 10px 14px; border-radius: 18px; max-width: 80%; font-size: 14px; line-height: 1.4; }
    .msg-bot { background: #e9ecef; color: #333; align-self: flex-start; border-bottom-left-radius: 2px; }
    .msg-user { background: #007BFF; color: white; align-self: flex-end; border-bottom-right-radius: 2px; }

    .chat-footer {
        padding: 10px; border-top: 1px solid #ddd; display: flex; gap: 10px; background: white;
    }
    .chat-footer input {
        flex: 1; padding: 10px; border: 1px solid #ccc; border-radius: 20px; outline: none;
    }
    .chat-footer button {
        background: #007BFF; color: white; border: none; border-radius: 50%;
        width: 40px; height: 40px; cursor: pointer; font-weight: bold;
    }
</style>

<button id="chat-btn" onclick="toggleChat()">💬</button>

<div id="chat-window">
    <div class="chat-header">
        OpticalShop Assistant <span onclick="toggleChat()">✖</span>
    </div>
    <div class="chat-body" id="chat-box">
        <div class="msg msg-bot">Hi there! 👋 I'm the Opticalshop bot. How can I help you today?</div>
    </div>
    <div class="chat-footer">
        <input type="text" id="chat-input" placeholder="Type a message..." onkeypress="handleKeyPress(event)">
        <button onclick="sendMessage()">➤</button>
    </div>
</div>

<style>
    /* Chatbot Button (Unchanged) */
    #chat-btn {
        position: fixed; bottom: 30px; right: 30px;
        background: #007BFF; color: white; border: none;
        border-radius: 50%; width: 60px; height: 60px;
        font-size: 24px; cursor: pointer; box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        z-index: 1000; transition: 0.3s;
    }
    #chat-btn:hover { background: #0056b3; transform: scale(1.1); }

    /* Chatbot Window (Size Increased Here) */
    #chat-window {
        position: fixed; bottom: 100px; right: 30px;
        width: 380px;  /* Increased from 320px */
        height: 500px; /* Increased from 400px */
        background: white;
        border-radius: 12px; box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        display: none; flex-direction: column; overflow: hidden;
        z-index: 1000; border: 1px solid #ddd;
    }
    
    .chat-header {
        background: #007BFF; color: white; padding: 15px;
        font-weight: bold; display: flex; justify-content: space-between;
    }
    .chat-header span { cursor: pointer; font-size: 18px; }
    
    .chat-body {
        flex: 1; padding: 15px; overflow-y: auto;
        display: flex; flex-direction: column; gap: 10px; background: #f9f9f9;
    }
    
    .msg { padding: 10px 14px; border-radius: 18px; max-width: 80%; font-size: 14px; line-height: 1.4; }
    .msg-bot { background: #e9ecef; color: #333; align-self: flex-start; border-bottom-left-radius: 2px; }
    .msg-user { background: #007BFF; color: white; align-self: flex-end; border-bottom-right-radius: 2px; }

    .chat-footer {
        padding: 10px; border-top: 1px solid #ddd; display: flex; gap: 10px; background: white;
    }
    .chat-footer input {
        flex: 1; padding: 10px; border: 1px solid #ccc; border-radius: 20px; outline: none;
    }
    .chat-footer button {
        background: #007BFF; color: white; border: none; border-radius: 50%;
        width: 40px; height: 40px; cursor: pointer; font-weight: bold;
    }
</style>

<button id="chat-btn" onclick="toggleChat()">💬</button>

<div id="chat-window">
    <div class="chat-header">
        ClearVision Assistant <span onclick="toggleChat()">✖</span>
    </div>
    <div class="chat-body" id="chat-box">
        <div class="msg msg-bot">Hi there! 👋 I'm the ClearVision bot. How can I help you today?</div>
    </div>
    <div class="chat-footer">
        <input type="text" id="chat-input" placeholder="Type a message..." onkeypress="handleKeyPress(event)">
        <button onclick="sendMessage()">➤</button>
    </div>
</div>

<script>
    function toggleChat() {
        var chatWin = document.getElementById("chat-window");
        chatWin.style.display = (chatWin.style.display === "flex") ? "none" : "flex";
    }

    function handleKeyPress(e) {
        if (e.key === 'Enter') {
            sendMessage();
        }
    }

    function sendMessage() {
        var inputField = document.getElementById("chat-input");
        var message = inputField.value.trim();
        if (message === "") return;

        var chatBox = document.getElementById("chat-box");

        // 1. Append User Message to UI
        var userDiv = document.createElement("div");
        userDiv.className = "msg msg-user";
        userDiv.innerText = message;
        chatBox.appendChild(userDiv);
        
        // Scroll to bottom
        chatBox.scrollTop = chatBox.scrollHeight;
        
        // Clear input
        inputField.value = "";

        // 2. Send AJAX Request to Java Servlet
        fetch('ChatbotServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            // Encode the message to handle spaces and special characters safely
            body: 'message=' + encodeURIComponent(message)
        })
        .then(response => response.text()) // Get text response from Servlet
        .then(botText => {
            // 3. Append Bot Response to UI
            var botDiv = document.createElement("div");
            botDiv.className = "msg msg-bot";
            botDiv.innerText = botText;
            chatBox.appendChild(botDiv);
            
            // Scroll to bottom
            chatBox.scrollTop = chatBox.scrollHeight;
        })
        .catch(error => {
            console.error('Error:', error);
            var errDiv = document.createElement("div");
            errDiv.className = "msg msg-bot";
            errDiv.innerText = "Sorry, I am having trouble connecting to the server.";
            errDiv.style.color = "red";
            chatBox.appendChild(errDiv);
        });
    }
</script>

        <div class="features-banner">
            <div class="feature-item">
                <h4>🛡️ 1-Year Warranty</h4>
                <p>Full protection on all frames and lenses.</p>
            </div>
            <div class="feature-item">
                <h4>👓 Free Prescription Lenses</h4>
                <p>Standard single-vision lenses included.</p>
            </div>
            <div class="feature-item">
                <h4>🚚 Free Express Shipping</h4>
                <p>Fast delivery across India on orders over ₹2000.</p>
            </div>
        </div>

    </div>

    <footer>
        <h2>ClearVision Optics</h2>
        <p>Your vision, our priority. Crafting perfect eyewear since 2010.</p>
        <p>© 2026 ClearVision Optics. All Rights Reserved.</p>
    </footer>

</body>
</html>