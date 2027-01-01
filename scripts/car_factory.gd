class_name CarFactory
# سيارات رياضية مبنية بالكود: هيكل انسيابي، مقصورة زجاجية، عجلات، جناح ومصابيح

const CARS := [
	{"name": "لاماسو", "body": 0, "color": Color(0.85, 0.86, 0.88), "stripe": 0, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 0, "aero": 0, "rim": 0, "top": 72.0, "acc": 24.0, "grip": 2.00, "price": 0, "perk": "start", "power": 1, "size": 0.9, "len": 1.0, "tall": 1.0, "wide": 1.0, "lights": 0},
	{"name": "إريدو", "body": 1, "color": Color(0.3, 0.04, 0.5), "stripe": 4, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 1, "aero": 0, "rim": 3, "top": 72.6, "acc": 24.2, "grip": 2.01, "price": 1500, "perk": "tank", "power": 1, "size": 1.02, "len": 0.93, "tall": 1.0, "wide": 1.0, "lights": 2},
	{"name": "كيش", "body": 5, "color": Color(0.75, 0.55, 0.15), "stripe": 8, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 2, "aero": 0, "rim": 1, "top": 73.2, "acc": 24.4, "grip": 2.02, "price": 1500, "perk": "regen", "power": 1, "size": 0.95, "len": 1.1, "tall": 1.09, "wide": 1.0, "lights": 1},
	{"name": "لكش", "body": 2, "color": Color(0.01, 0.35, 0.15), "stripe": 1, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 0, "aero": 1, "rim": 4, "top": 73.8, "acc": 24.7, "grip": 2.04, "price": 2000, "perk": "brakes", "power": 1, "size": 1.08, "len": 0.97, "tall": 1.09, "wide": 1.08, "lights": 0},
	{"name": "نيبور", "body": 3, "color": Color(0.9, 0.05, 0.4), "stripe": 5, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 2, "aero": 0, "rim": 2, "top": 74.4, "acc": 24.9, "grip": 2.05, "price": 2000, "perk": "bumper", "power": 1, "size": 0.93, "len": 1.06, "tall": 0.96, "wide": 1.08, "lights": 2},
	{"name": "عقرقوف", "body": 4, "color": Color(0.95, 0.72, 0.02), "stripe": 9, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 0, "aero": 0, "rim": 0, "top": 75.0, "acc": 25.1, "grip": 2.06, "price": 2500, "perk": "heavy", "power": 1, "size": 1.05, "len": 1.0, "tall": 0.96, "wide": 1.08, "lights": 2},
	{"name": "أوما", "body": 0, "color": Color(0.5, 0.0, 0.08), "stripe": 2, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 1, "aero": 0, "rim": 3, "top": 75.6, "acc": 25.3, "grip": 2.07, "price": 3000, "perk": "money", "power": 1, "size": 0.98, "len": 0.93, "tall": 1.04, "wide": 0.94, "lights": 1},
	{"name": "أكد", "body": 1, "color": Color(0.72, 0.02, 0.02), "stripe": 6, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 2, "aero": 1, "rim": 1, "top": 76.2, "acc": 25.5, "grip": 2.08, "price": 3500, "perk": "grip", "power": 1, "size": 0.9, "len": 1.1, "tall": 1.04, "wide": 0.94, "lights": 0},
	{"name": "سرجون", "body": 5, "color": Color(0.0, 0.55, 0.75), "stripe": 10, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 1, "aero": 0, "rim": 4, "top": 76.8, "acc": 25.8, "grip": 2.10, "price": 4000, "perk": "draft", "power": 1, "size": 1.02, "len": 0.97, "tall": 1.0, "wide": 0.94, "lights": 2},
	{"name": "ماري", "body": 2, "color": Color(0.1, 0.75, 0.6), "stripe": 3, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 2, "aero": 0, "rim": 2, "top": 77.4, "acc": 26.0, "grip": 2.11, "price": 4500, "perk": "finisher", "power": 1, "size": 0.95, "len": 1.06, "tall": 1.0, "wide": 1.0, "lights": 1},
	{"name": "زقورة أور", "body": 3, "color": Color(0.92, 0.3, 0.01), "stripe": 7, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 0, "aero": 0, "rim": 0, "top": 78.0, "acc": 26.2, "grip": 2.12, "price": 5000, "perk": "comeback", "power": 1, "size": 1.08, "len": 1.0, "tall": 1.09, "wide": 1.0, "lights": 1},
	{"name": "حمورابي", "body": 4, "color": Color(0.02, 0.04, 0.16), "stripe": 1, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 1, "aero": 1, "rim": 3, "top": 78.6, "acc": 26.4, "grip": 2.13, "price": 5500, "perk": "turbo", "power": 1, "size": 0.93, "len": 0.93, "tall": 1.09, "wide": 1.0, "lights": 0},
	{"name": "نرام سين", "body": 0, "color": Color(0.02, 0.02, 0.025), "stripe": 5, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 0, "aero": 0, "rim": 1, "top": 79.2, "acc": 26.6, "grip": 2.14, "price": 6500, "perk": "start", "power": 1, "size": 1.05, "len": 1.1, "tall": 0.96, "wide": 1.08, "lights": 2},
	{"name": "إنليل", "body": 1, "color": Color(0.55, 0.8, 0.02), "stripe": 9, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 1, "aero": 0, "rim": 4, "top": 79.8, "acc": 26.9, "grip": 2.16, "price": 7000, "perk": "tank", "power": 1, "size": 0.98, "len": 0.97, "tall": 0.96, "wide": 1.08, "lights": 1},
	{"name": "ننورتا", "body": 5, "color": Color(0.02, 0.2, 0.65), "stripe": 2, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 2, "aero": 0, "rim": 2, "top": 80.4, "acc": 27.1, "grip": 2.17, "price": 8000, "perk": "regen", "power": 1, "size": 0.9, "len": 1.06, "tall": 1.04, "wide": 1.08, "lights": 0},
	{"name": "مردوخ", "body": 2, "color": Color(0.35, 0.37, 0.4), "stripe": 6, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 0, "aero": 1, "rim": 0, "top": 81.0, "acc": 27.3, "grip": 2.18, "price": 9000, "perk": "brakes", "power": 1, "size": 1.02, "len": 1.0, "tall": 1.04, "wide": 0.94, "lights": 0},
	{"name": "أدد", "body": 3, "color": Color(0.85, 0.86, 0.88), "stripe": 10, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 2, "aero": 0, "rim": 3, "top": 81.6, "acc": 27.5, "grip": 2.19, "price": 10000, "perk": "bumper", "power": 1, "size": 0.95, "len": 0.93, "tall": 1.0, "wide": 0.94, "lights": 2},
	{"name": "سين", "body": 4, "color": Color(0.3, 0.04, 0.5), "stripe": 3, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 2, "aero": 1, "rim": 2, "top": 82.2, "acc": 27.7, "grip": 2.20, "price": 11000, "perk": "heavy", "power": 2, "size": 1.08, "len": 1.1, "tall": 1.0, "wide": 0.94, "lights": 1},
	{"name": "عشتار", "body": 0, "color": Color(0.75, 0.55, 0.15), "stripe": 7, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 3, "aero": 1, "rim": 0, "top": 82.8, "acc": 28.0, "grip": 2.22, "price": 12000, "perk": "money", "power": 2, "size": 0.93, "len": 0.97, "tall": 1.09, "wide": 1.0, "lights": 0},
	{"name": "نبوخذنصر", "body": 1, "color": Color(0.01, 0.35, 0.15), "stripe": 0, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 4, "aero": 2, "rim": 3, "top": 83.4, "acc": 28.2, "grip": 2.23, "price": 13000, "perk": "grip", "power": 2, "size": 1.05, "len": 1.06, "tall": 1.09, "wide": 1.0, "lights": 2},
	{"name": "تموز", "body": 5, "color": Color(0.9, 0.05, 0.4), "stripe": 4, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 2, "aero": 1, "rim": 1, "top": 84.0, "acc": 28.4, "grip": 2.24, "price": 14000, "perk": "draft", "power": 2, "size": 0.98, "len": 1.0, "tall": 0.96, "wide": 1.0, "lights": 2},
	{"name": "إيسن", "body": 2, "color": Color(0.95, 0.72, 0.02), "stripe": 8, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 3, "aero": 1, "rim": 4, "top": 84.6, "acc": 28.6, "grip": 2.25, "price": 15000, "perk": "finisher", "power": 2, "size": 0.9, "len": 0.93, "tall": 0.96, "wide": 1.08, "lights": 1},
	{"name": "لارسا", "body": 3, "color": Color(0.5, 0.0, 0.08), "stripe": 2, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 4, "aero": 1, "rim": 2, "top": 85.2, "acc": 28.8, "grip": 2.26, "price": 16500, "perk": "comeback", "power": 2, "size": 1.02, "len": 1.1, "tall": 1.04, "wide": 1.08, "lights": 0},
	{"name": "سيبار", "body": 4, "color": Color(0.72, 0.02, 0.02), "stripe": 6, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 1, "aero": 2, "rim": 0, "top": 85.8, "acc": 29.1, "grip": 2.28, "price": 17500, "perk": "turbo", "power": 2, "size": 0.95, "len": 0.97, "tall": 1.04, "wide": 1.08, "lights": 2},
	{"name": "إشنونا", "body": 0, "color": Color(0.0, 0.55, 0.75), "stripe": 10, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 3, "aero": 1, "rim": 3, "top": 86.4, "acc": 29.3, "grip": 2.29, "price": 19000, "perk": "start", "power": 2, "size": 1.08, "len": 1.06, "tall": 1.0, "wide": 0.94, "lights": 1},
	{"name": "شبعاد", "body": 1, "color": Color(0.1, 0.75, 0.6), "stripe": 3, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 4, "aero": 1, "rim": 1, "top": 87.0, "acc": 29.5, "grip": 2.30, "price": 20000, "perk": "tank", "power": 2, "size": 0.93, "len": 1.0, "tall": 1.0, "wide": 0.94, "lights": 1},
	{"name": "أداب", "body": 5, "color": Color(0.92, 0.3, 0.01), "stripe": 7, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 1, "aero": 1, "rim": 4, "top": 87.6, "acc": 29.7, "grip": 2.31, "price": 21500, "perk": "regen", "power": 2, "size": 1.05, "len": 0.93, "tall": 1.09, "wide": 0.94, "lights": 0},
	{"name": "إنانا", "body": 2, "color": Color(0.02, 0.04, 0.16), "stripe": 0, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 2, "aero": 2, "rim": 2, "top": 88.2, "acc": 29.9, "grip": 2.32, "price": 23000, "perk": "brakes", "power": 2, "size": 0.98, "len": 1.1, "tall": 1.09, "wide": 1.0, "lights": 2},
	{"name": "كالح", "body": 3, "color": Color(0.02, 0.02, 0.025), "stripe": 4, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 4, "aero": 1, "rim": 0, "top": 88.8, "acc": 30.2, "grip": 2.34, "price": 24500, "perk": "bumper", "power": 2, "size": 0.9, "len": 0.97, "tall": 0.96, "wide": 1.0, "lights": 1},
	{"name": "كوديا", "body": 4, "color": Color(0.55, 0.8, 0.02), "stripe": 8, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 1, "aero": 1, "rim": 3, "top": 89.4, "acc": 30.4, "grip": 2.35, "price": 25500, "perk": "heavy", "power": 2, "size": 1.02, "len": 1.06, "tall": 0.96, "wide": 1.0, "lights": 0},
	{"name": "أورنمو", "body": 0, "color": Color(0.02, 0.2, 0.65), "stripe": 1, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 2, "aero": 1, "rim": 1, "top": 90.0, "acc": 30.6, "grip": 2.36, "price": 27000, "perk": "money", "power": 2, "size": 0.95, "len": 1.0, "tall": 1.04, "wide": 1.08, "lights": 0},
	{"name": "سميراميس", "body": 1, "color": Color(0.35, 0.37, 0.4), "stripe": 5, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 3, "aero": 2, "rim": 4, "top": 90.6, "acc": 30.8, "grip": 2.37, "price": 29000, "perk": "grip", "power": 2, "size": 1.08, "len": 0.93, "tall": 1.04, "wide": 1.08, "lights": 2},
	{"name": "شولكي", "body": 5, "color": Color(0.85, 0.86, 0.88), "stripe": 9, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 1, "aero": 1, "rim": 2, "top": 91.2, "acc": 31.0, "grip": 2.38, "price": 30500, "perk": "draft", "power": 2, "size": 0.93, "len": 1.1, "tall": 1.0, "wide": 1.08, "lights": 1},
	{"name": "دلمون", "body": 2, "color": Color(0.3, 0.04, 0.5), "stripe": 3, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 2, "aero": 1, "rim": 0, "top": 91.8, "acc": 31.3, "grip": 2.40, "price": 32000, "perk": "finisher", "power": 2, "size": 1.05, "len": 0.97, "tall": 1.0, "wide": 0.94, "lights": 0},
	{"name": "شمش", "body": 3, "color": Color(0.75, 0.55, 0.15), "stripe": 7, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 5, "aero": 2, "rim": 4, "top": 92.4, "acc": 31.5, "grip": 2.41, "price": 33500, "perk": "comeback", "power": 3, "size": 0.98, "len": 1.06, "tall": 1.09, "wide": 0.94, "lights": 2},
	{"name": "أورنينا", "body": 4, "color": Color(0.01, 0.35, 0.15), "stripe": 0, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 2, "aero": 3, "rim": 2, "top": 93.0, "acc": 31.7, "grip": 2.42, "price": 35000, "perk": "turbo", "power": 3, "size": 0.9, "len": 1.0, "tall": 1.09, "wide": 0.94, "lights": 2},
	{"name": "نابو", "body": 0, "color": Color(0.9, 0.05, 0.4), "stripe": 4, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 4, "aero": 2, "rim": 0, "top": 93.6, "acc": 31.9, "grip": 2.43, "price": 37000, "perk": "start", "power": 3, "size": 1.02, "len": 0.93, "tall": 0.96, "wide": 1.0, "lights": 1},
	{"name": "خورسباد", "body": 1, "color": Color(0.95, 0.72, 0.02), "stripe": 8, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 5, "aero": 2, "rim": 3, "top": 94.2, "acc": 32.1, "grip": 2.44, "price": 38500, "perk": "tank", "power": 3, "size": 0.95, "len": 1.1, "tall": 0.96, "wide": 1.0, "lights": 0},
	{"name": "جلجامش", "body": 5, "color": Color(0.5, 0.0, 0.08), "stripe": 1, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 2, "aero": 2, "rim": 1, "top": 94.8, "acc": 32.4, "grip": 2.46, "price": 40500, "perk": "regen", "power": 3, "size": 1.08, "len": 0.97, "tall": 1.04, "wide": 1.0, "lights": 2},
	{"name": "بابل", "body": 2, "color": Color(0.72, 0.02, 0.02), "stripe": 5, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 3, "aero": 3, "rim": 4, "top": 95.4, "acc": 32.6, "grip": 2.47, "price": 42000, "perk": "brakes", "power": 3, "size": 0.93, "len": 1.06, "tall": 1.04, "wide": 1.08, "lights": 1},
	{"name": "نينوى", "body": 3, "color": Color(0.0, 0.55, 0.75), "stripe": 9, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 5, "aero": 2, "rim": 2, "top": 96.0, "acc": 32.8, "grip": 2.48, "price": 44000, "perk": "bumper", "power": 3, "size": 1.05, "len": 1.0, "tall": 1.0, "wide": 1.08, "lights": 1},
	{"name": "آشور", "body": 4, "color": Color(0.1, 0.75, 0.6), "stripe": 2, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 2, "aero": 2, "rim": 0, "top": 96.6, "acc": 33.0, "grip": 2.49, "price": 46000, "perk": "heavy", "power": 3, "size": 0.98, "len": 0.93, "tall": 1.0, "wide": 1.08, "lights": 0},
	{"name": "نمرود", "body": 0, "color": Color(0.92, 0.3, 0.01), "stripe": 6, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 3, "aero": 2, "rim": 3, "top": 97.2, "acc": 33.2, "grip": 2.50, "price": 48000, "perk": "money", "power": 3, "size": 0.9, "len": 1.1, "tall": 1.09, "wide": 0.94, "lights": 2},
	{"name": "نرجال", "body": 1, "color": Color(0.02, 0.04, 0.16), "stripe": 10, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 4, "aero": 3, "rim": 1, "top": 97.8, "acc": 33.5, "grip": 2.52, "price": 50000, "perk": "grip", "power": 3, "size": 1.02, "len": 0.97, "tall": 1.09, "wide": 0.94, "lights": 1},
	{"name": "شلمنصر", "body": 5, "color": Color(0.02, 0.02, 0.025), "stripe": 4, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 2, "aero": 2, "rim": 4, "top": 98.4, "acc": 33.7, "grip": 2.53, "price": 52000, "perk": "draft", "power": 3, "size": 0.95, "len": 1.06, "tall": 0.96, "wide": 0.94, "lights": 0},
	{"name": "سنحاريب", "body": 2, "color": Color(0.55, 0.8, 0.02), "stripe": 8, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 3, "aero": 2, "rim": 2, "top": 99.0, "acc": 33.9, "grip": 2.54, "price": 54000, "perk": "finisher", "power": 3, "size": 1.08, "len": 1.0, "tall": 0.96, "wide": 1.0, "lights": 0},
	{"name": "أسرحدون", "body": 3, "color": Color(0.02, 0.2, 0.65), "stripe": 1, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 4, "aero": 2, "rim": 0, "top": 99.6, "acc": 34.1, "grip": 2.55, "price": 56000, "perk": "comeback", "power": 3, "size": 0.93, "len": 0.93, "tall": 1.04, "wide": 1.0, "lights": 2},
	{"name": "آشوربانيبال", "body": 4, "color": Color(0.35, 0.37, 0.4), "stripe": 5, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 5, "aero": 3, "rim": 3, "top": 100.2, "acc": 34.3, "grip": 2.56, "price": 58000, "perk": "turbo", "power": 3, "size": 1.05, "len": 1.1, "tall": 1.04, "wide": 1.0, "lights": 1},
	{"name": "أنكيدو", "body": 0, "color": Color(0.85, 0.86, 0.88), "stripe": 9, "stripe_color": Color(0.02, 0.02, 0.02), "wing": 3, "aero": 2, "rim": 1, "top": 100.8, "acc": 34.6, "grip": 2.58, "price": 60000, "perk": "start", "power": 3, "size": 0.98, "len": 0.97, "tall": 1.0, "wide": 1.08, "lights": 0},
	{"name": "أوتنابشتم", "body": 1, "color": Color(0.3, 0.04, 0.5), "stripe": 2, "stripe_color": Color(0.9, 0.9, 0.9), "wing": 4, "aero": 2, "rim": 4, "top": 101.4, "acc": 34.8, "grip": 2.59, "price": 62000, "perk": "tank", "power": 3, "size": 0.9, "len": 1.06, "tall": 1.0, "wide": 1.08, "lights": 2},
]

