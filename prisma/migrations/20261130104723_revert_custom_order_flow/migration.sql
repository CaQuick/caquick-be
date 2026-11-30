-- 커스텀·주문 흐름(20261118150004~20261118203227)을 되돌린다. 적용 뒤 스키마는 20261102144339 직후와 같다.
-- 되살리는 컬럼은 AFTER로 원래 자리에 둔다.

-- 템플릿 활성 토글 복원: 커스텀 방식을 지우기 전에 슬롯형 상품의 템플릿만 활성으로 둔다
-- AlterTable
ALTER TABLE `product_custom_template` ADD COLUMN `is_active` BOOLEAN NOT NULL DEFAULT true AFTER `base_image_url`,
    DROP COLUMN `free_edit_enabled`,
    DROP COLUMN `revision`;

-- backfill
UPDATE `product_custom_template` t JOIN `product` p ON p.`id` = t.`product_id` SET t.`is_active` = (p.`custom_mode` = 'SLOT');
-- end backfill

-- DropForeignKey
ALTER TABLE `deposit_record` DROP FOREIGN KEY `deposit_record_order_id_fkey`;

-- DropForeignKey
ALTER TABLE `order` DROP FOREIGN KEY `order_settlement_id_fkey`;

-- DropForeignKey
ALTER TABLE `order_item_custom_design` DROP FOREIGN KEY `order_item_custom_design_order_item_id_fkey`;

-- DropForeignKey
ALTER TABLE `order_item_custom_image` DROP FOREIGN KEY `order_item_custom_image_order_item_id_fkey`;

-- DropForeignKey
ALTER TABLE `order_pickup_change` DROP FOREIGN KEY `order_pickup_change_order_id_fkey`;

-- DropForeignKey
ALTER TABLE `payment` DROP FOREIGN KEY `payment_order_id_fkey`;

-- DropForeignKey
ALTER TABLE `refund` DROP FOREIGN KEY `refund_deposit_record_id_fkey`;

-- DropForeignKey
ALTER TABLE `refund` DROP FOREIGN KEY `refund_order_id_fkey`;

-- DropForeignKey
ALTER TABLE `settlement` DROP FOREIGN KEY `settlement_store_id_fkey`;

-- DropForeignKey
ALTER TABLE `store_settlement_account` DROP FOREIGN KEY `store_settlement_account_store_id_fkey`;

-- AlterTable
ALTER TABLE `audit_log` MODIFY `target_type` ENUM('STORE', 'PRODUCT', 'ORDER', 'CONVERSATION', 'CHANGE_PASSWORD', 'ACCOUNT', 'BANNER', 'CATEGORY', 'TAG', 'REGION', 'REVIEW', 'REVIEW_COMMENT', 'REVIEW_REPORT', 'NOTIFICATION', 'SEARCH_KEYWORD_CHIP') NOT NULL;

-- AlterTable
ALTER TABLE `notification` MODIFY `event` ENUM('REVIEW_LIKED', 'ORDER_CONFIRMED', 'ORDER_MADE', 'ORDER_PICKED_UP', 'ORDER_CANCELED') NULL;

-- AlterTable
ALTER TABLE `order` DROP INDEX `idx_order_account_status`,
    DROP INDEX `idx_order_settlement`,
    DROP INDEX `idx_order_status_confirm_deadline`,
    DROP INDEX `idx_order_status_pickup`,
    DROP COLUMN `commission_amount`,
    DROP COLUMN `commission_rate_bps`,
    DROP COLUMN `confirm_deadline_at`,
    DROP COLUMN `confirm_reminder_sent_at`,
    DROP COLUMN `idempotency_input_hash`,
    DROP COLUMN `no_show_at`,
    DROP COLUMN `request_note`,
    DROP COLUMN `settlement_base_amount`,
    DROP COLUMN `settlement_finalized_at`,
    DROP COLUMN `settlement_id`,
    MODIFY `status` ENUM('SUBMITTED', 'CONFIRMED', 'MADE', 'PICKED_UP', 'CANCELED') NOT NULL DEFAULT 'SUBMITTED';

