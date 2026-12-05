-- =====================================================================
-- db_changes.sql  — ตาราง/คอลัมน์ที่ต้องเพิ่มเพื่อให้ได้คะแนนครบ
-- วิธีใช้ (เลือกอย่างใดอย่างหนึ่ง):
--   ก) เปิด HeidiSQL / DBeaver / phpMyAdmin (พอร์ต 8080) → เลือกฐานข้อมูล skills_db → วางทั้งไฟล์นี้แล้วกด Execute
--   ข) วางต่อท้ายไฟล์ schema.sql แล้วสร้างฐานข้อมูลใหม่ (docker compose down -v แล้ว up ใหม่)
-- =====================================================================

-- 5.2.1 บังคับเปลี่ยนรหัสผ่านครั้งแรก
ALTER TABLE users
  ADD COLUMN must_change_password TINYINT(1) NOT NULL DEFAULT 0;

-- 5.1.9 บทบาทกรรมการ (ประธาน / กรรมการร่วม)
ALTER TABLE assignments
  ADD COLUMN committee_role ENUM('chair','member') NOT NULL DEFAULT 'member';

-- 5.1.3 / 5.1.4 หลักฐานที่ใช้แนบ + คำอธิบายสเกลคะแนน 1-4 (ค่าเริ่มต้นตรงตามเกณฑ์)
ALTER TABLE indicators
  ADD COLUMN evidence_note VARCHAR(255) NULL,
  ADD COLUMN level1_desc VARCHAR(255) NULL DEFAULT 'ปฏิบัติได้ต่ำกว่าระดับการปฏิบัติที่คาดหวังมาก',
  ADD COLUMN level2_desc VARCHAR(255) NULL DEFAULT 'ปฏิบัติได้ต่ำกว่าระดับการปฏิบัติที่คาดหวัง',
  ADD COLUMN level3_desc VARCHAR(255) NULL DEFAULT 'ปฏิบัติได้ตามระดับการปฏิบัติที่คาดหวัง',
  ADD COLUMN level4_desc VARCHAR(255) NULL DEFAULT 'ปฏิบัติได้สูงกว่าระดับการปฏิบัติที่คาดหวัง';

-- ให้ upsert (บันทึกซ้ำได้ ไม่เกิดแถวซ้ำ) ใน evaluation_results ทำงานได้
ALTER TABLE evaluation_results
  ADD UNIQUE KEY uniq_result (period_id, evaluatee_id, evaluator_id, indicator_id);

-- 5.2.5 / 5.2.6 ผู้รับการประเมินประเมินตนเอง
CREATE TABLE self_assessments (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  period_id BIGINT UNSIGNED NOT NULL,
  evaluatee_id BIGINT UNSIGNED NOT NULL,
  indicator_id BIGINT UNSIGNED NOT NULL,
  score DECIMAL(5,2) NULL,
  value_yes_no TINYINT(1) NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_self (period_id, evaluatee_id, indicator_id),
  CONSTRAINT fk_self_period FOREIGN KEY (period_id)    REFERENCES evaluation_periods(id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_self_evale  FOREIGN KEY (evaluatee_id) REFERENCES users(id)              ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_self_ind    FOREIGN KEY (indicator_id) REFERENCES indicators(id)         ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 5.3.5 / 5.3.7 / 5.3.10 ความเห็นสรุป + ลายเซ็น + สถานะส่งผล ของกรรมการแต่ละคน
CREATE TABLE evaluation_summaries (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  period_id BIGINT UNSIGNED NOT NULL,
  evaluatee_id BIGINT UNSIGNED NOT NULL,
  evaluator_id BIGINT UNSIGNED NOT NULL,
  comment TEXT NULL,
  signature MEDIUMTEXT NULL,
  status ENUM('draft','submitted') NOT NULL DEFAULT 'draft',
  submitted_at TIMESTAMP NULL,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_summary (period_id, evaluatee_id, evaluator_id),
  CONSTRAINT fk_sum_period FOREIGN KEY (period_id)    REFERENCES evaluation_periods(id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_sum_evale  FOREIGN KEY (evaluatee_id) REFERENCES users(id)              ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_sum_evalr  FOREIGN KEY (evaluator_id) REFERENCES users(id)              ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;