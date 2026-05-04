-- Phần 1: Tạo CSDL và các bảng
create database KhaoSat_003;
use KhaoSat_003;

create table FuelTypes (
	fuel_type_id varchar(5) primary key,
    fuel_name varchar(100) not null,
    supplier varchar(100) not null,
    current_stock decimal(10, 2) not null,
    price_per_liter decimal(10, 2) not null,
    status varchar(20) not null check (status in ('Available', 'Out of stock', 'Maintenance'))
);

create table Pumps (
	 pump_id varchar(5) primary key,
     pump_location varchar(100) not null,
     fuel_type_id varchar(5) not null,
     foreign key (fuel_type_id) references FuelTypes (fuel_type_id),
     last_maintenance date,
     pump_type varchar(50) not null check (pump_type in ('Digital', 'Analog', 'High-Speed'))
);

create table Transactions (
	transaction_id int primary key auto_increment,
    pump_id varchar(5) not null,
    foreign key (pump_id) references Pumps (pump_id),
    customer_name varchar(100),
    transaction_date datetime not null,
    liters_sold decimal(10, 2) not null,
    total_amount decimal(12, 2)
);

create table Staff (
	staff_id varchar(5) primary key,
    full_name varchar(100) not null,
    shift_type varchar(50) not null check (shift_type in ('Morning', 'Afternoon', 'Night')),
    phone varchar(15) not null,
    base_salary decimal(10, 2) not null
);

-- Thêm ràng buộc cho cột price_per_liter: giá phải lớn hơn 0.
alter table FuelTypes
modify price_per_liter decimal(10, 2) not null check (price_per_liter > 0),

-- Thiết lập giá trị mặc định cho cột status là 'Available'.
modify status varchar(20) not null check (status in ('Available', 'Out of stock', 'Maintenance')) default 'Available';

-- Thêm cột rating (INT) vào bảng Staff để đánh giá chất lượng phục vụ (từ 1 đến 5).
alter table Staff
add rating int check (rating between 1 and 5);

-- PHẦN 2: Chèn dữ liệu và Thao tác
insert FuelTypes values
('F01', 'Xăng A95', 'Petrolimex', 5000.00, 24000.00, 'Available'),
('F02', 'Xăng E5', 'PV Oil', 3000.00, 22500.00, 'Available'),
('F03', 'Dầu Diesel', 'Petrolimex', 2000.00, 21000.00, 'Available'),
('F04', 'Xăng A97', 'SGS', 500.00, 28000.00, 'Out of stock'),
('F05', 'Dầu Hỏa', 'PV Oil', 1000.00, 19000.00, 'Maintenance');

insert Pumps  values
('P01', 'Khu A1', 'F01', '2025-01-10', 'Digital'),
('P02', 'Khu A2', 'F02', '2025-01-12', 'Digital'),
('P03', 'Khu B1', 'F03', '2025-02-15', 'High-Speed'),
('P04', 'Khu B2', 'F01', '2025-03-01', 'Analog'),
('P05', 'Khu C1', 'F02', '2025-03-10', 'Digital');

insert Transactions (pump_id, customer_name, transaction_date, liters_sold, total_amount) values
('P01', 'Nguyễn Văn An', '2025-11-10 08:30:00', 10.50, 252000.00),
('P03', 'Trần Thị Bình', '2025-11-12 14:00:00', 50.00, 1050000.00),
('P05', 'Lê Minh Tâm', '2025-11-15 19:30:00', 5.00, 112500.00),
('P01', 'Nguyễn Thu Hà', '2025-12-01 07:45:00', 20.00, 480000.00),
('P02', 'Phạm Bảo Nam', '2025-12-05 10:20:00', 15.00, 337500.00),
('P03', 'Nguyễn Văn An', '2025-12-10 16:15:00', 40.00, 840000.00);

insert Staff (staff_id, full_name, shift_type, phone, base_salary) values
('S01', 'Nguyễn Hùng Dũng', 'Morning', '0912345678', 8000000.00),
('S02', 'Trần Hoài Nam', 'Afternoon', '0987654321', 8500000.00),
('S03', 'Lê Thu Thủy', 'Night', '0978123456', 9500000.00),
('S04', 'Phạm Minh Tú', 'Morning', '0909876543', 8000000.00),
('S05', 'Hoàng Bảo Long', 'Afternoon', '0911222333', 8500000.00);

-- Cập nhật shift_type của nhân viên 'S02' thành 'Night'.
update Staff
set shift_type = 'Night'
where staff_id = 'S02';

-- Giảm giá mỗi lít (price_per_liter) đi 2% cho tất cả các loại nhiên liệu của nhà cung cấp 'Petrolimex'.
set sql_safe_updates = 0;
update FuelTypes
set price_per_liter = price_per_liter * 0.98
where supplier = 'Petrolimex';

-- Xóa các giao dịch (Transactions) có số lít bán (liters_sold) nhỏ hơn 10 lít.
delete from Transactions
where liters_sold < 10;

