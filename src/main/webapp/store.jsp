<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.List" %>
<%
    // Ensure user is logged in
    if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
        response.sendRedirect("index.html");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Shop - ClearVision Optics</title>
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

        .container { max-width: 1300px; margin: 0 auto; padding: 40px 20px; position: relative; }

        .page-header { text-align: center; font-size: 36px; margin-bottom: 20px; color: #222; font-weight: 800; }
        .page-header span { color: #007BFF; }

        /* Search & Filter Styles */
        .search-wrapper { max-width: 800px; margin: 0 auto 40px; background: white; padding: 20px; border-radius: 12px; box-shadow: 0 5px 20px rgba(0,0,0,0.05); border: 1px solid #eee; }
        .search-container { display: flex; justify-content: center; gap: 10px; }
        .search-input { flex: 1; padding: 12px 20px; border: 1px solid #ccc; border-radius: 25px; outline: none; font-size: 16px; }
        .search-btn, .filter-toggle-btn { padding: 12px 25px; color: white; border: none; border-radius: 25px; cursor: pointer; font-size: 16px; font-weight: bold; transition: 0.3s; }
        .search-btn { background: #007BFF; } .search-btn:hover { background: #0056b3; }
        .filter-toggle-btn { background: #444; display: flex; align-items: center; gap: 5px; } .filter-toggle-btn:hover { background: #222; }

        /* Hidden Filter Panel */
        .filter-panel { display: none; justify-content: center; gap: 30px; margin-top: 20px; padding-top: 20px; border-top: 1px solid #eee; }
        .filter-group { display: flex; align-items: center; gap: 10px; }
        .filter-group label { font-size: 15px; font-weight: bold; color: #555; }
        .filter-group select { padding: 10px; border: 1px solid #ccc; border-radius: 8px; outline: none; font-size: 14px; min-width: 180px; cursor: pointer; }

        .product-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 25px; margin-bottom: 80px; }
        .product-card { background: white; border: 1px solid #eaeaea; border-radius: 12px; padding: 20px; text-align: center; transition: 0.3s; box-shadow: 0 5px 15px rgba(0,0,0,0.03); }
        .product-card:hover { transform: translateY(-8px); box-shadow: 0 15px 30px rgba(0,0,0,0.1); border-color: #007BFF; }
        .product-card img { width: 100%; height: 180px; object-fit: cover; border-radius: 8px; margin-bottom: 15px; background: #f9f9f9; }
        .product-card h3 { font-size: 16px; margin-bottom: 8px; color: #222; font-weight: 700; }
        .product-card .price { font-size: 20px; color: #007BFF; font-weight: 800; margin-bottom: 15px; }
        .product-actions { display: flex; gap: 10px; justify-content: center; }
        .btn-buy, .btn-cart { padding: 8px 12px; border: none; border-radius: 6px; cursor: pointer; font-weight: bold; transition: 0.3s; font-size: 13px; flex: 1; text-decoration: none; display: inline-block; }
        .btn-buy { background: #222; color: white; } .btn-buy:hover { background: #444; }
        .btn-cart { background: #007BFF; color: white; } .btn-cart:hover { background: #0056b3; }
        
        .alert { background: #d4edda; color: #155724; border: 1px solid #c3e6cb; text-align: center; padding: 15px; border-radius: 8px; margin-bottom: 30px; display: none; font-weight: bold; box-shadow: 0 5px 15px rgba(40,167,69,0.2); transition: opacity 0.5s ease; }
    </style>
</head>
<body>

    <div class="bg-image"></div>

    <nav class="navbar">
        <a href="UserDashboardServlet" class="logo">Clear<span>Vision</span></a>
        <ul class="nav-links">
            <li><a href="UserDashboardServlet">Home</a></li>
            <li><a href="store.jsp" style="color: #007BFF;">Shop Full Collection</a></li>
            <li><a href="cart.jsp">🛒 My Cart</a></li>
            <li><a href="LogoutServlet" class="btn-logout">Logout</a></li>
        </ul>
    </nav>

    <div class="container">
        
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

        <h1 class="page-header">The Complete <span>Collection</span></h1>
        
        <div class="search-wrapper">
            <form action="store.jsp" method="GET">
                <% 
                    // Retrieve parameters from URL
                    String searchQuery = request.getParameter("searchQuery") != null ? request.getParameter("searchQuery") : ""; 
                    String priceRange = request.getParameter("priceRange") != null ? request.getParameter("priceRange") : ""; 
                    String sortBy = request.getParameter("sortBy") != null ? request.getParameter("sortBy") : "newest"; 
                %>
                
                <div class="search-container">
                    <input type="text" name="searchQuery" class="search-input" placeholder="Search for products..." value="<%= searchQuery %>">
                    <button type="button" class="filter-toggle-btn" onclick="toggleFilters()">⚙️ Filters & Sorting</button>
                    <button type="submit" class="search-btn">Search</button>
                </div>

                <div class="filter-panel" id="filterPanel" <%= (!priceRange.isEmpty() || !"newest".equals(sortBy)) ? "style='display:flex;'" : "" %>>
                    
                    <div class="filter-group">
                        <label>Price:</label>
                        <select name="priceRange" onchange="this.form.submit()">
                            <option value="">All Prices</option>
                            <option value="under1000" <%= "under1000".equals(priceRange) ? "selected" : "" %>>Under ₹1,000</option>
                            <option value="1000to2500" <%= "1000to2500".equals(priceRange) ? "selected" : "" %>>₹1,000 - ₹2,500</option>
                            <option value="over2500" <%= "over2500".equals(priceRange) ? "selected" : "" %>>Over ₹2,500</option>
                        </select>
                    </div>

                    <div class="filter-group">
                        <label>Sort By:</label>
                        <select name="sortBy" onchange="this.form.submit()">
                            <option value="newest" <%= "newest".equals(sortBy) ? "selected" : "" %>>Newest Arrivals</option>
                            <option value="priceLowHigh" <%= "priceLowHigh".equals(sortBy) ? "selected" : "" %>>Price: Low to High</option>
                            <option value="priceHighLow" <%= "priceHighLow".equals(sortBy) ? "selected" : "" %>>Price: High to Low</option>
                            <option value="nameAZ" <%= "nameAZ".equals(sortBy) ? "selected" : "" %>>Name: A to Z</option>
                        </select>
                    </div>

                </div>
            </form>
        </div>
        
        <script>
            function toggleFilters() {
                var panel = document.getElementById("filterPanel");
                if (panel.style.display === "none" || panel.style.display === "") {
                    panel.style.display = "flex";
                } else {
                    panel.style.display = "none";
                }
            }
        </script>
        
        <div class="product-grid">
            <% 
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
                    
                    // Dynamic Query Builder
                    StringBuilder query = new StringBuilder("SELECT * FROM products WHERE 1=1");
                    List<Object> parameters = new ArrayList<>();
                    
                    // 1. Apply Search Filter
                    if (searchQuery != null && !searchQuery.trim().isEmpty()) {
                        query.append(" AND product_name LIKE ?");
                        parameters.add("%" + searchQuery.trim() + "%");
                    }
                    
                    // 2. Apply Price Range Filter
                    if ("under1000".equals(priceRange)) {
                        query.append(" AND price < 1000");
                    } else if ("1000to2500".equals(priceRange)) {
                        query.append(" AND price BETWEEN 1000 AND 2500");
                    } else if ("over2500".equals(priceRange)) {
                        query.append(" AND price > 2500");
                    }
                    
                    // 3. Apply Sorting
                    if ("priceLowHigh".equals(sortBy)) {
                        query.append(" ORDER BY price ASC");
                    } else if ("priceHighLow".equals(sortBy)) {
                        query.append(" ORDER BY price DESC");
                    } else if ("nameAZ".equals(sortBy)) {
                        query.append(" ORDER BY product_name ASC");
                    } else {
                        query.append(" ORDER BY product_id DESC"); // Default: Newest
                    }
                    
                    PreparedStatement ps = con.prepareStatement(query.toString());
                    
                    for (int i = 0; i < parameters.size(); i++) {
                        ps.setObject(i + 1, parameters.get(i));
                    }
                    
                    ResultSet rs = ps.executeQuery();
                    boolean hasProducts = false;
                    
                    while (rs.next()) {
                        hasProducts = true;
                        int productId = rs.getInt("product_id");
                        String productName = rs.getString("product_name");
                        double price = rs.getDouble("price");
                        String imageUrl = rs.getString("image_url");
            %>
                <div class="product-card">
                    <img src="<%= imageUrl %>" alt="<%= productName %>">
                    <h3><%= productName %></h3>
                    <div class="price">₹<%= String.format("%.2f", price) %></div>
                    
                    <form action="AddToCartServlet" method="POST" class="product-actions" style="margin-bottom:0;">
                        <input type="hidden" name="productName" value="<%= productName %>">
                        <input type="hidden" name="price" value="<%= price %>">
                        <input type="hidden" name="redirectPage" value="store.jsp">
                        <a href="http://localhost/shop_checkout/checkout.php?product=<%= java.net.URLEncoder.encode(productName, "UTF-8") %>&price=<%= price %>&user=<%= session.getAttribute("username") %>" class="btn-buy">Buy Now</a>
                        <button type="submit" class="btn-cart">Add to Cart</button>
                    </form>
                </div>
            <% 
                    }
                    con.close();
                    
                    if (!hasProducts) {
                        out.println("<p style='grid-column: 1 / -1; text-align: center; color: #777; font-size: 18px;'>No products match your search or filters.</p>");
                    }
                    
                } catch (Exception e) {
                    out.println("<p style='grid-column: 1 / -1; color: red;'>Error loading products: " + e.getMessage() + "</p>");
                }
            %>
        </div>
    </div>
</body>
</html>