BEGIN TRANSACTION;
CREATE TABLE IF NOT EXISTS "auth_group" (
	"id"	integer NOT NULL,
	"name"	varchar(150) NOT NULL UNIQUE,
	PRIMARY KEY("id" AUTOINCREMENT)
);
CREATE TABLE IF NOT EXISTS "auth_group_permissions" (
	"id"	integer NOT NULL,
	"group_id"	integer NOT NULL,
	"permission_id"	integer NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT),
	FOREIGN KEY("group_id") REFERENCES "auth_group"("id") DEFERRABLE INITIALLY DEFERRED,
	FOREIGN KEY("permission_id") REFERENCES "auth_permission"("id") DEFERRABLE INITIALLY DEFERRED
);
CREATE TABLE IF NOT EXISTS "auth_permission" (
	"id"	integer NOT NULL,
	"content_type_id"	integer NOT NULL,
	"codename"	varchar(100) NOT NULL,
	"name"	varchar(255) NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT),
	FOREIGN KEY("content_type_id") REFERENCES "django_content_type"("id") DEFERRABLE INITIALLY DEFERRED
);
CREATE TABLE IF NOT EXISTS "auth_user" (
	"id"	integer NOT NULL,
	"password"	varchar(128) NOT NULL,
	"last_login"	datetime,
	"is_superuser"	bool NOT NULL,
	"username"	varchar(150) NOT NULL UNIQUE,
	"last_name"	varchar(150) NOT NULL,
	"email"	varchar(254) NOT NULL,
	"is_staff"	bool NOT NULL,
	"is_active"	bool NOT NULL,
	"date_joined"	datetime NOT NULL,
	"first_name"	varchar(150) NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT)
);
CREATE TABLE IF NOT EXISTS "auth_user_groups" (
	"id"	integer NOT NULL,
	"user_id"	integer NOT NULL,
	"group_id"	integer NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT),
	FOREIGN KEY("group_id") REFERENCES "auth_group"("id") DEFERRABLE INITIALLY DEFERRED,
	FOREIGN KEY("user_id") REFERENCES "auth_user"("id") DEFERRABLE INITIALLY DEFERRED
);
CREATE TABLE IF NOT EXISTS "auth_user_user_permissions" (
	"id"	integer NOT NULL,
	"user_id"	integer NOT NULL,
	"permission_id"	integer NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT),
	FOREIGN KEY("permission_id") REFERENCES "auth_permission"("id") DEFERRABLE INITIALLY DEFERRED,
	FOREIGN KEY("user_id") REFERENCES "auth_user"("id") DEFERRABLE INITIALLY DEFERRED
);
CREATE TABLE IF NOT EXISTS "django_admin_log" (
	"id"	integer NOT NULL,
	"object_id"	text,
	"object_repr"	varchar(200) NOT NULL,
	"action_flag"	smallint unsigned NOT NULL CHECK("action_flag" >= 0),
	"change_message"	text NOT NULL,
	"content_type_id"	integer,
	"user_id"	integer NOT NULL,
	"action_time"	datetime NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT),
	FOREIGN KEY("content_type_id") REFERENCES "django_content_type"("id") DEFERRABLE INITIALLY DEFERRED,
	FOREIGN KEY("user_id") REFERENCES "auth_user"("id") DEFERRABLE INITIALLY DEFERRED
);
CREATE TABLE IF NOT EXISTS "django_content_type" (
	"id"	integer NOT NULL,
	"app_label"	varchar(100) NOT NULL,
	"model"	varchar(100) NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT)
);
CREATE TABLE IF NOT EXISTS "django_migrations" (
	"id"	integer NOT NULL,
	"app"	varchar(255) NOT NULL,
	"name"	varchar(255) NOT NULL,
	"applied"	datetime NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT)
);
CREATE TABLE IF NOT EXISTS "django_session" (
	"session_key"	varchar(40) NOT NULL,
	"session_data"	text NOT NULL,
	"expire_date"	datetime NOT NULL,
	PRIMARY KEY("session_key")
);
CREATE TABLE IF NOT EXISTS "djangoapp_booking" (
	"id"	integer NOT NULL,
	"customer_name"	varchar(100) NOT NULL,
	"email"	varchar(254) NOT NULL,
	"phone"	varchar(15) NOT NULL,
	"movie"	varchar(100) NOT NULL,
	"date"	date NOT NULL,
	"showtime"	varchar(20) NOT NULL,
	"tickets"	integer NOT NULL,
	"requests"	text NOT NULL,
	"terms"	bool NOT NULL,
	"seat"	varchar(100) NOT NULL,
	"id_card"	varchar(100),
	PRIMARY KEY("id" AUTOINCREMENT)
);
CREATE TABLE IF NOT EXISTS "djangoapp_customerprofile" (
	"id"	integer NOT NULL,
	"phone"	varchar(15) NOT NULL UNIQUE,
	"id_proof"	varchar(100),
	"role"	varchar(10) NOT NULL,
	"user_id"	integer NOT NULL UNIQUE,
	PRIMARY KEY("id" AUTOINCREMENT),
	FOREIGN KEY("user_id") REFERENCES "auth_user"("id") DEFERRABLE INITIALLY DEFERRED,
	CONSTRAINT "valid_customer_role" CHECK("role" IN ('CUSTOMER', 'ADMIN'))
);
CREATE TABLE IF NOT EXISTS "djangoapp_movie" (
	"id"	integer NOT NULL,
	"title"	varchar(150) NOT NULL UNIQUE,
	"genre"	varchar(50) NOT NULL,
	"duration_mins"	integer unsigned NOT NULL CHECK("duration_mins" >= 0),
	"language"	varchar(30) NOT NULL,
	"poster_path"	varchar(255),
	"is_active"	bool NOT NULL,
	"poster"	varchar(100),
	PRIMARY KEY("id" AUTOINCREMENT),
	CONSTRAINT "valid_movie_duration" CHECK("duration_mins" > 0)
);
CREATE TABLE IF NOT EXISTS "djangoapp_reservationseat" (
	"id"	integer NOT NULL,
	"seat_id"	bigint NOT NULL,
	"showtime_id"	bigint NOT NULL,
	"reservation_id"	bigint NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT),
	CONSTRAINT "prevent_double_booking_per_show" UNIQUE("showtime_id","seat_id"),
	FOREIGN KEY("reservation_id") REFERENCES "djangoapp_ticketreservation"("id") DEFERRABLE INITIALLY DEFERRED,
	FOREIGN KEY("seat_id") REFERENCES "djangoapp_seat"("id") DEFERRABLE INITIALLY DEFERRED,
	FOREIGN KEY("showtime_id") REFERENCES "djangoapp_showtime"("id") DEFERRABLE INITIALLY DEFERRED
);
CREATE TABLE IF NOT EXISTS "djangoapp_seat" (
	"id"	integer NOT NULL,
	"row_label"	varchar(5) NOT NULL,
	"seat_number"	integer unsigned NOT NULL CHECK("seat_number" >= 0),
	"is_active"	bool NOT NULL,
	"tier_id"	bigint NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT),
	CONSTRAINT "unique_seat_position" UNIQUE("row_label","seat_number"),
	FOREIGN KEY("tier_id") REFERENCES "djangoapp_seattier"("id") DEFERRABLE INITIALLY DEFERRED,
	CONSTRAINT "valid_seat_number" CHECK("seat_number" > 0)
);
CREATE TABLE IF NOT EXISTS "djangoapp_seattier" (
	"id"	integer NOT NULL,
	"tier_name"	varchar(30) NOT NULL UNIQUE,
	"base_price"	decimal NOT NULL,
	"description"	varchar(100) NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT),
	CONSTRAINT "valid_tier_base_price" CHECK("base_price" > '0')
);
CREATE TABLE IF NOT EXISTS "djangoapp_showtime" (
	"id"	integer NOT NULL,
	"screen_name"	varchar(50) NOT NULL,
	"show_date"	date NOT NULL,
	"show_time"	time NOT NULL,
	"movie_id"	bigint NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT),
	CONSTRAINT "unique_screen_show_slot" UNIQUE("screen_name","show_date","show_time"),
	FOREIGN KEY("movie_id") REFERENCES "djangoapp_movie"("id") DEFERRABLE INITIALLY DEFERRED
);
CREATE TABLE IF NOT EXISTS "djangoapp_ticketreservation" (
	"id"	integer NOT NULL,
	"total_amount"	decimal NOT NULL,
	"booking_status"	varchar(15) NOT NULL,
	"booked_at"	datetime NOT NULL,
	"customer_id"	bigint NOT NULL,
	"showtime_id"	bigint NOT NULL,
	PRIMARY KEY("id" AUTOINCREMENT),
	FOREIGN KEY("customer_id") REFERENCES "djangoapp_customerprofile"("id") DEFERRABLE INITIALLY DEFERRED,
	FOREIGN KEY("showtime_id") REFERENCES "djangoapp_showtime"("id") DEFERRABLE INITIALLY DEFERRED,
	CONSTRAINT "valid_booking_amount" CHECK("total_amount" >= '0'),
	CONSTRAINT "valid_booking_status" CHECK("booking_status" IN ('CONFIRMED', 'CANCELLED'))
);
INSERT INTO "auth_group" VALUES (1,'Admin');
INSERT INTO "auth_group" VALUES (2,'User');
INSERT INTO "auth_permission" VALUES (1,1,'add_logentry','Can add log entry');
INSERT INTO "auth_permission" VALUES (2,1,'change_logentry','Can change log entry');
INSERT INTO "auth_permission" VALUES (3,1,'delete_logentry','Can delete log entry');
INSERT INTO "auth_permission" VALUES (4,1,'view_logentry','Can view log entry');
INSERT INTO "auth_permission" VALUES (5,3,'add_permission','Can add permission');
INSERT INTO "auth_permission" VALUES (6,3,'change_permission','Can change permission');
INSERT INTO "auth_permission" VALUES (7,3,'delete_permission','Can delete permission');
INSERT INTO "auth_permission" VALUES (8,3,'view_permission','Can view permission');
INSERT INTO "auth_permission" VALUES (9,2,'add_group','Can add group');
INSERT INTO "auth_permission" VALUES (10,2,'change_group','Can change group');
INSERT INTO "auth_permission" VALUES (11,2,'delete_group','Can delete group');
INSERT INTO "auth_permission" VALUES (12,2,'view_group','Can view group');
INSERT INTO "auth_permission" VALUES (13,4,'add_user','Can add user');
INSERT INTO "auth_permission" VALUES (14,4,'change_user','Can change user');
INSERT INTO "auth_permission" VALUES (15,4,'delete_user','Can delete user');
INSERT INTO "auth_permission" VALUES (16,4,'view_user','Can view user');
INSERT INTO "auth_permission" VALUES (17,5,'add_contenttype','Can add content type');
INSERT INTO "auth_permission" VALUES (18,5,'change_contenttype','Can change content type');
INSERT INTO "auth_permission" VALUES (19,5,'delete_contenttype','Can delete content type');
INSERT INTO "auth_permission" VALUES (20,5,'view_contenttype','Can view content type');
INSERT INTO "auth_permission" VALUES (21,6,'add_session','Can add session');
INSERT INTO "auth_permission" VALUES (22,6,'change_session','Can change session');
INSERT INTO "auth_permission" VALUES (23,6,'delete_session','Can delete session');
INSERT INTO "auth_permission" VALUES (24,6,'view_session','Can view session');
INSERT INTO "auth_permission" VALUES (25,7,'add_booking','Can add booking');
INSERT INTO "auth_permission" VALUES (26,7,'change_booking','Can change booking');
INSERT INTO "auth_permission" VALUES (27,7,'delete_booking','Can delete booking');
INSERT INTO "auth_permission" VALUES (28,7,'view_booking','Can view booking');
INSERT INTO "auth_permission" VALUES (29,8,'add_customerprofile','Can add customer profile');
INSERT INTO "auth_permission" VALUES (30,8,'change_customerprofile','Can change customer profile');
INSERT INTO "auth_permission" VALUES (31,8,'delete_customerprofile','Can delete customer profile');
INSERT INTO "auth_permission" VALUES (32,8,'view_customerprofile','Can view customer profile');
INSERT INTO "auth_permission" VALUES (33,9,'add_movie','Can add movie');
INSERT INTO "auth_permission" VALUES (34,9,'change_movie','Can change movie');
INSERT INTO "auth_permission" VALUES (35,9,'delete_movie','Can delete movie');
INSERT INTO "auth_permission" VALUES (36,9,'view_movie','Can view movie');
INSERT INTO "auth_permission" VALUES (37,10,'add_showtime','Can add showtime');
INSERT INTO "auth_permission" VALUES (38,10,'change_showtime','Can change showtime');
INSERT INTO "auth_permission" VALUES (39,10,'delete_showtime','Can delete showtime');
INSERT INTO "auth_permission" VALUES (40,10,'view_showtime','Can view showtime');
INSERT INTO "auth_permission" VALUES (41,11,'add_seattier','Can add seat tier');
INSERT INTO "auth_permission" VALUES (42,11,'change_seattier','Can change seat tier');
INSERT INTO "auth_permission" VALUES (43,11,'delete_seattier','Can delete seat tier');
INSERT INTO "auth_permission" VALUES (44,11,'view_seattier','Can view seat tier');
INSERT INTO "auth_permission" VALUES (45,12,'add_seat','Can add seat');
INSERT INTO "auth_permission" VALUES (46,12,'change_seat','Can change seat');
INSERT INTO "auth_permission" VALUES (47,12,'delete_seat','Can delete seat');
INSERT INTO "auth_permission" VALUES (48,12,'view_seat','Can view seat');
INSERT INTO "auth_permission" VALUES (49,14,'add_ticketreservation','Can add ticket reservation');
INSERT INTO "auth_permission" VALUES (50,14,'change_ticketreservation','Can change ticket reservation');
INSERT INTO "auth_permission" VALUES (51,14,'delete_ticketreservation','Can delete ticket reservation');
INSERT INTO "auth_permission" VALUES (52,14,'view_ticketreservation','Can view ticket reservation');
INSERT INTO "auth_permission" VALUES (53,13,'add_reservationseat','Can add reservation seat');
INSERT INTO "auth_permission" VALUES (54,13,'change_reservationseat','Can change reservation seat');
INSERT INTO "auth_permission" VALUES (55,13,'delete_reservationseat','Can delete reservation seat');
INSERT INTO "auth_permission" VALUES (56,13,'view_reservationseat','Can view reservation seat');
INSERT INTO "auth_user" VALUES (1,'pbkdf2_sha256$1500000$KcxUyaRC21pDMihRYzoyFB$xyBfZsjhtp73DfJI5+YeKpNifZWCiZMx5mAKTD/A8uc=','2026-11-09 14:15:55.850507',0,'KavithaKR','','',0,1,'2026-11-08 11:27:55.832603','');
INSERT INTO "auth_user" VALUES (2,'pbkdf2_sha256$1500000$BGP1YuDe5sFLneYboxGHAf$/lfdGRP80Xj3xQIFdklaHXpzVFgWh5e/OZ3YDgM+e2A=','2026-11-24 14:19:22.201032',1,'kavitha_kr','','kavitha.kr@msds.christuniversity.in',1,1,'2026-11-08 15:54:54','');
INSERT INTO "auth_user" VALUES (3,'pbkdf2_sha256$1500000$5j0ASUkGpoE72qNyEurxsW$8EN8hhCMWmfvxEMWQ/X+LYcO/qjBSD5AyXnEBLL2buU=','2026-11-08 16:12:23.371558',0,'cineuser','','',0,1,'2026-11-08 16:07:45','');
INSERT INTO "auth_user" VALUES (4,'pbkdf2_sha256$1500000$qFaIbfyMQDGluDZdHCcMx5$/mSwYOrtuuW7qP8e+LrtsrPecFTdrMYyXa3KiNuSntc=','2026-11-23 05:50:26.412391',0,'VivekP','','',0,1,'2026-11-09 14:17:26.823021','');
INSERT INTO "auth_user" VALUES (5,'pbkdf2_sha256$1500000$3Zj9tb5d5380imcOj6aBfP$17A7LpPFPCEfsnEXpWGSqCD5xhsOjl/EpTA+TY/UbZk=','2026-11-15 07:21:33.768875',0,'RechanaKR','','',0,1,'2026-11-15 06:51:30.904368','');
INSERT INTO "auth_user" VALUES (6,'pbkdf2_sha256$1500000$Sbd7Hb6Gu6XY2392pKWHGX$fy/yf72ZCyI3fcTbt3xP4P/eWAEwaXX3D1+5piQd73M=','2026-11-16 06:39:03.894620',0,'Akhila','','',0,1,'2026-11-16 06:38:51.291537','');
INSERT INTO "auth_user" VALUES (7,'pbkdf2_sha256$1500000$kwPJkqjis85PETH8D1WOIB$FDRZENr4uAQ+AsS0r4pCs0WOx7sBKpDWgaBuSfmlXew=','2026-11-16 10:37:27.616894',0,'Bianca','','',0,1,'2026-11-16 09:38:09.118409','');
INSERT INTO "auth_user" VALUES (8,'pbkdf2_sha256$1500000$ox9kfIoQN55gypvf4sz8rj$Uj0E1wB/2MykuCR29e6P2MskBjobOlYXsLeBIR4GgVI=','2026-11-19 16:48:03.651324',0,'rahul_test','','',0,1,'2026-11-19 16:47:09.102618','');
INSERT INTO "auth_user_groups" VALUES (1,3,2);
INSERT INTO "auth_user_groups" VALUES (2,4,2);
INSERT INTO "auth_user_groups" VALUES (3,5,2);
INSERT INTO "auth_user_groups" VALUES (4,6,2);
INSERT INTO "auth_user_groups" VALUES (5,7,2);
INSERT INTO "auth_user_groups" VALUES (6,8,2);
INSERT INTO "django_admin_log" VALUES (1,'1','Admin',1,'[{"added": {}}]',2,2,'2026-11-08 15:58:03.045565');
INSERT INTO "django_admin_log" VALUES (2,'2','User',1,'[{"added": {}}]',2,2,'2026-11-08 15:58:41.306759');
INSERT INTO "django_admin_log" VALUES (3,'2','kavitha_kr',2,'[]',4,2,'2026-11-08 16:04:17.240687');
INSERT INTO "django_admin_log" VALUES (4,'3','cineuser',2,'[]',4,2,'2026-11-08 16:11:18.660061');
INSERT INTO "django_admin_log" VALUES (5,'4','OM (Tamil)',2,'[{"changed": {"fields": ["Poster"]}}]',9,2,'2026-11-24 17:29:29.708492');
INSERT INTO "django_admin_log" VALUES (6,'3','Bethlehem Kudumba Unit (Malayalam)',2,'[{"changed": {"fields": ["Poster", "Poster path"]}}]',9,2,'2026-11-24 17:32:53.878695');
INSERT INTO "django_admin_log" VALUES (7,'4','OM (Tamil)',2,'[]',9,2,'2026-11-24 17:33:01.364543');
INSERT INTO "django_admin_log" VALUES (8,'3','Bethlehem Kudumba Unit (Malayalam)',2,'[]',9,2,'2026-11-24 17:33:10.733474');
INSERT INTO "django_admin_log" VALUES (9,'2','Pradhama Drishtya Kuttakar (English)',2,'[{"changed": {"fields": ["Poster", "Poster path"]}}]',9,2,'2026-11-24 17:33:40.656997');
INSERT INTO "django_admin_log" VALUES (10,'1','Avengers Endgame (English)',2,'[{"changed": {"fields": ["Poster", "Poster path"]}}]',9,2,'2026-11-24 17:34:10.945329');
INSERT INTO "django_admin_log" VALUES (11,'1','Avengers Endgame (English)',2,'[]',9,2,'2026-11-24 17:34:27.354714');
INSERT INTO "django_content_type" VALUES (1,'admin','logentry');
INSERT INTO "django_content_type" VALUES (2,'auth','group');
INSERT INTO "django_content_type" VALUES (3,'auth','permission');
INSERT INTO "django_content_type" VALUES (4,'auth','user');
INSERT INTO "django_content_type" VALUES (5,'contenttypes','contenttype');
INSERT INTO "django_content_type" VALUES (6,'sessions','session');
INSERT INTO "django_content_type" VALUES (7,'djangoapp','booking');
INSERT INTO "django_content_type" VALUES (8,'djangoapp','customerprofile');
INSERT INTO "django_content_type" VALUES (9,'djangoapp','movie');
INSERT INTO "django_content_type" VALUES (10,'djangoapp','showtime');
INSERT INTO "django_content_type" VALUES (11,'djangoapp','seattier');
INSERT INTO "django_content_type" VALUES (12,'djangoapp','seat');
INSERT INTO "django_content_type" VALUES (13,'djangoapp','reservationseat');
INSERT INTO "django_content_type" VALUES (14,'djangoapp','ticketreservation');
INSERT INTO "django_migrations" VALUES (1,'contenttypes','0001_initial','2026-11-02 06:37:56.409681');
INSERT INTO "django_migrations" VALUES (2,'auth','0001_initial','2026-11-02 06:37:56.428907');
INSERT INTO "django_migrations" VALUES (3,'admin','0001_initial','2026-11-02 06:37:56.445308');
INSERT INTO "django_migrations" VALUES (4,'admin','0002_logentry_remove_auto_add','2026-11-02 06:37:56.458012');
INSERT INTO "django_migrations" VALUES (5,'admin','0003_logentry_add_action_flag_choices','2026-11-02 06:37:56.469692');
INSERT INTO "django_migrations" VALUES (6,'contenttypes','0002_remove_content_type_name','2026-11-02 06:37:56.491227');
INSERT INTO "django_migrations" VALUES (7,'auth','0002_alter_permission_name_max_length','2026-11-02 06:37:56.503674');
INSERT INTO "django_migrations" VALUES (8,'auth','0003_alter_user_email_max_length','2026-11-02 06:37:56.516894');
INSERT INTO "django_migrations" VALUES (9,'auth','0004_alter_user_username_opts','2026-11-02 06:37:56.525643');
INSERT INTO "django_migrations" VALUES (10,'auth','0005_alter_user_last_login_null','2026-11-02 06:37:56.540152');
INSERT INTO "django_migrations" VALUES (11,'auth','0006_require_contenttypes_0002','2026-11-02 06:37:56.546245');
INSERT INTO "django_migrations" VALUES (12,'auth','0007_alter_validators_add_error_messages','2026-11-02 06:37:56.555951');
INSERT INTO "django_migrations" VALUES (13,'auth','0008_alter_user_username_max_length','2026-11-02 06:37:56.571764');
INSERT INTO "django_migrations" VALUES (14,'auth','0009_alter_user_last_name_max_length','2026-11-02 06:37:56.592470');
INSERT INTO "django_migrations" VALUES (15,'auth','0010_alter_group_name_max_length','2026-11-02 06:37:56.620938');
INSERT INTO "django_migrations" VALUES (16,'auth','0011_update_proxy_permissions','2026-11-02 06:37:56.640390');
INSERT INTO "django_migrations" VALUES (17,'auth','0012_alter_user_first_name_max_length','2026-11-02 06:37:56.660531');
INSERT INTO "django_migrations" VALUES (18,'djangoapp','0001_initial','2026-11-02 06:37:56.671273');
INSERT INTO "django_migrations" VALUES (19,'sessions','0001_initial','2026-11-02 06:37:56.685545');
INSERT INTO "django_migrations" VALUES (20,'djangoapp','0002_alter_booking_seat','2026-11-15 07:14:01.145923');
INSERT INTO "django_migrations" VALUES (21,'djangoapp','0003_booking_id_card','2026-11-16 09:35:27.320826');
INSERT INTO "django_migrations" VALUES (22,'djangoapp','0004_customerprofile','2026-11-19 05:02:09.779974');
INSERT INTO "django_migrations" VALUES (23,'djangoapp','0005_movie','2026-11-19 05:17:22.547822');
INSERT INTO "django_migrations" VALUES (24,'djangoapp','0006_showtime','2026-11-19 13:12:36.267815');
INSERT INTO "django_migrations" VALUES (25,'djangoapp','0007_seattier','2026-11-19 13:14:42.173552');
INSERT INTO "django_migrations" VALUES (26,'djangoapp','0008_seat','2026-11-19 13:17:03.088854');
INSERT INTO "django_migrations" VALUES (27,'djangoapp','0009_ticketreservation_reservationseat_and_more','2026-11-19 13:30:02.920839');
INSERT INTO "django_migrations" VALUES (28,'djangoapp','0010_movie_is_active_movie_poster','2026-11-23 06:09:40.473124');
INSERT INTO "django_session" VALUES ('59azevkyxeo04uqo0o8cmq9mi0aiw0e2','eyJlbWFpbCI6ImFiZEBnbWFpbC5jb20ifQ:1xNr13:TpOGLdDEDtozw6uX9iEhlQolvze7ePIld7jXi9515vk','2026-11-16 12:19:57.834478');
INSERT INTO "django_session" VALUES ('1w3bneikenq233ob9719uz929h5pkglp','.eJxVjEEOwiAQRe_C2pAy7Yzg0n3PQIYBpGpoUtqV8e7apAvd_vfefynP21r81tLip6gualCn3y2wPFLdQbxzvc1a5rouU9C7og_a9DjH9Lwe7t9B4Va-de9YACxbQDToIAsNJiInCpSpEweD6U082w4AxZJ1IsJEwXUY-8zq_QHDijdI:1xQQBp:VlBjgIFqv9EFCfNluBKXIg-H_IuLLkf3ZGl3u6nX9pM','2026-11-23 14:17:41.451691');
INSERT INTO "django_session" VALUES ('jgqo3rn7yishll5srwtkf1pt49ji0on3','.eJxVjDsOwjAQBe_iGlnG3zUlfc5g7dpeHECxlE-FuDtESgHtm5n3Egm3taVtqXMai7iIIE6_G2F-1GkH5Y7Trcvcp3UeSe6KPOgih17q83q4fwcNl_atKbsYS_VMKlYg9NqCBec0kGHLGpWxAVHHMwAzKuZSMjhLnpQJVon3B_QvOBQ:1xSu5X:wbsVAhChGdPOE7vbgj0kHUyKu4FDuRnqEaN-Vs3cNMA','2026-11-30 10:37:27.620788');
INSERT INTO "django_session" VALUES ('9s4xcwbx6utdumqhrzr6h16finxib4zg','.eJxVjEEOwiAQRe_C2pAy7Yzg0n3PQIYBpGpoUtqV8e7apAvd_vfefynP21r81tLip6gualCn3y2wPFLdQbxzvc1a5rouU9C7og_a9DjH9Lwe7t9B4Va-de9YACxbQDToIAsNJiInCpSpEweD6U082w4AxZJ1IsJEwXUY-8zq_QHDijdI:1xVMwc:avTgo9_ger0OZ43uny_YmkyM_rBm9g8EDguCRSPCSqc','2026-12-07 05:50:26.424560');
INSERT INTO "django_session" VALUES ('8dxeij8icjs0sajpj6wx4nskd23vbs28','.eJxVjMsOgjAQRf-la9OUQh_j0j3xE5ppOxUUaULBjfHfLQkL3d5z7nkzh9s6uK3Q4sbIzkyy0-_mMTxo3kG843zLPOR5XUbPd4UftPA-R5ouh_sXGLAM9W2tbBRpBBRtIz2QsCBUgEQpocE2GalDJ8BGVNYobTQm0ZBEUBaU7Gp0wrK6Z36NVHvXnn2-6cs87A:1xVuPi:Aq6hSlcrULpYVLIgRlGfBujJ6RBVApI2YarOK-pWjzU','2026-12-08 17:34:42.263525');
INSERT INTO "djangoapp_booking" VALUES (1,'Liba','liba@123gmail.com','8907456670','Bethlehem Kudumba Unit','2026-10-02','6:00 PM',4,'Provide me food',1,'Standard',NULL);
INSERT INTO "djangoapp_booking" VALUES (3,'RechanaKR','rechana23@gmail.com','9180009876','Avengers Endgame','2026-11-19','1:30 PM',4,'',0,'E6, E7, E8, E9',NULL);
INSERT INTO "djangoapp_booking" VALUES (5,'RechanaKR','rech@123gmail.com','91101000000','Avengers Endgame','2026-04-20','1:30 PM',1,'',0,'F7',NULL);
INSERT INTO "djangoapp_booking" VALUES (6,'RechanaKR','rech123@gmail.com','4378900000','Pradhama Drishtya Kuttakar','2026-09-23','10:00 AM',1,'',0,'D7',NULL);
INSERT INTO "djangoapp_booking" VALUES (7,'Akhila','aki@gmail.com','9090909090','Bethlehem Kudumba Unit','2026-11-18','1:30 PM',1,'',0,'I7',NULL);
INSERT INTO "djangoapp_booking" VALUES (8,'Akhila','akhi123@gmail.com','9087564738','Pradhama Drishtya Kuttakar','2026-11-25','6:00 PM',1,'',0,'F7','');
INSERT INTO "djangoapp_booking" VALUES (9,'Bianca','bian@123gmail.com','9190909090','Bethlehem Kudumba Unit','2026-12-03','6:00 PM',1,'',0,'C7','');
INSERT INTO "djangoapp_booking" VALUES (10,'Bianca','bian@gmail.com','9090909090','Bethlehem Kudumba Unit','2026-11-19','1:30 PM',1,'',0,'D7','');
INSERT INTO "djangoapp_booking" VALUES (11,'Bianca','bian@gmail.com','9090909090','Bethlehem Kudumba Unit','2026-11-19','1:30 PM',1,'',0,'F8','');
INSERT INTO "djangoapp_booking" VALUES (12,'rahul_test','rahul@gmail.com','8190909090','Pradhama Drishtya Kuttakar','2026-11-27','1:30 PM',1,'',0,'E7','id_cards/hunt_the_ship2.jpg');
INSERT INTO "djangoapp_booking" VALUES (13,'VivekP','vivek@gmail.com','9090909890','Pradhama Drishtya Kuttakar','2026-12-04','1:30 PM',1,'',0,'G8','id_cards/Screenshot_2025-08-06_120844.png');
INSERT INTO "djangoapp_customerprofile" VALUES (1,'9000010007','','CUSTOMER',8);
INSERT INTO "djangoapp_customerprofile" VALUES (2,'9090909890','','CUSTOMER',4);
INSERT INTO "djangoapp_movie" VALUES (1,'Avengers Endgame','Super hero action/Sci-fi epic',130,'English','"D:\Christ\trimester2\FSWD\Posters\avengers.png"',1,'movie_posters/avengers.png');
INSERT INTO "djangoapp_movie" VALUES (2,'Pradhama Drishtya Kuttakar','Crime-thriller/ Police procedural',115,'English','"D:\Christ\trimester2\FSWD\Posters\PDK.png"',1,'movie_posters/PDK.png');
INSERT INTO "djangoapp_movie" VALUES (3,'Bethlehem Kudumba Unit','Romance/ Comedy-drama',120,'Malayalam','"D:\Christ\trimester2\FSWD\Posters\BKU.png"',1,'movie_posters/BKU.png');
INSERT INTO "djangoapp_movie" VALUES (4,'OM','Action Thriller',150,'Tamil','"D:\Christ\trimester2\FSWD\Posters\OM poster.png"',1,'movie_posters/OM_poster.png');
INSERT INTO "djangoapp_reservationseat" VALUES (1,7,2,2);
INSERT INTO "djangoapp_seat" VALUES (1,'A',1,1,1);
INSERT INTO "djangoapp_seat" VALUES (2,'D',1,1,2);
INSERT INTO "djangoapp_seat" VALUES (3,'G',1,1,3);
INSERT INTO "djangoapp_seat" VALUES (4,'A',2,1,1);
INSERT INTO "djangoapp_seat" VALUES (5,'D',2,1,2);
INSERT INTO "djangoapp_seat" VALUES (6,'G',2,1,3);
INSERT INTO "djangoapp_seat" VALUES (7,'G',8,1,3);
INSERT INTO "djangoapp_seat" VALUES (8,'A',3,1,1);
INSERT INTO "djangoapp_seat" VALUES (9,'A',4,1,1);
INSERT INTO "djangoapp_seat" VALUES (10,'A',5,1,1);
INSERT INTO "djangoapp_seat" VALUES (11,'A',6,1,1);
INSERT INTO "djangoapp_seat" VALUES (12,'A',7,1,1);
INSERT INTO "djangoapp_seat" VALUES (13,'A',8,1,1);
INSERT INTO "djangoapp_seat" VALUES (14,'A',9,1,1);
INSERT INTO "djangoapp_seat" VALUES (15,'A',10,1,1);
INSERT INTO "djangoapp_seat" VALUES (16,'A',11,1,1);
INSERT INTO "djangoapp_seat" VALUES (17,'A',12,1,1);
INSERT INTO "djangoapp_seat" VALUES (18,'A',13,1,1);
INSERT INTO "djangoapp_seat" VALUES (19,'A',14,1,1);
INSERT INTO "djangoapp_seat" VALUES (20,'B',1,1,1);
INSERT INTO "djangoapp_seat" VALUES (21,'B',2,1,1);
INSERT INTO "djangoapp_seat" VALUES (22,'B',3,1,1);
INSERT INTO "djangoapp_seat" VALUES (23,'B',4,1,1);
INSERT INTO "djangoapp_seat" VALUES (24,'B',5,1,1);
INSERT INTO "djangoapp_seat" VALUES (25,'B',6,1,1);
INSERT INTO "djangoapp_seat" VALUES (26,'B',7,1,1);
INSERT INTO "djangoapp_seat" VALUES (27,'B',8,1,1);
INSERT INTO "djangoapp_seat" VALUES (28,'B',9,1,1);
INSERT INTO "djangoapp_seat" VALUES (29,'B',10,1,1);
INSERT INTO "djangoapp_seat" VALUES (30,'B',11,1,1);
INSERT INTO "djangoapp_seat" VALUES (31,'B',12,1,1);
INSERT INTO "djangoapp_seat" VALUES (32,'B',13,1,1);
INSERT INTO "djangoapp_seat" VALUES (33,'B',14,1,1);
INSERT INTO "djangoapp_seat" VALUES (34,'C',1,1,1);
INSERT INTO "djangoapp_seat" VALUES (35,'C',2,1,1);
INSERT INTO "djangoapp_seat" VALUES (36,'C',3,1,1);
INSERT INTO "djangoapp_seat" VALUES (37,'C',4,1,1);
INSERT INTO "djangoapp_seat" VALUES (38,'C',5,1,1);
INSERT INTO "djangoapp_seat" VALUES (39,'C',6,1,1);
INSERT INTO "djangoapp_seat" VALUES (40,'C',7,1,1);
INSERT INTO "djangoapp_seat" VALUES (41,'C',8,1,1);
INSERT INTO "djangoapp_seat" VALUES (42,'C',9,1,1);
INSERT INTO "djangoapp_seat" VALUES (43,'C',10,1,1);
INSERT INTO "djangoapp_seat" VALUES (44,'C',11,1,1);
INSERT INTO "djangoapp_seat" VALUES (45,'C',12,1,1);
INSERT INTO "djangoapp_seat" VALUES (46,'C',13,1,1);
INSERT INTO "djangoapp_seat" VALUES (47,'C',14,1,1);
INSERT INTO "djangoapp_seat" VALUES (48,'D',3,1,2);
INSERT INTO "djangoapp_seat" VALUES (49,'D',4,1,2);
INSERT INTO "djangoapp_seat" VALUES (50,'D',5,1,2);
INSERT INTO "djangoapp_seat" VALUES (51,'D',6,1,2);
INSERT INTO "djangoapp_seat" VALUES (52,'D',7,1,2);
INSERT INTO "djangoapp_seat" VALUES (53,'D',8,1,2);
INSERT INTO "djangoapp_seat" VALUES (54,'D',9,1,2);
INSERT INTO "djangoapp_seat" VALUES (55,'D',10,1,2);
INSERT INTO "djangoapp_seat" VALUES (56,'D',11,1,2);
INSERT INTO "djangoapp_seat" VALUES (57,'D',12,1,2);
INSERT INTO "djangoapp_seat" VALUES (58,'D',13,1,2);
INSERT INTO "djangoapp_seat" VALUES (59,'D',14,1,2);
INSERT INTO "djangoapp_seat" VALUES (60,'E',1,1,2);
INSERT INTO "djangoapp_seat" VALUES (61,'E',2,1,2);
INSERT INTO "djangoapp_seat" VALUES (62,'E',3,1,2);
INSERT INTO "djangoapp_seat" VALUES (63,'E',4,1,2);
INSERT INTO "djangoapp_seat" VALUES (64,'E',5,1,2);
INSERT INTO "djangoapp_seat" VALUES (65,'E',6,1,2);
INSERT INTO "djangoapp_seat" VALUES (66,'E',7,1,2);
INSERT INTO "djangoapp_seat" VALUES (67,'E',8,1,2);
INSERT INTO "djangoapp_seat" VALUES (68,'E',9,1,2);
INSERT INTO "djangoapp_seat" VALUES (69,'E',10,1,2);
INSERT INTO "djangoapp_seat" VALUES (70,'E',11,1,2);
INSERT INTO "djangoapp_seat" VALUES (71,'E',12,1,2);
INSERT INTO "djangoapp_seat" VALUES (72,'E',13,1,2);
INSERT INTO "djangoapp_seat" VALUES (73,'E',14,1,2);
INSERT INTO "djangoapp_seat" VALUES (74,'F',1,1,2);
INSERT INTO "djangoapp_seat" VALUES (75,'F',2,1,2);
INSERT INTO "djangoapp_seat" VALUES (76,'F',3,1,2);
INSERT INTO "djangoapp_seat" VALUES (77,'F',4,1,2);
INSERT INTO "djangoapp_seat" VALUES (78,'F',5,1,2);
INSERT INTO "djangoapp_seat" VALUES (79,'F',6,1,2);
INSERT INTO "djangoapp_seat" VALUES (80,'F',7,1,2);
INSERT INTO "djangoapp_seat" VALUES (81,'F',8,1,2);
INSERT INTO "djangoapp_seat" VALUES (82,'F',9,1,2);
INSERT INTO "djangoapp_seat" VALUES (83,'F',10,1,2);
INSERT INTO "djangoapp_seat" VALUES (84,'F',11,1,2);
INSERT INTO "djangoapp_seat" VALUES (85,'F',12,1,2);
INSERT INTO "djangoapp_seat" VALUES (86,'F',13,1,2);
INSERT INTO "djangoapp_seat" VALUES (87,'F',14,1,2);
INSERT INTO "djangoapp_seat" VALUES (88,'G',3,1,3);
INSERT INTO "djangoapp_seat" VALUES (89,'G',4,1,3);
INSERT INTO "djangoapp_seat" VALUES (90,'G',5,1,3);
INSERT INTO "djangoapp_seat" VALUES (91,'G',6,1,3);
INSERT INTO "djangoapp_seat" VALUES (92,'G',7,1,3);
INSERT INTO "djangoapp_seat" VALUES (93,'G',9,1,3);
INSERT INTO "djangoapp_seat" VALUES (94,'G',10,1,3);
INSERT INTO "djangoapp_seat" VALUES (95,'G',11,1,3);
INSERT INTO "djangoapp_seat" VALUES (96,'G',12,1,3);
INSERT INTO "djangoapp_seat" VALUES (97,'G',13,1,3);
INSERT INTO "djangoapp_seat" VALUES (98,'G',14,1,3);
INSERT INTO "djangoapp_seat" VALUES (99,'H',1,1,3);
INSERT INTO "djangoapp_seat" VALUES (100,'H',2,1,3);
INSERT INTO "djangoapp_seat" VALUES (101,'H',3,1,3);
INSERT INTO "djangoapp_seat" VALUES (102,'H',4,1,3);
INSERT INTO "djangoapp_seat" VALUES (103,'H',5,1,3);
INSERT INTO "djangoapp_seat" VALUES (104,'H',6,1,3);
INSERT INTO "djangoapp_seat" VALUES (105,'H',7,1,3);
INSERT INTO "djangoapp_seat" VALUES (106,'H',8,1,3);
INSERT INTO "djangoapp_seat" VALUES (107,'H',9,1,3);
INSERT INTO "djangoapp_seat" VALUES (108,'H',10,1,3);
INSERT INTO "djangoapp_seat" VALUES (109,'H',11,1,3);
INSERT INTO "djangoapp_seat" VALUES (110,'H',12,1,3);
INSERT INTO "djangoapp_seat" VALUES (111,'H',13,1,3);
INSERT INTO "djangoapp_seat" VALUES (112,'H',14,1,3);
INSERT INTO "djangoapp_seat" VALUES (113,'I',1,1,3);
INSERT INTO "djangoapp_seat" VALUES (114,'I',2,1,3);
INSERT INTO "djangoapp_seat" VALUES (115,'I',3,1,3);
INSERT INTO "djangoapp_seat" VALUES (116,'I',4,1,3);
INSERT INTO "djangoapp_seat" VALUES (117,'I',5,1,3);
INSERT INTO "djangoapp_seat" VALUES (118,'I',6,1,3);
INSERT INTO "djangoapp_seat" VALUES (119,'I',7,1,3);
INSERT INTO "djangoapp_seat" VALUES (120,'I',8,1,3);
INSERT INTO "djangoapp_seat" VALUES (121,'I',9,1,3);
INSERT INTO "djangoapp_seat" VALUES (122,'I',10,1,3);
INSERT INTO "djangoapp_seat" VALUES (123,'I',11,1,3);
INSERT INTO "djangoapp_seat" VALUES (124,'I',12,1,3);
INSERT INTO "djangoapp_seat" VALUES (125,'I',13,1,3);
INSERT INTO "djangoapp_seat" VALUES (126,'I',14,1,3);
INSERT INTO "djangoapp_seattier" VALUES (1,'Gold',200,'Nearest to screen');
INSERT INTO "djangoapp_seattier" VALUES (2,'Diamond',350,'Middle executive section');
INSERT INTO "djangoapp_seattier" VALUES (3,'Platinum',500,'Farthest recliner section');
INSERT INTO "djangoapp_showtime" VALUES (1,'Screen 2 - Dolby Atmos','2026-11-26','18:00:00',1);
INSERT INTO "djangoapp_showtime" VALUES (2,'Screen 1 - IMAX','2026-11-20','23:10:00',2);
INSERT INTO "djangoapp_showtime" VALUES (3,'Screen 2 - Dolby Atmos','2026-11-28','03:10:00',3);
INSERT INTO "djangoapp_showtime" VALUES (4,'Screen 2 - Dolby Atmos','2026-12-04','21:30:00',4);
INSERT INTO "djangoapp_ticketreservation" VALUES (1,0,'CONFIRMED','2026-11-19 16:51:09.494819',1,2);
INSERT INTO "djangoapp_ticketreservation" VALUES (2,200,'CONFIRMED','2026-11-23 04:44:02.960304',2,2);
CREATE INDEX IF NOT EXISTS "auth_group_permissions_group_id_b120cbf9" ON "auth_group_permissions" (
	"group_id"
);
CREATE UNIQUE INDEX IF NOT EXISTS "auth_group_permissions_group_id_permission_id_0cd325b0_uniq" ON "auth_group_permissions" (
	"group_id",
	"permission_id"
);
CREATE INDEX IF NOT EXISTS "auth_group_permissions_permission_id_84c5c92e" ON "auth_group_permissions" (
	"permission_id"
);
CREATE INDEX IF NOT EXISTS "auth_permission_content_type_id_2f476e4b" ON "auth_permission" (
	"content_type_id"
);
CREATE UNIQUE INDEX IF NOT EXISTS "auth_permission_content_type_id_codename_01ab375a_uniq" ON "auth_permission" (
	"content_type_id",
	"codename"
);
CREATE INDEX IF NOT EXISTS "auth_user_groups_group_id_97559544" ON "auth_user_groups" (
	"group_id"
);
CREATE INDEX IF NOT EXISTS "auth_user_groups_user_id_6a12ed8b" ON "auth_user_groups" (
	"user_id"
);
CREATE UNIQUE INDEX IF NOT EXISTS "auth_user_groups_user_id_group_id_94350c0c_uniq" ON "auth_user_groups" (
	"user_id",
	"group_id"
);
CREATE INDEX IF NOT EXISTS "auth_user_user_permissions_permission_id_1fbb5f2c" ON "auth_user_user_permissions" (
	"permission_id"
);
CREATE INDEX IF NOT EXISTS "auth_user_user_permissions_user_id_a95ead1b" ON "auth_user_user_permissions" (
	"user_id"
);
CREATE UNIQUE INDEX IF NOT EXISTS "auth_user_user_permissions_user_id_permission_id_14a6b632_uniq" ON "auth_user_user_permissions" (
	"user_id",
	"permission_id"
);
CREATE INDEX IF NOT EXISTS "django_admin_log_content_type_id_c4bce8eb" ON "django_admin_log" (
	"content_type_id"
);
CREATE INDEX IF NOT EXISTS "django_admin_log_user_id_c564eba6" ON "django_admin_log" (
	"user_id"
);
CREATE UNIQUE INDEX IF NOT EXISTS "django_content_type_app_label_model_76bd3d3b_uniq" ON "django_content_type" (
	"app_label",
	"model"
);
CREATE INDEX IF NOT EXISTS "django_session_expire_date_a5c62663" ON "django_session" (
	"expire_date"
);
CREATE INDEX IF NOT EXISTS "djangoapp_reservationseat_reservation_id_caf39ce5" ON "djangoapp_reservationseat" (
	"reservation_id"
);
CREATE INDEX IF NOT EXISTS "djangoapp_reservationseat_seat_id_a539ae67" ON "djangoapp_reservationseat" (
	"seat_id"
);
CREATE INDEX IF NOT EXISTS "djangoapp_reservationseat_showtime_id_e5a26516" ON "djangoapp_reservationseat" (
	"showtime_id"
);
CREATE INDEX IF NOT EXISTS "djangoapp_seat_tier_id_684d7ee2" ON "djangoapp_seat" (
	"tier_id"
);
CREATE INDEX IF NOT EXISTS "djangoapp_showtime_movie_id_f5c96e6e" ON "djangoapp_showtime" (
	"movie_id"
);
CREATE INDEX IF NOT EXISTS "djangoapp_ticketreservation_customer_id_952e0575" ON "djangoapp_ticketreservation" (
	"customer_id"
);
CREATE INDEX IF NOT EXISTS "djangoapp_ticketreservation_showtime_id_f69fd442" ON "djangoapp_ticketreservation" (
	"showtime_id"
);
COMMIT;
