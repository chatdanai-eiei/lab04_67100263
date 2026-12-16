# Lab L4 · ออกแบบ Navigation ตาม Requirement

ชื่อ-นามสกุล: ฉัตรดนัย ณะเสน  
รหัสนักศึกษา: 67100263  
รายวิชา: COE67-332  
GitHub Repository: https://github.com/chatdanai-eiei/lab04_67100263

## 1. ตาราง Story → Screen → Route

| Story | Screen | Route / Data |
|---|---|---|
| S1: See my task list | HomeScreen | เป็นหน้าจอเริ่มต้น แสดงรายการ Task และสถานะ Open หรือ Done |
| S2: Add a task | AddScreen | push(AddScreen()) ไม่ส่งข้อมูลเข้า และ pop(Task(t)) ส่ง Task ใหม่กลับ |
| S3: Open a task, mark it done | DetailScreen | push(DetailScreen(task: t)) ส่ง Task ผ่าน constructor และ pop(true) ส่งผลลัพธ์กลับ |
| S4: Going back never loses my list | AddScreen / DetailScreen | pop(null) กลับหน้า Home โดยรายการและสถานะเดิมไม่เปลี่ยนแปลง |

## 2. คำถามและคำตอบ

### Q1 · Story สู่โค้ด

คำถาม: แต่ละหน้าจอและลูกศรตอบ story ข้อไหน? เลือกลูกศรหนึ่งเส้นบนแผนผัง แล้วชี้บรรทัด push/pop ที่ตรงกันในโค้ดของคุณ

คำตอบ:

HomeScreen ตอบ S1 โดยเป็นหน้าจอเริ่มต้นสำหรับแสดงรายการงาน ส่วน AddScreen ตอบ S2 สำหรับเพิ่มงานใหม่ และ DetailScreen ตอบ S3 สำหรับเปิดรายละเอียดและเปลี่ยนสถานะงานเป็น Done โดย S4 คือการกดย้อนกลับโดยไม่ทำให้รายการงานเดิมสูญหาย

ตัวอย่างลูกศร S2 จาก Home ไป Add ตรงกับคำสั่ง `await Navigator.push<Task>(...)` ในฟังก์ชัน `_openAdd()` ของไฟล์ home_screen.dart และลูกศรจาก Add กลับ Home ตรงกับคำสั่ง `Navigator.pop(context, Task(t));` ในไฟล์ add_screen.dart ซึ่งเป็นการส่ง Task ใหม่กลับมาเพิ่มในรายการของ HomeScreen

### Q2 · การไหลของข้อมูล

คำถาม: ทำไม Detail รับ Task ทาง constructor และ Home await ผลลัพธ์ แทนที่หน้าจออื่นจะแก้ลิสต์ของ Home เอง? ถ้าผู้ใช้กด back ค่าที่ได้คืออะไร และโค้ดคุณรับมืออย่างไร?

คำตอบ:

DetailScreen รับ Task ผ่าน constructor เพื่อให้ทราบว่ากำลังแสดงรายละเอียดของงานใด ส่วน HomeScreen ใช้ await เพื่อรอรับผลลัพธ์จากหน้าจออื่น และเป็นผู้จัดการรายการงานผ่าน setState ด้วยตัวเอง ทำให้สามารถควบคุมการเปลี่ยนแปลงข้อมูลได้ง่ายและลดการพึ่งพากันระหว่างหน้าจอ

เมื่อผู้ใช้กด Back โดยไม่ส่งผลลัพธ์จะได้รับค่า null โดยฟังก์ชัน `_openAdd()` ตรวจสอบ `if (!mounted || task == null)` และฟังก์ชัน `_openDetail()` ตรวจสอบ `if (!mounted || done != true)` ก่อนเปลี่ยนแปลงข้อมูล ทำให้รายการและสถานะของงานเดิมไม่เปลี่ยนแปลง

### Q3 · Lifecycle

คำถาม: log ของคุณแสดงลำดับอะไร (วาง log จริง) เพราะอะไร และแอปจริงควรบันทึกอะไรใน onPause?

คำตอบ:

จากการทดสอบจริงบน Android Emulator พบว่า Lifecycle ทำงานตามลำดับ initState → paused → dispose โดย initState ทำงานเมื่อเปิดหน้า Detail ส่วน paused ทำงานเมื่อกดปุ่ม Home ของ Android เพื่อให้แอปเข้าสู่เบื้องหลัง และ dispose ทำงานเมื่อกลับเข้าแอปแล้วกด Back ออกจากหน้า Detail