static func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func _box(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b

static func _capsule(r: float, h: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	return c

static func _cyl(r: float, h: float, seg := 28) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = h
	c.radial_segments = seg
	return c

static func _bounds(n: Node, xf: Transform3D, box: Array) -> void:
	if n is Node3D:
		xf = xf * n.transform
	if n is MeshInstance3D and n.mesh:
		var b: AABB = xf * n.mesh.get_aabb()
		box[0] = b if box[0] == null else box[0].merge(b)
	for c in n.get_children():
		_bounds(c, xf, box)

static func _center(root: Node, n: Node3D) -> Vector3:
	var xf := Transform3D()
	var p := n.get_parent()
	while p != root:
		xf = p.transform * xf
		p = p.get_parent()
	var box := [null]
	_bounds(n, xf, box)
	return box[0].get_center()

static func _relative(root: Node, n: Node) -> Transform3D:
	var xf := Transform3D()
	while n != root:
		if n is Node3D:
			xf = n.transform * xf
		n = n.get_parent()
	return xf

const BODIES := 6
static var _scenes := {}

# الهياكل مخبوزة مسبقاً: البناء على الهاتف مجرد نسخ وتلوين، بلا حساب للرؤوس
static func scene(body: int, detailed: bool) -> PackedScene:
	var path := "res://models/shapes/s%d_%s.scn" % [body, "hi" if detailed else "lo"]
	if not _scenes.has(path):
		_scenes[path] = load(path)
	return _scenes[path]

static func tier(idx: int) -> int: # 1 شوارع، 2 سباق، 3 خارقة
	return 1 if idx < 17 else (2 if idx < 34 else 3)

static func build(idx: int, detailed := false) -> Node3D:
	var d: Dictionary = CARS[idx].duplicate()
	if detailed: # لون اللاعب المختار يخص سيارته
		d.color = GameData.color(idx)
	var car: Node3D = scene(d.body, detailed).instantiate()
	_apply(car, d)
	var wheels := []
	var rims := [null, Color(0.85, 0.62, 0.15), Color(0.05, 0.05, 0.055), Color(0.7, 0.02, 0.02), Color(0.85, 0.87, 0.9)]
	for i in 4:
		var spin: Node3D = car.get_node("Pivot%d/Spin" % i)
		wheels.append(spin)
		if rims[d.rim] != null:
			_paint_rims(spin, Mats.make(rims[d.rim], 0.25, 1.0))
	car.set_meta("wheels", wheels)
	# الهيكل وحده يتمدد (العجلات تبقى دائرية)، ثم يُضبط الحجم الكلي
	var body := Node3D.new()
	for c in car.get_children():
		if not String(c.name).begins_with("Pivot"):
			car.remove_child(c)
			c.owner = null
			body.add_child(c)
	car.add_child(body)
	_kit(car, body, d, car.get_meta("info"), car.get_meta("shape"))
	body.scale = Vector3(d.wide, d.tall, d.len)
	for i in 4:
		var pivot: Node3D = car.get_node("Pivot%d" % i)
		pivot.position.x *= d.wide
		pivot.position.z *= d.len
	var exhaust: Vector2 = car.get_meta("exhaust")
	car.set_meta("exhaust", Vector2(exhaust.x * d.len, exhaust.y * d.tall))
	car.scale = Vector3.ONE * d.size
	return car

static func _paint_rims(n: Node, mat: Material) -> void:
	if n is MeshInstance3D and n.mesh:
		for i in n.mesh.get_surface_count():
			var m: BaseMaterial3D = n.mesh.surface_get_material(i)
			if m and not "tire" in m.resource_name.to_lower() and m.albedo_color.v > 0.25:
				n.set_surface_override_material(i, mat)
	for c in n.get_children():
		_paint_rims(c, mat)

# عدّة السباق: أضواء خلفية، لوحتان، جناح، مشتت أمامي وخلفي، عتبات، وفتحة غطاء المحرك
static func _kit(root: Node3D, car: Node3D, d: Dictionary, info: Dictionary, s: Dictionary) -> void:
	var ride := BodyKit.g(s, "ride")
	var carbon := Mats.carbon()
	var paint := Mats.paint(d.color, d.stripe, d.stripe_color)
	var rear: float = info.rear if info.rear < -1.0 else info.get("rear", -2.3)
	if rear > -1.0:
		rear = -2.3
	var lamp_y: float = info.lamp_y
	var red: Material = Mats.make(Color(0.75, 0.005, 0.005), 0.25, 0.0, 0.8).duplicate()
	for side in [-1.0, 1.0]:
		var x: float = side * 0.6 * BodyKit.g(s, "sx", 1.0)
		var turn := Vector3(0, -side * 0.12, PI / 2)
		_part(car, _capsule(0.055, 0.52), Mats.glass(), Vector3(x, lamp_y, rear + 0.04), turn)
		_part(car, _capsule(0.022, 0.44), red, Vector3(x, lamp_y + 0.012, rear - 0.008), turn)
		_part(car, _capsule(0.011, 0.2), Mats.make(Color(1.0, 0.5, 0.05), 0.2, 0.0, 0.7), Vector3(x + side * 0.08, lamp_y - 0.028, rear - 0.006), turn)
	root.set_meta("tail", Vector3(0.6 * BodyKit.g(s, "sx", 1.0) * d.wide, lamp_y * d.tall, (rear - 0.07) * d.len))
	root.set_meta("brake_mat", red)
	root.set_meta("exhaust", Vector2(rear, 0.4 + ride))
	for side in [-1.0, 1.0]:
		var edge: Array = info.front_edge if side > 0.0 else info.rear_edge
		var low: float = edge[0] if edge[0] != 0.0 else edge[1]
		var high: float = edge[1] if edge[1] != 0.0 else edge[0]
		if low == 0.0:
			low = info.front if side > 0.0 else info.rear
			high = low
		var y: float = (0.45 if side > 0.0 else 0.62) + ride
		Plate.add(car, Vector3(0, y, (low + high) * 0.5 + side * 0.008), side, clampf(atan2((high - low) * side, 0.12), -0.6, 0.6))
	var deck: float = info.deck if info.deck > 0.5 else 1.1
	var z := rear + 0.3
	match d.wing:
		1: # شفة خلفية
			_part(car, _box(Vector3(1.55, 0.04, 0.18)), paint, Vector3(0, deck + 0.05, z - 0.08), Vector3(0.25, 0, 0))
		2: # ذيل البطة
			_part(car, _box(Vector3(1.62, 0.05, 0.3)), carbon, Vector3(0, deck + 0.07, z - 0.08), Vector3(0.45, 0, 0))
		3, 4, 5: # أجنحة سباق: عال، مزدوج، وعريض
			var wide := 2.05 if d.wing == 5 else 1.8
			var high := 0.4 if d.wing == 5 else 0.3
			for level in (2 if d.wing == 4 else 1):
				_part(car, _box(Vector3(wide, 0.035, 0.32)), carbon if d.wing != 5 else paint, Vector3(0, deck + high - level * 0.13, z + level * 0.06), Vector3(-0.12, 0, 0))
			for x in [-wide / 2, wide / 2]:
				_part(car, _box(Vector3(0.025, 0.14, 0.34)), paint, Vector3(x, deck + high - 0.02, z))
			for x in [-0.5, 0.5]:
				_part(car, _box(Vector3(0.05, high + 0.06, 0.1)), carbon, Vector3(x, deck + high / 2 - 0.02, z + 0.04))

static func _apply(n: Node, d: Dictionary) -> void:
	if n is MeshInstance3D and n.mesh:
		for i in n.mesh.get_surface_count():
			var mat: Material = n.mesh.surface_get_material(i)
			if not mat:
				continue
			var key := mat.resource_name
			if key.begins_with("Paint 1"):
				n.set_surface_override_material(i, Mats.paint(d.color, d.stripe, d.stripe_color))
			elif key.begins_with("Paint 2"):
				n.set_surface_override_material(i, Mats.paint(d.color.darkened(0.75)))
			elif key == "Glass":
				n.set_surface_override_material(i, _glass())
			elif key == "License":
				n.set_surface_override_material(i, Mats.carbon())
			elif key == "Headlight":
				n.set_surface_override_material(i, Mats.make([Color(1.0, 0.96, 0.9), Color(1.0, 0.75, 0.2), Color(0.5, 0.75, 1.0)][d.lights], 0.05, 0.0, 2.2))
			elif key == "Brakelight" or key == "Signallight":
				n.set_surface_override_material(i, Mats.glass()) # الأضواء العلوية مطفأة
	for c in n.get_children():
		_apply(c, d)

static var _glass_mat: StandardMaterial3D
static func _glass() -> StandardMaterial3D:
	if not _glass_mat:
		_glass_mat = Mats.glass().duplicate()
		_glass_mat.albedo_color = Color(0.02, 0.03, 0.05, 0.94)
		_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_glass_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
	return _glass_mat
