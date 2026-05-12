<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">
    <xsl:template match="/">
        <html>
        <head>
            <title>ClearVision Invoice</title>
            <style>
                body { font-family: 'Segoe UI', Tahoma, sans-serif; background-color: #f4f7f6; padding: 40px; display: flex; justify-content: center;}
                .invoice-box { background: white; padding: 40px; border-radius: 10px; box-shadow: 0 10px 30px rgba(0,0,0,0.1); width: 100%; max-width: 600px; }
                .header { text-align: center; border-bottom: 2px solid #007BFF; padding-bottom: 20px; margin-bottom: 20px; }
                .header h1 { color: #007BFF; margin: 0; font-size: 28px; }
                .header p { color: #777; margin-top: 5px; }
                .details { margin-bottom: 30px; line-height: 1.8; color: #444; }
                .details strong { color: #222; }
                table { width: 100%; border-collapse: collapse; margin-bottom: 20px; }
                th, td { padding: 12px; text-align: left; border-bottom: 1px solid #ddd; }
                th { background-color: #f8f9fa; color: #333; }
                
                .total-row { font-size: 20px; font-weight: bold; text-align: right; margin-top: 20px; padding-top: 20px; border-top: 2px dashed #ccc;}
                .paid { color: #28a745; } /* Green for paid */
                .due { color: #dc3545; }  /* Red for Cash on Delivery */
                
                .print-btn { display: block; width: 100%; padding: 15px; background: #222; color: white; text-align: center; text-decoration: none; font-weight: bold; border-radius: 5px; margin-top: 30px; cursor: pointer; border: none;}
                .print-btn:hover { background: #444; }
                @media print { .print-btn { display: none; } body { background: white; padding: 0; } .invoice-box { box-shadow: none; max-width: 100%; } }
            </style>
        </head>
        <body>
            <div class="invoice-box">
                <div class="header">
                    <h1>ClearVision Optics</h1>
                    <p>Official Order Invoice</p>
                </div>
                
                <div class="details">
                    <p><strong>Order ID:</strong> #ORD-00<xsl:value-of select="invoice/orderId"/></p>
                    <p><strong>Customer Name:</strong> <xsl:value-of select="invoice/customerName"/></p>
                    <p><strong>Delivery Address:</strong> <xsl:value-of select="invoice/location"/></p>
                    <p><strong>Payment Method:</strong> 
                        <xsl:choose>
                            <xsl:when test="invoice/paymentMethod = 'COD'">Cash on Delivery</xsl:when>
                            <xsl:otherwise><xsl:value-of select="invoice/paymentMethod"/></xsl:otherwise>
                        </xsl:choose>
                    </p>
                    <p><strong>Order Date:</strong> <xsl:value-of select="invoice/orderDate"/></p>
                </div>

                <table>
                    <tr>
                        <th>Item Description</th>
                        <th>Amount</th>
                    </tr>
                    <tr>
                        <td><xsl:value-of select="invoice/productName"/></td>
                        <td>₹<xsl:value-of select="invoice/totalAmount"/></td>
                    </tr>
                </table>

                <xsl:choose>
                    <xsl:when test="invoice/paymentMethod = 'COD'">
                        <div class="total-row due">
                            Amount Due on Delivery: ₹<xsl:value-of select="invoice/totalAmount"/>
                        </div>
                    </xsl:when>
                    <xsl:otherwise>
                        <div class="total-row paid">
                            Total Paid: ₹<xsl:value-of select="invoice/totalAmount"/>
                        </div>
                    </xsl:otherwise>
                </xsl:choose>

                <button class="print-btn" onclick="window.print()">🖨️ Print / Save as PDF</button>
            </div>
        </body>
        </html>
    </xsl:template>
</xsl:stylesheet>