-- AlterTable
ALTER TABLE `order_item` DROP COLUMN `custom_base_image_url_snapshot`,
    DROP COLUMN `custom_mode_snapshot`,
    DROP COLUMN `custom_preview_image_url`;

-- AlterTable
ALTER TABLE `order_item_custom_free_edit` DROP COLUMN `height`,
    DROP COLUMN `pos_x`,
    DROP COLUMN `pos_y`,
    DROP COLUMN `width`,
    ADD COLUMN `crop_image_url` VARCHAR(2048) NOT NULL AFTER `order_item_id`;

-- AlterTable
ALTER TABLE `order_item_custom_text` DROP COLUMN `height`,
    DROP COLUMN `label_snapshot`,
    DROP COLUMN `pos_x`,
    DROP COLUMN `pos_y`,
    DROP COLUMN `text_align`,
    DROP COLUMN `text_color`,
    DROP COLUMN `token_id`,
    DROP COLUMN `width`,
    MODIFY `value_text` VARCHAR(200) NOT NULL;

-- AlterTable
ALTER TABLE `order_status_history` DROP COLUMN `actor_account_id`,
    DROP COLUMN `actor_type`,
    DROP COLUMN `cancel_fault`,
    DROP COLUMN `cancel_reason`,
    DROP COLUMN `refund_amount`,
    MODIFY `from_status` ENUM('SUBMITTED', 'CONFIRMED', 'MADE', 'PICKED_UP', 'CANCELED') NULL,
    MODIFY `to_status` ENUM('SUBMITTED', 'CONFIRMED', 'MADE', 'PICKED_UP', 'CANCELED') NOT NULL;

-- AlterTable
ALTER TABLE `product` ADD COLUMN `base_design_image_url` VARCHAR(2048) NULL AFTER `currency`,
    DROP COLUMN `custom_mode`;

-- AlterTable
ALTER TABLE `product_custom_text_token` DROP COLUMN `label`,
    DROP COLUMN `text_align`,
    DROP COLUMN `text_color`,
    MODIFY `max_length` SMALLINT UNSIGNED NOT NULL DEFAULT 30,
    MODIFY `pos_x` INTEGER NULL,
    MODIFY `pos_y` INTEGER NULL,
    MODIFY `width` INTEGER NULL,
    MODIFY `height` INTEGER NULL;

-- AlterTable
ALTER TABLE `product_option_group` ADD COLUMN `option_requires_description` BOOLEAN NOT NULL DEFAULT false AFTER `max_select`,
    ADD COLUMN `option_requires_image` BOOLEAN NOT NULL DEFAULT false AFTER `option_requires_description`;

-- AlterTable
ALTER TABLE `product_option_item` DROP COLUMN `three_d_key`;

-- AlterTable
ALTER TABLE `store_conversation_message` DROP COLUMN `image_url`,
    DROP COLUMN `order_card_order_id`,
    DROP COLUMN `order_card_order_number`,
    DROP COLUMN `order_card_pickup_at`,
    DROP COLUMN `order_card_product_name`,
    DROP COLUMN `order_card_thumbnail_url`,
    MODIFY `body_format` ENUM('TEXT', 'HTML') NOT NULL DEFAULT 'TEXT';

-- DropTable
DROP TABLE `deposit_record`;

-- DropTable
DROP TABLE `order_custom_upload`;

-- DropTable
DROP TABLE `order_item_custom_design`;

-- DropTable
DROP TABLE `order_item_custom_image`;

-- DropTable
DROP TABLE `order_pickup_change`;

-- DropTable
DROP TABLE `payment`;

-- DropTable
DROP TABLE `payment_setting`;

-- DropTable
DROP TABLE `refund`;

-- DropTable
DROP TABLE `settlement`;

-- DropTable
DROP TABLE `store_settlement_account`;