-- Cập nhật status của các loại nhiên liệu có tồn kho (current_stock) dưới 1000 lít thành 'Out of stock'.
update FuelTypes
set status = 'Out of stock'
where current_stock < 1000;

-- Cập nhật customer_name thành 'Khách vãng lai' cho tất cả giao dịch trong tháng 11/2025 mà tên khách hàng đang để trống (NULL). 
update Transactions
set customer_name = 'Khách vãng lai'
where customer_name is null and transaction_date like '2025-11%';
set sql_safe_updates = 1;

-- PHẦN 3: Truy vấn dữ liệu
-- Cơ bản
-- Liệt kê các loại nhiên liệu có giá từ 20,000 đến 25,000 VNĐ.
select fuel_type_id, fuel_name, supplier, current_stock, price_per_liter, status
from FuelTypes
where price_per_liter between 20000 and 25000;

-- Lấy full_name, phone của nhân viên có họ 'Nguyễn'.
select full_name, phone
from Staff
where full_name like 'Nguyễn%';

-- Hiển thị fuel_name, supplier, sắp xếp theo current_stock giảm dần.
select fuel_name, supplier
from FuelTypes
order by current_stock desc;

-- Lấy ra 3 nhân viên có mức lương cao nhất.
select staff_id, full_name, shift_type, phone, base_salary, rating
from Staff
order by base_salary desc
limit 3;

-- Hiển thị danh sách giao dịch bán hàng diễn ra trong tháng 11/2025.
select transaction_id, pump_id, customer_name, transaction_date, liters_sold, total_amount
from Transactions
where transaction_date like '2025-11%';

-- Tìm loại nhiên liệu có tên bắt đầu bằng 'Xăng' hoặc kết thúc bằng 'Diesel'.
select fuel_type_id, fuel_name, supplier, current_stock, price_per_liter, status
from FuelTypes
where fuel_name like 'Xăng%' or fuel_name like '%Diesel';

-- Lấy thông tin giao dịch có số lít bán nằm trong khoảng từ 15 đến 45 lít.
select transaction_id, pump_id, customer_name, transaction_date, liters_sold, total_amount
from Transactions
where liters_sold between 15 and 45;

-- Sắp xếp danh sách nhân viên theo tên (A-Z).
select staff_id, full_name, shift_type, phone, base_salary, rating
from Staff
order by full_name asc;

-- Nâng cao
-- Hiển thị transaction_id, customer_name, fuel_name, total_amount của các giao dịch sử dụng trụ bơm loại 'Digital'.
select t.transaction_id, t.customer_name, f.fuel_name, t.total_amount
from Transactions t
inner join Pumps p on p.pump_id = t.pump_id
inner join FuelTypes f on f.fuel_type_id = p.fuel_type_id
where p.pump_type = 'Digital';

-- Thống kê mỗi nhà cung cấp (supplier) có bao nhiêu loại nhiên liệu.
select supplier, count(fuel_type_id)
from FuelTypes
group by supplier;

-- Liệt kê trụ bơm (pump_id) và tổng lượng xăng/dầu đã bán tại trụ đó (hiển thị cả trụ chưa bán được lần nào).
select p.pump_id, sum(t.liters_sold)
from Transactions t
right join Pumps p on p.pump_id = t.pump_id
group by p.pump_id;

-- Tìm các loại nhiên liệu chưa từng có giao dịch bán ra lần nào.
select t.transaction_id, f.fuel_name
from Transactions t
inner join Pumps p on p.pump_id = t.pump_id
right join FuelTypes f on f.fuel_type_id = p.fuel_type_id
where t.transaction_id is null;

-- Tính tổng doanh thu (total_amount) mà mỗi trụ bơm đã mang lại.
select p.pump_id, sum(t.total_amount)
from Transactions t
right join Pumps p on p.pump_id = t.pump_id
group by p.pump_id;

-- Hiển thị tên các khách hàng đã từng mua trên 2 loại nhiên liệu khác nhau.
select customer_name, count(distinct f.fuel_type_id) as total_fuel_types
from Transactions t
inner join Pumps p on p.pump_id = t.pump_id
inner join FuelTypes f on f.fuel_type_id = p.fuel_type_id
group by t.customer_name
having count(distinct f.fuel_type_id) >= 2;

-- Tìm loại xăng/dầu có giá mỗi lít cao nhất trong kho.
select fuel_name, price_per_liter
from FuelTypes
order by price_per_liter desc
limit 1;

-- Liệt kê thông tin các trụ bơm thuộc 'Khu A' đã thực hiện ít nhất 1 giao dịch. 
select p.pump_id, p.pump_location, last_maintenance, pump_type
from Transactions t
inner join Pumps p on p.pump_id = t.pump_id
where p.pump_location like 'Khu A%'
group by t.pump_id
having count(t.transaction_id) >= 2;