ในแอปจริงควรใช้ onPause สำหรับบันทึกรายการ Task สถานะของงาน และข้อมูลสำคัญของผู้ใช้ลงในพื้นที่จัดเก็บถาวร เช่น ฐานข้อมูลภายในเครื่อง เพื่อช่วยลดโอกาสที่ข้อมูลจะสูญหายเมื่อออกจากแอป

Lifecycle Log จากการทดสอบจริง:

    I/flutter (5928): Detail: initState
    I/flutter (5928): App: paused
    I/flutter (5928): Detail: dispose

## 3. ตารางทดสอบ

| กรณี | การกระทำ | ผลที่คาดหวัง | ผลจริง |
|---|---|---|---|
| ปกติ (Normal) | กด + พิมพ์ Lab report แล้วกด Enter | เพิ่มรายการ Lab report สถานะ Open | PASS — Widget Test ยืนยันว่าเพิ่มรายการใหม่และแสดงสถานะ Open ได้ |
| ขอบเขต (Boundary) | กด + พิมพ์เฉพาะช่องว่าง แล้วกด Enter | อยู่หน้า Add และไม่เพิ่มรายการใหม่ | PASS — Widget Test ยืนยันว่าไม่เพิ่มข้อความว่างและยังอยู่หน้า Add |
| ล้มเหลว (Failure) | กด + แล้วกด Back โดยไม่พิมพ์ข้อความ | กลับหน้า Home รายการไม่เปลี่ยนแปลง และแอปไม่ crash | PASS — Widget Test ยืนยันว่ารายการเดิมไม่สูญหายและไม่เกิด Exception |
| ปกติ (Normal) | แตะรายการงาน แล้วกด Mark done | งานที่เลือกเปลี่ยนสถานะจาก Open เป็น Done | PASS — Widget Test ยืนยันว่าเปลี่ยนสถานะเป็น Done ได้ |
| Lifecycle | เปิด Detail กด Home ของ Android เปิดแอปอีกครั้ง แล้วกด Back | แสดง initState → paused → dispose | PASS — Log จริงบน Android Emulator แสดงครบทั้ง 3 ข้อความตามลำดับ |

## 4. Lifecycle Log

อุปกรณ์ที่ใช้ทดสอบ: Android Emulator Pixel 5 API 35

ขั้นตอนการทดสอบ:

1. เปิดแอป Lab L4
2. แตะรายการ Task เพื่อเข้าสู่หน้า Detail
3. กดปุ่ม Home ของ Android เพื่อให้แอปเข้าสู่เบื้องหลัง
4. เปิดแอปกลับมาอีกครั้ง
5. กด Back เพื่อกลับหน้า Home
6. ตรวจสอบ Lifecycle Log ใน Terminal

ผลการทดสอบจริง:

    I/flutter (5928): Detail: initState
    I/flutter (5928): App: paused
    I/flutter (5928): Detail: dispose

สรุปผล: PASS — Lifecycle ทำงานตามลำดับที่กำหนด

## 5. ผลการทดสอบเพิ่มเติม

### Flutter Analyze

คำสั่ง: `flutter analyze`

ผลการตรวจสอบ: พบข้อความระดับ Info จำนวน 5 รายการ เกี่ยวกับ deprecated_member_use ของ package:flutter/material.dart ไม่พบข้อผิดพลาดระดับ Error จากผลที่แสดง

### Flutter Widget Test

คำสั่ง: `flutter test`

| ลำดับ | รายการทดสอบ | ผลการทดสอบ |
|---|---|---|
| 1 | Home แสดงรายการเริ่มต้น | PASS |
| 2 | เพิ่ม Task ใหม่ | PASS |
| 3 | ป้องกันการเพิ่มข้อความว่าง | PASS |
| 4 | Back จากหน้า Add โดยรายการไม่สูญหาย | PASS |
| 5 | เปลี่ยนสถานะ Task เป็น Done | PASS |
| 6 | Back จากหน้า Detail โดยสถานะไม่เปลี่ยนแปลง | PASS |
| 7 | ตรวจสอบลำดับ Lifecycle | PASS |

ผลลัพธ์จาก Terminal:

    00:07 +7: All tests passed!

สรุปผลการทดสอบ: ผ่านทั้งหมด 7 จาก 7 กรณี คิดเป็น 100%

## 6. การใช้ AI

เครื่องมือที่ใช้: ChatGPT

ใช้ AI เพื่อช่วยอธิบาย Requirement ของแล็บ ช่วยเขียนและจัดโครงสร้างโค้ด Flutter ทั้ง 3 หน้าจอ การสร้าง Task Model การส่งข้อมูลด้วย Navigator.push และ Navigator.pop การจัดการ Lifecycle การเขียน Widget Test การวางแผน Navigation Map 


## 7. GitHub Repository

https://github.com/chatdanai-eiei/lab04_67100263