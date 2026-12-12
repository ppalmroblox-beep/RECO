# RECO — แอป iOS (RECO Boost)

แอป iOS ของ **RECO Boost** · © 2026 RECO STUDIO · https://x-reco.xyz

ตัวแอปเป็นแอปเนทีฟ (SwiftUI) ที่เปิดหน้า `https://x-reco.xyz/boost` แบบเต็มจอ มีหน้าโหลด, หน้าไม่มีเน็ต, ดึงลงเพื่อรีเฟรช
และส่ง **รหัสเครื่อง (HWID) ที่คงที่** ให้ระบบคีย์ 1 คีย์ 1 เครื่อง ลิงก์ Happ จะเปิดแอป Happ ให้อัตโนมัติ

ไม่ต้องมี Mac — ให้ GitHub บิลด์ไฟล์ `.ipa` ให้ฟรี แล้วเอาไปลงด้วย GBox

---

## ขั้นที่ 1 — อัปโหลดขึ้น GitHub (ทำบนคอมพิวเตอร์)

1. สมัคร/ล็อกอิน https://github.com
2. กด **New repository** ตั้งชื่อ เช่น `reco-ios` เลือก **Public** (ใช้เครื่องบิลด์ Mac ได้ฟรีไม่จำกัด) แล้วกด **Create repository**
3. ในหน้า repo กด **uploading an existing file**
4. แตกไฟล์ `RECO-iOS-App.zip` แล้วลาก **ทุกอย่างข้างใน** (โฟลเดอร์ `RECO`, `.github`, ไฟล์ `project.yml`, `README.md`, `.gitignore`) วางลงหน้าเว็บ
   - ถ้าโฟลเดอร์ `.github` ไม่ขึ้น (เพราะเป็นโฟลเดอร์ซ่อน) ให้กด **Add file > Create new file** แล้วพิมพ์ชื่อ
     `.github/workflows/build-ipa.yml` จากนั้นคัดลอกเนื้อหาจากไฟล์นั้นมาวาง
5. กด **Commit changes**

## ขั้นที่ 2 — บิลด์ไฟล์ .ipa

1. ไปแท็บ **Actions** ของ repo
2. เลือก **Build RECO .ipa** แล้วกด **Run workflow** (หรือรอ มันจะรันเองหลังอัปโหลด)
3. รอประมาณ 5-10 นาที จนขึ้นเครื่องหมายถูกสีเขียว
4. ดาวน์โหลด `RECO.ipa` ได้ 2 ที่
   - แท็บ **Releases** ด้านขวาของหน้า repo (สะดวกสุด เปิดจาก iPhone ได้เลย)
   - หรือในหน้ารันของ Actions ส่วน **Artifacts**

## ขั้นที่ 3 — ติดตั้งด้วย GBox

1. บน iPhone เปิดหน้า **Releases** ของ repo แล้วกดลิงก์ `RECO.ipa` เพื่อดาวน์โหลด
2. แชร์/เปิดไฟล์ด้วย **GBox** แล้วกดติดตั้ง
3. เปิดแอป **RECO** ใส่คีย์ แล้วใช้งานได้เลย

---

## ปรับแต่ง

| ต้องการ | แก้ที่ |
|---|---|
| เปลี่ยนโดเมน/หน้าที่แอปเปิด | `RECO/RECOApp.swift` → `startURL` และ `allowedHosts` |
| เปลี่ยนชื่อแอปบนหน้าจอ | `project.yml` → `CFBundleDisplayName` |
| เปลี่ยนไอคอน | แทนที่ `RECO/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png` (1024×1024, ห้ามโปร่งใส) |
| เปลี่ยน Bundle ID | `project.yml` → `PRODUCT_BUNDLE_IDENTIFIER` |
| ออกเวอร์ชันใหม่ | `project.yml` → `MARKETING_VERSION` แล้วรัน Actions ใหม่ |

หน้าตา/ระบบส่วนใหญ่อยู่บนเว็บ (`/boost`) แก้บนเว็บแล้วแอปเปลี่ยนตามทันที ไม่ต้องบิลด์ใหม่

## หมายเหตุ

- ไฟล์ `.ipa` ที่ได้เป็นแบบ **ยังไม่เซ็น** ต้องติดตั้งผ่านเครื่องมือที่เซ็นให้ เช่น GBox
- การเชื่อมต่อจริงทำผ่านแอป **Happ** (แอปนี้ช่วยนำเข้าโหนดให้) ตัวแอป RECO เองไม่ได้เป็น VPN
- แอปส่ง HWID ที่เก็บใน Keychain ทำให้รหัสเครื่องคงที่แม้ปิดเปิดแอปใหม่

---
Powered by **RECO STUDIO** · x-reco.xyz
