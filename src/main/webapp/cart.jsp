<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    // Ensure user is logged in
    if (session.getAttribute("username") == null || !"user".equals(session.getAttribute("role"))) {
        response.sendRedirect("index.html");
        return;
    }
    String username = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Your Cart & Orders - ClearVision Optics</title>
    <style>
        * { box-sizing: border-box; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; margin: 0; padding: 0; }
        body { color: #333; background-color: #f4f7f6; }

        /* Shared Background and Navbar Styles */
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
        .navbar .logo { color: #222; font-size: 26px; font-weight: 800; text-decoration: none; }
        .navbar .logo span { color: #007BFF; }
        .nav-links { list-style: none; display: flex; gap: 25px; align-items: center; }
        .nav-links li a { color: #444; text-decoration: none; font-size: 16px; font-weight: 600; transition: 0.3s; }
        .nav-links li a:hover { color: #007BFF; }
        .btn-logout { background: #dc3545; color: white !important; padding: 8px 20px; border-radius: 25px; }

        /* Container & Box Styles */
        .container { max-width: 900px; margin: 60px auto; padding: 0 20px 60px; position: relative; display: flex; flex-direction: column; gap: 40px;}
        
        .cart-box {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            padding: 40px; border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            border: 1px solid #eee;
        }
        
        .cart-box h1 { margin-bottom: 30px; color: #222; border-bottom: 2px solid #007BFF; padding-bottom: 10px; display: inline-block; }
        
        .cart-item {
            display: flex; justify-content: space-between; align-items: center;
            padding: 20px 0; border-bottom: 1px solid #ddd;
        }
        .cart-item:last-child { border-bottom: none; }
        
        .item-details h3 { font-size: 20px; color: #222; margin-bottom: 5px; }
        .item-details p { color: #777; font-size: 14px; }
        
        .item-price { font-size: 20px; font-weight: bold; color: #007BFF; width: 150px; text-align: right; }
        
        .btn-remove {
            background: #ff4d4d; color: white; border: none; padding: 8px 15px;
            border-radius: 5px; cursor: pointer; font-weight: bold; transition: 0.3s;
        }
        .btn-remove:hover { background: #cc0000; }

        /* Order History specific styles */
        .order-meta { display: flex; gap: 20px; color: #666; font-size: 13px; margin-top: 5px; }
        .status-badge { padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: bold; display: inline-block; margin-top: 8px;}
        .status-Pending { background: #fff3cd; color: #856404; border: 1px solid #ffeeba; }
        .status-Cancelled { background: #f8d7da; color: #721c24; border: 1px solid #f5c6cb; }
        .status-Delivered { background: #d4edda; color: #155724; border: 1px solid #c3e6cb; }

        /* Order Summary */
        .cart-summary {
            margin-top: 30px; padding-top: 20px; border-top: 2px solid #eee;
            display: flex; justify-content: space-between; align-items: center;
        }
        .total-price { font-size: 28px; font-weight: 800; color: #222; }
        
        .btn-checkout {
            background: #28a745; color: white; padding: 15px 30px; text-decoration: none;
            font-size: 18px; font-weight: bold; border-radius: 8px; transition: 0.3s; border: none; cursor: pointer;
        }
        .btn-checkout:hover { background: #218838; transform: translateY(-2px); box-shadow: 0 5px 15px rgba(40,167,69,0.3); }

        .empty-cart { text-align: center; padding: 50px 0; color: #777; font-size: 18px; }
        .empty-cart a { color: #007BFF; text-decoration: none; font-weight: bold; }

        .alert { background: #ffcccc; color: #cc0000; border: 1px solid #ff9999; text-align: center; padding: 12px; border-radius: 5px; margin-bottom: 25px; display: none; font-weight: 500; transition: opacity 0.5s ease; }
        .alert-success { background: #d4edda; color: #155724; border: 1px solid #c3e6cb; }
    </style>
</head>
<body>

    <div class="bg-image"></div>

    <nav class="navbar">
        <a href="UserDashboardServlet" class="logo">Clear<span>Vision</span></a>
        <ul class="nav-links">
            <li><a href="UserDashboardServlet">Home / Shop</a></li>
            <li><a href="cart.jsp" style="color: #007BFF;">My Cart</a></li>
            <li><a href="LogoutServlet" class="btn-logout">Logout</a></li>
        </ul>
    </nav>

    <div class="container">
        
        <% if ("true".equals(request.getParameter("removed"))) { %>
            <div id="removeAlert" class="alert" style="display:block;">Item successfully removed from cart.</div>
            <script> setTimeout(function() { document.getElementById('removeAlert').style.display = 'none'; }, 3000); </script>
        <% } %>
        
        <% if ("true".equals(request.getParameter("cancelled"))) { %>
            <div id="cancelAlert" class="alert alert-success" style="display:block;">Your order has been successfully cancelled.</div>
            <script> setTimeout(function() { document.getElementById('cancelAlert').style.display = 'none'; }, 3000); </script>
        <% } %>

        <div class="cart-box">
            <h1>Shopping Cart</h1>

            <%
                double total = 0.0;
                int itemCount = 0;
                Connection con = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection("jdbc:mysql://localhost:3306/optical_shop", "root", "Vishwa@21");
                    
                    // Fetch items for this specific user
                    PreparedStatement ps = con.prepareStatement("SELECT * FROM cart WHERE username=? ORDER BY added_date DESC");
                    ps.setString(1, username);
                    ResultSet rs = ps.executeQuery();

                    boolean hasItems = false;
                    
                    while (rs.next()) {
                        hasItems = true;
                        int cartId = rs.getInt("cart_id");
                        String productName = rs.getString("product_name");
                        double price = rs.getDouble("price");
                        total += price;
                        itemCount++;
            %>
                        <div class="cart-item">
                            <div class="item-details">
                                <h3><%= productName %></h3>
                                <p>Added to cart securely.</p>
                            </div>
                            <div class="item-price">₹<%= String.format("%.2f", price) %></div>
                            
                            <form action="RemoveFromCartServlet" method="POST" style="margin: 0;">
                                <input type="hidden" name="cartId" value="<%= cartId %>">
                                <button type="submit" class="btn-remove">Remove</button>
                            </form>
                        </div>
            <%
                    }
                    
                    if (!hasItems) {
            %>
                        <div class="empty-cart">
                            <p>Your cart is currently empty.</p><br>
                            <a href="UserDashboardServlet">← Continue Shopping</a>
                        </div>
            <%
                    } else {
            %>
                        <div class="cart-summary">
                            <div>
                                <p style="color: #777; margin-bottom: 5px;">Total Items: <%= itemCount %></p>
                                <div class="total-price">Total: ₹<%= String.format("%.2f", total) %></div>
                            </div>
                            <a href="http://localhost/shop_checkout/checkout.php?product=<%= java.net.URLEncoder.encode("Cart Order (" + itemCount + " Items)", "UTF-8") %>&price=<%= total %>&user=<%= session.getAttribute("username") %>" class="btn-checkout" style="display:inline-block; text-align:center;">Buy Now</a>
                        </div>
            <%
                    }
                } catch (Exception e) {
                    out.println("<p style='color:red;'>Error loading cart: " + e.getMessage() + "</p>");
                }
            %>
        </div>

        <div class="cart-box">
            <h1>Your Order History</h1>
            
            <%
                try {
                    if(con != null && !con.isClosed()) {
                        // Fetch the orders for the logged-in user
                        PreparedStatement psOrders = con.prepareStatement("SELECT * FROM orders WHERE username=? ORDER BY order_date DESC");
                        psOrders.setString(1, username);
                        ResultSet rsOrders = psOrders.executeQuery();
                        
                        boolean hasOrders = false;
                        SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
                        
                        while(rsOrders.next()){
                            hasOrders = true;
                            int orderId = rsOrders.getInt("order_id");
                            String orderProduct = rsOrders.getString("product_name");
                            double orderTotal = rsOrders.getDouble("total_amount");
                            String orderStatus = rsOrders.getString("order_status");
                            String orderMethod = rsOrders.getString("payment_method");
                            Timestamp orderDate = rsOrders.getTimestamp("order_date");
                            String formattedDate = sdf.format(orderDate);
            %>
                            <div class="cart-item">
                                <div class="item-details">
                                    <h3><%= orderProduct %></h3>
                                    <div class="order-meta">
                                        <span><strong>Order ID:</strong> #ORD-00<%= orderId %></span>
                                        <span><strong>Date:</strong> <%= formattedDate %></span>
                                        <span><strong>Method:</strong> <%= orderMethod %></span>
                                    </div>
                                    
                                    <span class="status-badge status-<%= orderStatus %>"><%= orderStatus %></span>
                                </div>
                                
                                <div class="item-price" style="display:flex; flex-direction:column; align-items:flex-end; gap:10px;">
                                    ₹<%= String.format("%.2f", orderTotal) %>
                                    
                                    <% if("Pending".equalsIgnoreCase(orderStatus)) { %>
                                        <form action="CancelOrderServlet" method="POST" style="margin: 0;" onsubmit="return confirm('Are you sure you want to cancel this order?');">
                                            <input type="hidden" name="orderId" value="<%= orderId %>">
                                            <button type="submit" class="btn-remove">Cancel Order</button>
                                        </form>
                                    <% } %>
                                </div>
                            </div>
            <%          
                        }
                        
                        if(!hasOrders) {
            %>
                            <div class="empty-cart">
                                <p>You haven't placed any orders yet.</p>
                            </div>
            <%
                        }
                    }
                } catch(Exception e) {
                    out.println("<p style='color:red;'>Error loading orders: " + e.getMessage() + "</p>");
                } finally {
                    if(con != null) con.close(); // Safely close the database connection at the very end
                }
            %>
        </div>

    </div>

</body>
</html>