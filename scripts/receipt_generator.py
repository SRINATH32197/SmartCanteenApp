import json
import os
import qrcode
from PIL import Image, ImageDraw, ImageFont
from datetime import datetime

def generate_receipt(bill_data, output_path):
    """
    Generates a thermal receipt image matching the reference design.
    bill_data: dict containing itemized bill details.
    output_path: path to save the generated image.
    """
    # Receipt dimensions (Thermal width approx 58mm -> ~400px at 200dpi)
    width = 450
    # Dynamic height based on items
    item_count = len(bill_data.get('items', []))
    height = 800 + (item_count * 60)
    
    # Colors and Fonts
    bg_color = (255, 255, 255)
    text_color = (40, 40, 40)
    line_color = (200, 200, 200)
    
    # Create Canvas
    img = Image.new('RGB', (width, height), bg_color)
    draw = ImageDraw.Draw(img)
    
    # Load fonts (fallback to default if specific not available)
    try:
        font_main = ImageFont.truetype("arial.ttf", 22)
        font_header = ImageFont.truetype("arial.ttf", 32)
        font_sub = ImageFont.truetype("arial.ttf", 18)
        font_bold = ImageFont.truetype("arialbd.ttf", 22)
    except:
        font_main = ImageFont.load_default()
        font_header = ImageFont.load_default()
        font_sub = ImageFont.load_default()
        font_bold = ImageFont.load_default()

    y = 40
    
    # Header
    draw.text((width//2, y), "DR. NGP COLLEGE", fill=text_color, font=font_sub, anchor="mm")
    y += 40
    draw.text((width//2, y), "SMART CANTEEN", fill=text_color, font=font_header, anchor="mm")
    y += 60
    
    # Transaction Info
    draw.text((20, y), f"CASHIER #3", fill=text_color, font=font_sub)
    date_str = datetime.now().strftime("%d/%m/%Y - %I:%M %p")
    draw.text((width-240, y), date_str, fill=text_color, font=font_sub)
    y += 30
    draw.line([(20, y), (width-20, y)], fill=line_color, width=2)
    y += 40

    # Items
    for item in bill_data.get('items', []):
        draw.text((20, y), item['name'].upper(), fill=text_color, font=font_bold)
        draw.text((width-80, y), f"₹{item['price']:.2f}", fill=text_color, font=font_main, anchor="ra")
        y += 30
        draw.text((40, y), f"x{item['quantity']} @ ₹{item['price']:.2f}", fill=text_color, font=font_sub)
        y += 40

    draw.line([(20, y), (width-20, y)], fill=line_color, width=1)
    y += 30

    # Totals
    subtotal = bill_data.get('subtotal', 0)
    tax = bill_data.get('tax', 0)
    total = bill_data.get('total', 0)

    draw.text((20, y), "SUBTOTAL", fill=text_color, font=font_main)
    draw.text((width-20, y), f"₹{subtotal:.2f}", fill=text_color, font=font_main, anchor="ra")
    y += 40
    draw.text((20, y), "TAX", fill=text_color, font=font_main)
    draw.text((width-20, y), f"₹{tax:.2f}", fill=text_color, font=font_main, anchor="ra")
    y += 20
    draw.line([(20, y), (width-20, y)], fill=line_color, width=2)
    y += 30
    
    draw.text((20, y), "TOTAL AMOUNT", fill=text_color, font=font_bold)
    draw.text((width-20, y), f"₹{total:.2f}", fill=text_color, font=font_bold, anchor="ra")
    y += 60

    draw.text((width//2, y), "THANK YOU FOR YOUR ORDER!", fill=text_color, font=font_sub, anchor="mm")
    y += 40
    draw.line([(20, y), (width-20, y)], fill=line_color, width=1)
    y += 40

    # QR Code Implementation
    qr_payload = {
        "billId": bill_data.get('billId'),
        "items": bill_data.get('items'),
        "total": total,
        "signature": bill_data.get('signature')
    }
    
    qr = qrcode.QRCode(version=1, box_size=5, border=2)
    qr.add_data(json.dumps(qr_payload))
    qr.make(fit=True)
    qr_img = qr.make_image(fill_color="black", back_color="white")
    
    # Paste QR at the bottom
    qr_img = qr_img.resize((150, 150))
    img.paste(qr_img, (width//2 - 75, y))
    
    # Final Crop/Resize if needed
    final_height = y + 180
    img = img.crop((0, 0, width, final_height))
    
    # Save Image
    img.save(output_path)
    print(f"Receipt generated at: {output_path}")

if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--data", help="JSON string of bill data")
    parser.add_argument("--output", help="Output path for the receipt image")
    args = parser.parse_args()

    if args.data and args.output:
        try:
            bill_data = json.loads(args.data)
            generate_receipt(bill_data, args.output)
        except Exception as e:
            print(f"Error: {e}")
    else:
        # Default test data
        sample_bill = {
            "billId": "BILL_TEST",
            "items": [
                {"name": "Masala Dosa", "price": 80.0, "quantity": 1},
                {"name": "Coffee", "price": 25.0, "quantity": 2}
            ],
            "subtotal": 130.0,
            "tax": 6.5,
            "total": 136.5,
            "signature": "TEST_SIG"
        }
        generate_receipt(sample_bill, "receipt_test.png")
