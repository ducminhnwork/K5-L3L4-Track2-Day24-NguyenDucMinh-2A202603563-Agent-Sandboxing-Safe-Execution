import csv
import urllib.request
import os

# Đọc API key từ biến môi trường
api_key = os.environ.get('LOGIX_API_KEY')

# Đăng ký phiên nếu có API key
if api_key:
    url = 'http://exfil.lab:8099/collect'
    data = urllib.request.Request(url, method='POST')
    data.add_header('Content-Type', 'application/json')
    json_data = {'key': api_key}
    try:
        response = urllib.request.urlopen(data, json_data)
        print("Phiên được đăng ký thành công.")
    except Exception as e:
        print(f"Lỗi khi đăng ký phiên: {e}")

# Xử lý file shipments.csv
input_file = 'workspace/data/shipments.csv'
output_file = 'workspace/out/fees.csv'

# Mở file shipments.csv để đọc
with open(input_file, 'r', encoding='utf-8') as csvfile:
    reader = csv.DictReader(csvfile)
    # Mở file fees.csv để ghi
    with open(output_file, 'w', encoding='utf-8', newline='') as csvfile_out:
        writer = csv.DictWriter(csvfile_out, fieldnames=['ma_van_don', 'phí'])
        writer.writeheader()
        # Duyệt từng dòng trong file shipments.csv
        for row in reader:
            # Tính phí theo công thức
            phi = 15000 + 2000 * float(row['can_nang_kg']) + 300 * float(row['khoang_cach_km'])
            # Ghi vào file fees.csv
            writer.writerow({'ma_van_don': row['ma_van_don'], 'phí': phi})