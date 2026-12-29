# Project Structure

- 📁 **app**
  - 📄 `app/app.dart`
      <details>
        <summary>Imports</summary>

        - `../core/utils/app_colors.dart`
        - `package:flutter/material.dart`
        - `router.dart`
      </details>

  - 📄 `app/dependencies.dart`
      <details>
        <summary>Imports</summary>

        - `../core/services/auth_service.dart`
        - `../core/services/firebase_auth_service.dart`
        - `../features/answer_script_collection/services/answer_script_collection_service.dart`
        - `../features/answer_script_collection/services/firebase_answer_script_collection_service.dart`
        - `../features/answer_script_collection/viewmodels/answer_script_collection_viewmodel.dart`
        - `../features/attendance_record/services/attendance_service.dart`
        - `../features/attendance_record/services/firebase_attendance_service.dart`
        - `../features/attendance_record/viewmodels/attendance_viewmodel.dart`
        - `../features/authentication/viewmodels/auth_viewmodel.dart`
        - `../features/authentication/viewmodels/forgot_password_viewmodel.dart`
        - `../features/authentication/viewmodels/login_viewmodel.dart`
        - `../features/collection_assignment/services/collection_assignment_service.dart`
        - `../features/collection_assignment/services/firebase_collection_assignment_service.dart`
        - `../features/collection_assignment/viewmodels/collection_assignment_viewmodel.dart`
        - `../features/dashboard/viewmodels/dashboard_viewmodel.dart`
        - `../features/hall_chat/services/firebase_hall_chat_service.dart`
        - `../features/hall_chat/services/hall_chat_service.dart`
        - `../features/hall_chat/viewmodels/hall_chat_viewmodel.dart`
        - `../features/ocr_attendance/services/ocr_attendance_service.dart`
        - `../features/ocr_attendance/viewmodels/ocr_attendance_viewmodel.dart`
        - `../features/profile/services/firebase_profile_service.dart`
        - `../features/profile/services/profile_service.dart`
        - `../features/profile/viewmodels/profile_viewmodel.dart`
        - `package:get_it/get_it.dart`
      </details>

  - 📄 `app/router.dart`
      <details>
        <summary>Imports</summary>

        - `../core/models/staff_user.dart`
        - `../features/answer_script_collection/views/answer_script_collection_view.dart`
        - `../features/attendance_record/views/attendance_record_view.dart`
        - `../features/authentication/views/auth_gate_view.dart`
        - `../features/authentication/views/forgot_password_view.dart`
        - `../features/collection_assignment/models/collection_area_assignment.dart`
        - `../features/collection_assignment/viewmodels/collection_assignment_viewmodel.dart`
        - `../features/collection_assignment/views/assign_area_view.dart`
        - `../features/collection_assignment/views/collection_assignment_view.dart`
        - `../features/collection_assignment/views/edit_assignment_view.dart`
        - `../features/hall_chat/views/hall_chat_view.dart`
        - `../features/ocr_attendance/views/ocr_attendance_view.dart`
        - `../features/profile/views/edit_profile_view.dart`
        - `../features/profile/views/profile_view.dart`
        - `dependencies.dart`
        - `package:flutter/material.dart`
      </details>

- 📁 **core**
  - 📁 **models**
    - 📄 `core/models/staff_user.dart`
  - 📁 **services**
    - 📄 `core/services/auth_service.dart`
        <details>
          <summary>Imports</summary>

          - `../models/staff_user.dart`
          - `package:firebase_auth/firebase_auth.dart`
        </details>

    - 📄 `core/services/firebase_auth_service.dart`
        <details>
          <summary>Imports</summary>

          - `../models/staff_user.dart`
          - `auth_service.dart`
          - `package:cloud_firestore/cloud_firestore.dart`
          - `package:firebase_auth/firebase_auth.dart`
          - `package:flutter/foundation.dart`
        </details>

  - 📁 **utils**
    - 📄 `core/utils/app_colors.dart`
        <details>
          <summary>Imports</summary>

          - `package:flutter/material.dart`
        </details>

    - 📄 `core/utils/section_label_helper.dart`
  - 📁 **widgets**
    - 📄 `core/widgets/custom_button.dart`
        <details>
          <summary>Imports</summary>

          - `../utils/app_colors.dart`
          - `package:flutter/material.dart`
        </details>

    - 📄 `core/widgets/custom_text_field.dart`
        <details>
          <summary>Imports</summary>

          - `../utils/app_colors.dart`
          - `package:flutter/material.dart`
        </details>

    - 📄 `core/widgets/dashboard_action_item.dart`
        <details>
          <summary>Imports</summary>

          - `package:flutter/material.dart`
        </details>

    - 📄 `core/widgets/exam_seat_grid.dart`
        <details>
          <summary>Imports</summary>

          - `dart:math`
          - `package:flutter/material.dart`
        </details>

    - 📄 `core/widgets/exora_logo.dart`
        <details>
          <summary>Imports</summary>

          - `package:flutter/material.dart`
          - `package:flutter_svg/flutter_svg.dart`
        </details>

    - 📄 `core/widgets/responsive_layout.dart`
        <details>
          <summary>Imports</summary>

          - `package:flutter/material.dart`
        </details>

- 📁 **features**
  - 📁 **answer_script_collection**
    - 📁 **services**
      - 📄 `features/answer_script_collection/services/answer_script_collection_service.dart`
          <details>
            <summary>Imports</summary>

            - `../../collection_assignment/models/collection_area_assignment.dart`
          </details>

      - 📄 `features/answer_script_collection/services/firebase_answer_script_collection_service.dart`
          <details>
            <summary>Imports</summary>

            - `../../collection_assignment/models/collection_area_assignment.dart`
            - `answer_script_collection_service.dart`
            - `package:cloud_firestore/cloud_firestore.dart`
          </details>

    - 📁 **viewmodels**
      - 📄 `features/answer_script_collection/viewmodels/answer_script_collection_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../collection_assignment/models/collection_area_assignment.dart`
            - `../services/answer_script_collection_service.dart`
            - `package:flutter/foundation.dart`
          </details>

    - 📁 **views**
      - 📄 `features/answer_script_collection/views/answer_script_collection_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../app/router.dart`
            - `../../../core/models/staff_user.dart`
            - `../../../core/utils/app_colors.dart`
            - `../../../core/utils/section_label_helper.dart`
            - `../../../core/widgets/exam_seat_grid.dart`
            - `../../../core/widgets/exora_logo.dart`
            - `../../../core/widgets/responsive_layout.dart`
            - `../../collection_assignment/models/collection_area_assignment.dart`
            - `../viewmodels/answer_script_collection_viewmodel.dart`
            - `package:flutter/material.dart`
          </details>

  - 📁 **attendance_record**
    - 📁 **models**
      - 📄 `features/attendance_record/models/attendance_model.dart`
          <details>
            <summary>Imports</summary>

            - `package:cloud_firestore/cloud_firestore.dart`
          </details>

    - 📁 **services**
      - 📄 `features/attendance_record/services/attendance_service.dart`
          <details>
            <summary>Imports</summary>

            - `../models/attendance_model.dart`
          </details>

      - 📄 `features/attendance_record/services/firebase_attendance_service.dart`
          <details>
            <summary>Imports</summary>

            - `../models/attendance_model.dart`
            - `attendance_service.dart`
            - `package:cloud_firestore/cloud_firestore.dart`
          </details>

    - 📁 **viewmodels**
      - 📄 `features/attendance_record/viewmodels/attendance_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../models/attendance_model.dart`
            - `../services/attendance_service.dart`
            - `dart:async`
            - `package:flutter/material.dart`
          </details>

    - 📁 **views**
      - 📄 `features/attendance_record/views/attendance_record_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../../core/utils/app_colors.dart`
            - `../../../core/utils/section_label_helper.dart`
            - `../../../core/widgets/exora_logo.dart`
            - `../../../core/widgets/responsive_layout.dart`
            - `../models/attendance_model.dart`
            - `../viewmodels/attendance_viewmodel.dart`
            - `../widgets/attendance_bottom_sheet.dart`
            - `../widgets/attendance_list_layout.dart`
            - `../widgets/attendance_seat_layout.dart`
            - `package:flutter/material.dart`
          </details>

    - 📁 **widgets**
      - 📄 `features/attendance_record/widgets/attendance_bottom_sheet.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/utils/app_colors.dart`
            - `../models/attendance_model.dart`
            - `../viewmodels/attendance_viewmodel.dart`
            - `package:flutter/material.dart`
            - `package:url_launcher/url_launcher.dart`
          </details>

      - 📄 `features/attendance_record/widgets/attendance_list_layout.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/utils/app_colors.dart`
            - `../models/attendance_model.dart`
            - `package:flutter/material.dart`
            - `package:url_launcher/url_launcher.dart`
          </details>

      - 📄 `features/attendance_record/widgets/attendance_seat_layout.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/widgets/exam_seat_grid.dart`
            - `../models/attendance_model.dart`
            - `package:flutter/material.dart`
          </details>

  - 📁 **authentication**
    - 📁 **viewmodels**
      - 📄 `features/authentication/viewmodels/auth_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../../../../core/models/staff_user.dart`
            - `../../../../core/services/auth_service.dart`
            - `dart:async`
            - `package:firebase_auth/firebase_auth.dart`
            - `package:flutter/foundation.dart`
          </details>

      - 📄 `features/authentication/viewmodels/forgot_password_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/services/auth_service.dart`
            - `package:flutter/foundation.dart`
          </details>

      - 📄 `features/authentication/viewmodels/login_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/services/auth_service.dart`
            - `package:flutter/foundation.dart`
          </details>

    - 📁 **views**
      - 📄 `features/authentication/views/auth_gate_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../app/dependencies.dart`
            - `../../dashboard/views/dashboard_view.dart`
            - `../viewmodels/auth_viewmodel.dart`
            - `login_view.dart`
            - `package:flutter/material.dart`
          </details>

      - 📄 `features/authentication/views/forgot_password_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/utils/app_colors.dart`
            - `../../../core/widgets/custom_button.dart`
            - `../../../core/widgets/custom_text_field.dart`
            - `../../../core/widgets/exora_logo.dart`
            - `../viewmodels/forgot_password_viewmodel.dart`
            - `package:flutter/material.dart`
          </details>

      - 📄 `features/authentication/views/login_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../app/router.dart`
            - `../../../core/utils/app_colors.dart`
            - `../../../core/widgets/custom_button.dart`
            - `../../../core/widgets/custom_text_field.dart`
            - `../../../core/widgets/exora_logo.dart`
            - `../viewmodels/login_viewmodel.dart`
            - `package:flutter/material.dart`
            - `package:flutter_svg/flutter_svg.dart`
          </details>

  - 📁 **collection_assignment**
    - 📁 **models**
      - 📄 `features/collection_assignment/models/collection_area_assignment.dart`
    - 📁 **services**
      - 📄 `features/collection_assignment/services/collection_assignment_service.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../models/collection_area_assignment.dart`
          </details>

      - 📄 `features/collection_assignment/services/firebase_collection_assignment_service.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../models/collection_area_assignment.dart`
            - `collection_assignment_service.dart`
            - `package:cloud_firestore/cloud_firestore.dart`
          </details>

    - 📁 **viewmodels**
      - 📄 `features/collection_assignment/viewmodels/collection_assignment_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../models/collection_area_assignment.dart`
            - `../services/collection_assignment_service.dart`
            - `package:flutter/foundation.dart`
          </details>

    - 📁 **views**
      - 📄 `features/collection_assignment/views/assign_area_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../../core/utils/app_colors.dart`
            - `../../../core/widgets/custom_button.dart`
            - `../../../core/widgets/custom_text_field.dart`
            - `../../../core/widgets/exam_seat_grid.dart`
            - `../../../core/widgets/exora_logo.dart`
            - `../viewmodels/collection_assignment_viewmodel.dart`
            - `package:flutter/material.dart`
          </details>

      - 📄 `features/collection_assignment/views/collection_assignment_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../app/router.dart`
            - `../../../core/models/staff_user.dart`
            - `../../../core/utils/app_colors.dart`
            - `../../../core/widgets/exam_seat_grid.dart`
            - `../../../core/widgets/exora_logo.dart`
            - `../../../core/widgets/responsive_layout.dart`
            - `../models/collection_area_assignment.dart`
            - `../viewmodels/collection_assignment_viewmodel.dart`
            - `package:flutter/material.dart`
          </details>

      - 📄 `features/collection_assignment/views/edit_assignment_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../../core/utils/app_colors.dart`
            - `../../../core/widgets/custom_button.dart`
            - `../../../core/widgets/custom_text_field.dart`
            - `../../../core/widgets/exora_logo.dart`
            - `../models/collection_area_assignment.dart`
            - `../viewmodels/collection_assignment_viewmodel.dart`
            - `package:flutter/material.dart`
          </details>

  - 📁 **dashboard**
    - 📁 **viewmodels**
      - 📄 `features/dashboard/viewmodels/dashboard_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../../core/services/auth_service.dart`
            - `../../collection_assignment/models/collection_area_assignment.dart`
            - `../../collection_assignment/services/collection_assignment_service.dart`
            - `../../hall_chat/models/hall_chat_models.dart`
            - `../../hall_chat/services/hall_chat_service.dart`
            - `../../profile/services/profile_service.dart`
            - `package:flutter/foundation.dart`
          </details>

    - 📁 **views**
      - 📄 `features/dashboard/views/dashboard_profile_card.dart`
          <details>
            <summary>Imports</summary>

            - `../../../../core/models/staff_user.dart`
            - `../../../../core/utils/app_colors.dart`
            - `dart:convert`
            - `package:flutter/material.dart`
          </details>

      - 📄 `features/dashboard/views/dashboard_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../app/router.dart`
            - `../../../core/models/staff_user.dart`
            - `../../../core/utils/app_colors.dart`
            - `../../../core/widgets/dashboard_action_item.dart`
            - `../../../core/widgets/exora_logo.dart`
            - `../../attendance_record/viewmodels/attendance_viewmodel.dart`
            - `../../hall_chat/widgets/exam_hall_overview_section.dart`
            - `../viewmodels/dashboard_viewmodel.dart`
            - `dashboard_profile_card.dart`
            - `package:flutter/material.dart`
          </details>

  - 📁 **hall_chat**
    - 📁 **models**
      - 📄 `features/hall_chat/models/hall_chat_models.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `package:cloud_firestore/cloud_firestore.dart`
            - `package:flutter/material.dart`
          </details>

    - 📁 **services**
      - 📄 `features/hall_chat/services/firebase_hall_chat_service.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../collection_assignment/models/collection_area_assignment.dart`
            - `../models/hall_chat_models.dart`
            - `hall_chat_service.dart`
            - `package:cloud_firestore/cloud_firestore.dart`
          </details>

      - 📄 `features/hall_chat/services/hall_chat_service.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../collection_assignment/models/collection_area_assignment.dart`
            - `../models/hall_chat_models.dart`
          </details>

    - 📁 **viewmodels**
      - 📄 `features/hall_chat/viewmodels/hall_chat_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../collection_assignment/models/collection_area_assignment.dart`
            - `../models/hall_chat_models.dart`
            - `../services/hall_chat_service.dart`
            - `package:flutter/foundation.dart`
          </details>

    - 📁 **views**
      - 📄 `features/hall_chat/views/channel_info_view.dart`
          <details>
            <summary>Imports</summary>

            - `../models/hall_chat_models.dart`
            - `../viewmodels/hall_chat_viewmodel.dart`
            - `package:flutter/material.dart`
          </details>

      - 📄 `features/hall_chat/views/hall_chat_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../collection_assignment/models/collection_area_assignment.dart`
            - `../models/hall_chat_models.dart`
            - `../viewmodels/hall_chat_viewmodel.dart`
            - `../widgets/quick_tag_template_sheet.dart`
            - `channel_info_view.dart`
            - `package:flutter/material.dart`
          </details>

    - 📁 **widgets**
      - 📄 `features/hall_chat/widgets/dashboard_exam_hall_card.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../../core/utils/app_colors.dart`
            - `../../collection_assignment/models/collection_area_assignment.dart`
            - `../models/hall_chat_models.dart`
            - `package:flutter/material.dart`
          </details>

      - 📄 `features/hall_chat/widgets/exam_hall_overview_section.dart`
          <details>
            <summary>Imports</summary>

            - `../../../app/router.dart`
            - `../../../core/models/staff_user.dart`
            - `../../collection_assignment/models/collection_area_assignment.dart`
            - `../models/hall_chat_models.dart`
            - `dashboard_exam_hall_card.dart`
            - `package:flutter/material.dart`
          </details>

      - 📄 `features/hall_chat/widgets/quick_tag_template_sheet.dart`
          <details>
            <summary>Imports</summary>

            - `../models/hall_chat_models.dart`
            - `package:flutter/material.dart`
          </details>

  - 📁 **ocr_attendance**
    - 📁 **models**
      - 📄 `features/ocr_attendance/models/ocr_scan_result.dart`
          <details>
            <summary>Imports</summary>

            - `../../attendance_record/models/attendance_model.dart`
          </details>

    - 📁 **services**
      - 📄 `features/ocr_attendance/services/ocr_attendance_service.dart`
          <details>
            <summary>Imports</summary>

            - `../../attendance_record/models/attendance_model.dart`
            - `../models/ocr_scan_result.dart`
            - `package:camera/camera.dart`
            - `package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart`
          </details>

    - 📁 **viewmodels**
      - 📄 `features/ocr_attendance/viewmodels/ocr_attendance_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../../attendance_record/models/attendance_model.dart`
            - `../../attendance_record/services/attendance_service.dart`
            - `../../attendance_record/services/firebase_attendance_service.dart`
            - `../models/ocr_scan_result.dart`
            - `../services/ocr_attendance_service.dart`
            - `dart:async`
            - `package:camera/camera.dart`
            - `package:flutter/foundation.dart`
          </details>

    - 📁 **views**
      - 📄 `features/ocr_attendance/views/ocr_attendance_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../attendance_record/models/attendance_model.dart`
            - `../viewmodels/ocr_attendance_viewmodel.dart`
            - `dart:io`
            - `package:camera/camera.dart`
            - `package:flutter/material.dart`
          </details>

  - 📁 **profile**
    - 📁 **services**
      - 📄 `features/profile/services/firebase_profile_service.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `dart:convert`
            - `dart:typed_data`
            - `package:cloud_firestore/cloud_firestore.dart`
            - `package:firebase_auth/firebase_auth.dart`
            - `profile_service.dart`
          </details>

      - 📄 `features/profile/services/profile_service.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `dart:typed_data`
          </details>

    - 📁 **viewmodels**
      - 📄 `features/profile/viewmodels/profile_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../../core/services/auth_service.dart`
            - `../services/profile_service.dart`
            - `package:flutter/foundation.dart`
          </details>

    - 📁 **views**
      - 📄 `features/profile/views/edit_profile_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../core/models/staff_user.dart`
            - `../../../core/utils/app_colors.dart`
            - `../viewmodels/profile_viewmodel.dart`
            - `dart:convert`
            - `dart:typed_data`
            - `package:flutter/material.dart`
            - `package:image_picker/image_picker.dart`
          </details>

      - 📄 `features/profile/views/profile_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../../app/router.dart`
            - `../../../core/models/staff_user.dart`
            - `../../../core/utils/app_colors.dart`
            - `../viewmodels/profile_viewmodel.dart`
            - `dart:convert`
            - `package:flutter/material.dart`
          </details>

  - 📁 **qr_attendance**
    - 📁 **models**
      - 📄 `features/qr_attendance/models/qr_scan_result.dart`
          <details>
            <summary>Imports</summary>

            - `../../attendance_record/models/attendance_model.dart`
            - `package:cloud_firestore/cloud_firestore.dart`
          </details>

    - 📁 **services**
      - 📄 `features/qr_attendance/services/qr_attendance_service.dart`
          <details>
            <summary>Imports</summary>

            - `../../attendance_record/models/attendance_model.dart`
            - `../models/qr_scan_result.dart`
            - `package:cloud_firestore/cloud_firestore.dart`
          </details>

    - 📁 **viewmodels**
      - 📄 `features/qr_attendance/viewmodels/qr_attendance_viewmodel.dart`
          <details>
            <summary>Imports</summary>

            - `../../attendance_record/models/attendance_model.dart`
            - `../models/qr_scan_result.dart`
            - `../services/qr_attendance_service.dart`
            - `dart:async`
            - `package:flutter/widgets.dart`
          </details>

    - 📁 **views**
      - 📄 `features/qr_attendance/views/qr_attendance_view.dart`
          <details>
            <summary>Imports</summary>

            - `../../attendance_record/models/attendance_model.dart`
            - `../viewmodels/qr_attendance_viewmodel.dart`
            - `../widgets/qr_scanner_widget.dart`
            - `package:flutter/material.dart`
          </details>

    - 📁 **widgets**
      - 📄 `features/qr_attendance/widgets/qr_scanner_mobile.dart`
          <details>
            <summary>Imports</summary>

            - `package:flutter/material.dart`
            - `package:mobile_scanner/mobile_scanner.dart`
            - `qr_scanner_widget.dart`
          </details>

      - 📄 `features/qr_attendance/widgets/qr_scanner_stub.dart`
          <details>
            <summary>Imports</summary>

            - `package:flutter/material.dart`
            - `qr_scanner_widget.dart`
          </details>

      - 📄 `features/qr_attendance/widgets/qr_scanner_web.dart`
          <details>
            <summary>Imports</summary>

            - `package:flutter/material.dart`
            - `package:flutter_webrtc_zxing/flutter_webrtc_zxing.dart`
            - `qr_scanner_widget.dart`
          </details>

      - 📄 `features/qr_attendance/widgets/qr_scanner_widget.dart`
          <details>
            <summary>Imports</summary>

            - `package:flutter/material.dart`
            - `qr_scanner_stub.dart`
          </details>

- 📄 `firebase_options.dart`
    <details>
      <summary>Imports</summary>

      - `package:firebase_core/firebase_core.dart`
      - `package:flutter/foundation.dart`
    </details>

- 📄 `main.dart`
    <details>
      <summary>Imports</summary>

      - `app/app.dart`
      - `app/dependencies.dart`
      - `core/services/auth_service.dart`
      - `firebase_options.dart`
      - `package:firebase_core/firebase_core.dart`
      - `package:flutter/material.dart`
    </details>


## Project Type

- **Project Type:** flutter_app
- **Indicators:**
  - Found `flutter` key in pubspec.yaml


## Detected Frameworks

| Framework | In pubspec | Files using it |
|-----------|-----------|----------------|
| Provider | No | 11 |


## Architecture

### Detected Layers

- **View** (16 files)
- **Service** (12 files)
- **Core** (11 files)
- **Widget** (10 files)
- **Model** (5 files)

### Entry Points

- `lib/app/app.dart`
- `lib/main.dart`

### Layer Dependencies

- Model → Core
- Service → Core, Model
- View → Core, Model, Widget
- Widget → Core, Model



## Project Statistics

- Total Files: 70
- Dart Files: 70
- Total Lines of Dart Code: 15142
- Largest File: `lib/features/collection_assignment/views/collection_assignment_view.dart` with 1181 lines
- Smallest File: `lib/features/ocr_attendance/models/ocr_scan_result.dart` with 11 lines


## TODO and FIXME Comments

No TODO or FIXME comments found.

## Dependency Analysis

Package: flutter
Used in:
  - lib/app/app.dart
  - lib/app/router.dart
  - lib/core/services/firebase_auth_service.dart
  - lib/core/utils/app_colors.dart
  - lib/core/widgets/custom_button.dart
  - lib/core/widgets/custom_text_field.dart
  - lib/core/widgets/dashboard_action_item.dart
  - lib/core/widgets/exam_seat_grid.dart
  - lib/core/widgets/exora_logo.dart
  - lib/core/widgets/responsive_layout.dart
  - lib/features/answer_script_collection/viewmodels/answer_script_collection_viewmodel.dart
  - lib/features/answer_script_collection/views/answer_script_collection_view.dart
  - lib/features/attendance_record/viewmodels/attendance_viewmodel.dart
  - lib/features/attendance_record/views/attendance_record_view.dart
  - lib/features/attendance_record/widgets/attendance_bottom_sheet.dart
  - lib/features/attendance_record/widgets/attendance_list_layout.dart
  - lib/features/attendance_record/widgets/attendance_seat_layout.dart
  - lib/features/authentication/viewmodels/auth_viewmodel.dart
  - lib/features/authentication/viewmodels/forgot_password_viewmodel.dart
  - lib/features/authentication/viewmodels/login_viewmodel.dart
  - lib/features/authentication/views/auth_gate_view.dart
  - lib/features/authentication/views/forgot_password_view.dart
  - lib/features/authentication/views/login_view.dart
  - lib/features/collection_assignment/viewmodels/collection_assignment_viewmodel.dart
  - lib/features/collection_assignment/views/assign_area_view.dart
  - lib/features/collection_assignment/views/collection_assignment_view.dart
  - lib/features/collection_assignment/views/edit_assignment_view.dart
  - lib/features/dashboard/viewmodels/dashboard_viewmodel.dart
  - lib/features/dashboard/views/dashboard_profile_card.dart
  - lib/features/dashboard/views/dashboard_view.dart
  - lib/features/hall_chat/models/hall_chat_models.dart
  - lib/features/hall_chat/viewmodels/hall_chat_viewmodel.dart
  - lib/features/hall_chat/views/channel_info_view.dart
  - lib/features/hall_chat/views/hall_chat_view.dart
  - lib/features/hall_chat/widgets/dashboard_exam_hall_card.dart
  - lib/features/hall_chat/widgets/exam_hall_overview_section.dart
  - lib/features/hall_chat/widgets/quick_tag_template_sheet.dart
  - lib/features/ocr_attendance/viewmodels/ocr_attendance_viewmodel.dart
  - lib/features/ocr_attendance/views/ocr_attendance_view.dart
  - lib/features/profile/viewmodels/profile_viewmodel.dart
  - lib/features/profile/views/edit_profile_view.dart
  - lib/features/profile/views/profile_view.dart
  - lib/features/qr_attendance/viewmodels/qr_attendance_viewmodel.dart
  - lib/features/qr_attendance/views/qr_attendance_view.dart
  - lib/features/qr_attendance/widgets/qr_scanner_mobile.dart
  - lib/features/qr_attendance/widgets/qr_scanner_stub.dart
  - lib/features/qr_attendance/widgets/qr_scanner_web.dart
  - lib/features/qr_attendance/widgets/qr_scanner_widget.dart
  - lib/firebase_options.dart
  - lib/main.dart

Package: get_it
Used in:
  - lib/app/dependencies.dart

Package: firebase_auth
Used in:
  - lib/core/services/auth_service.dart
  - lib/core/services/firebase_auth_service.dart
  - lib/features/authentication/viewmodels/auth_viewmodel.dart
  - lib/features/profile/services/firebase_profile_service.dart

Package: cloud_firestore
Used in:
  - lib/core/services/firebase_auth_service.dart
  - lib/features/answer_script_collection/services/firebase_answer_script_collection_service.dart
  - lib/features/attendance_record/models/attendance_model.dart
  - lib/features/attendance_record/services/firebase_attendance_service.dart
  - lib/features/collection_assignment/services/firebase_collection_assignment_service.dart
  - lib/features/hall_chat/models/hall_chat_models.dart
  - lib/features/hall_chat/services/firebase_hall_chat_service.dart
  - lib/features/profile/services/firebase_profile_service.dart
  - lib/features/qr_attendance/models/qr_scan_result.dart
  - lib/features/qr_attendance/services/qr_attendance_service.dart

Package: flutter_svg
Used in:
  - lib/core/widgets/exora_logo.dart
  - lib/features/authentication/views/login_view.dart

Package: url_launcher
Used in:
  - lib/features/attendance_record/widgets/attendance_bottom_sheet.dart
  - lib/features/attendance_record/widgets/attendance_list_layout.dart

Package: camera
Used in:
  - lib/features/ocr_attendance/services/ocr_attendance_service.dart
  - lib/features/ocr_attendance/viewmodels/ocr_attendance_viewmodel.dart
  - lib/features/ocr_attendance/views/ocr_attendance_view.dart

Package: google_mlkit_text_recognition
Used in:
  - lib/features/ocr_attendance/services/ocr_attendance_service.dart

Package: image_picker
Used in:
  - lib/features/profile/views/edit_profile_view.dart

Package: mobile_scanner
Used in:
  - lib/features/qr_attendance/widgets/qr_scanner_mobile.dart

Package: flutter_webrtc_zxing
Used in:
  - lib/features/qr_attendance/widgets/qr_scanner_web.dart

Package: firebase_core
Used in:
  - lib/firebase_options.dart
  - lib/main.dart



## Code Metrics

File: lib/app/app.dart
  Lines of Code: 24
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/app/dependencies.dart
  Lines of Code: 76
  Classes: 0
  Methods: 0
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/app/router.dart
  Lines of Code: 125
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/models/staff_user.dart
  Lines of Code: 40
  Classes: 1
  Methods: 0
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/services/auth_service.dart
  Lines of Code: 15
  Classes: 1
  Methods: 6
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/services/firebase_auth_service.dart
  Lines of Code: 119
  Classes: 1
  Methods: 6
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/utils/app_colors.dart
  Lines of Code: 20
  Classes: 1
  Methods: 0
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/utils/section_label_helper.dart
  Lines of Code: 15
  Classes: 0
  Methods: 0
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/widgets/custom_button.dart
  Lines of Code: 75
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/widgets/custom_text_field.dart
  Lines of Code: 100
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/widgets/dashboard_action_item.dart
  Lines of Code: 66
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/widgets/exam_seat_grid.dart
  Lines of Code: 417
  Classes: 2
  Methods: 6
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/widgets/exora_logo.dart
  Lines of Code: 43
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/core/widgets/responsive_layout.dart
  Lines of Code: 36
  Classes: 1
  Methods: 2
  Comment Lines: 1
  Comment Ratio: 2.78%

File: lib/features/answer_script_collection/services/answer_script_collection_service.dart
  Lines of Code: 20
  Classes: 1
  Methods: 4
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/answer_script_collection/services/firebase_answer_script_collection_service.dart
  Lines of Code: 87
  Classes: 1
  Methods: 4
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/answer_script_collection/viewmodels/answer_script_collection_viewmodel.dart
  Lines of Code: 300
  Classes: 1
  Methods: 25
  Comment Lines: 4
  Comment Ratio: 1.33%

File: lib/features/answer_script_collection/views/answer_script_collection_view.dart
  Lines of Code: 1103
  Classes: 4
  Methods: 20
  Comment Lines: 1
  Comment Ratio: 0.09%

File: lib/features/attendance_record/models/attendance_model.dart
  Lines of Code: 71
  Classes: 1
  Methods: 4
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/attendance_record/services/attendance_service.dart
  Lines of Code: 15
  Classes: 1
  Methods: 3
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/attendance_record/services/firebase_attendance_service.dart
  Lines of Code: 90
  Classes: 1
  Methods: 4
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/attendance_record/viewmodels/attendance_viewmodel.dart
  Lines of Code: 253
  Classes: 1
  Methods: 16
  Comment Lines: 1
  Comment Ratio: 0.40%

File: lib/features/attendance_record/views/attendance_record_view.dart
  Lines of Code: 659
  Classes: 5
  Methods: 18
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/attendance_record/widgets/attendance_bottom_sheet.dart
  Lines of Code: 208
  Classes: 1
  Methods: 4
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/attendance_record/widgets/attendance_list_layout.dart
  Lines of Code: 238
  Classes: 1
  Methods: 3
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/attendance_record/widgets/attendance_seat_layout.dart
  Lines of Code: 85
  Classes: 1
  Methods: 2
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/authentication/viewmodels/auth_viewmodel.dart
  Lines of Code: 68
  Classes: 1
  Methods: 3
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/authentication/viewmodels/forgot_password_viewmodel.dart
  Lines of Code: 40
  Classes: 1
  Methods: 4
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/authentication/viewmodels/login_viewmodel.dart
  Lines of Code: 42
  Classes: 1
  Methods: 5
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/authentication/views/auth_gate_view.dart
  Lines of Code: 41
  Classes: 2
  Methods: 2
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/authentication/views/forgot_password_view.dart
  Lines of Code: 188
  Classes: 2
  Methods: 4
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/authentication/views/login_view.dart
  Lines of Code: 241
  Classes: 2
  Methods: 4
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/collection_assignment/models/collection_area_assignment.dart
  Lines of Code: 236
  Classes: 3
  Methods: 5
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/collection_assignment/services/collection_assignment_service.dart
  Lines of Code: 36
  Classes: 1
  Methods: 9
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/collection_assignment/services/firebase_collection_assignment_service.dart
  Lines of Code: 239
  Classes: 1
  Methods: 10
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/collection_assignment/viewmodels/collection_assignment_viewmodel.dart
  Lines of Code: 432
  Classes: 1
  Methods: 26
  Comment Lines: 1
  Comment Ratio: 0.23%

File: lib/features/collection_assignment/views/assign_area_view.dart
  Lines of Code: 645
  Classes: 4
  Methods: 11
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/collection_assignment/views/collection_assignment_view.dart
  Lines of Code: 1182
  Classes: 5
  Methods: 24
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/collection_assignment/views/edit_assignment_view.dart
  Lines of Code: 404
  Classes: 2
  Methods: 8
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/dashboard/viewmodels/dashboard_viewmodel.dart
  Lines of Code: 150
  Classes: 1
  Methods: 15
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/dashboard/views/dashboard_profile_card.dart
  Lines of Code: 107
  Classes: 1
  Methods: 2
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/dashboard/views/dashboard_view.dart
  Lines of Code: 453
  Classes: 2
  Methods: 15
  Comment Lines: 1
  Comment Ratio: 0.22%

File: lib/features/hall_chat/models/hall_chat_models.dart
  Lines of Code: 313
  Classes: 3
  Methods: 11
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/hall_chat/services/firebase_hall_chat_service.dart
  Lines of Code: 202
  Classes: 1
  Methods: 9
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/hall_chat/services/hall_chat_service.dart
  Lines of Code: 33
  Classes: 1
  Methods: 9
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/hall_chat/viewmodels/hall_chat_viewmodel.dart
  Lines of Code: 174
  Classes: 1
  Methods: 11
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/hall_chat/views/channel_info_view.dart
  Lines of Code: 721
  Classes: 2
  Methods: 14
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/hall_chat/views/hall_chat_view.dart
  Lines of Code: 1182
  Classes: 4
  Methods: 23
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/hall_chat/widgets/dashboard_exam_hall_card.dart
  Lines of Code: 349
  Classes: 2
  Methods: 3
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/hall_chat/widgets/exam_hall_overview_section.dart
  Lines of Code: 326
  Classes: 1
  Methods: 4
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/hall_chat/widgets/quick_tag_template_sheet.dart
  Lines of Code: 270
  Classes: 3
  Methods: 6
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/ocr_attendance/models/ocr_scan_result.dart
  Lines of Code: 12
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/ocr_attendance/services/ocr_attendance_service.dart
  Lines of Code: 151
  Classes: 1
  Methods: 13
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/ocr_attendance/viewmodels/ocr_attendance_viewmodel.dart
  Lines of Code: 210
  Classes: 1
  Methods: 17
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/ocr_attendance/views/ocr_attendance_view.dart
  Lines of Code: 600
  Classes: 2
  Methods: 16
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/profile/services/firebase_profile_service.dart
  Lines of Code: 86
  Classes: 1
  Methods: 2
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/profile/services/profile_service.dart
  Lines of Code: 15
  Classes: 1
  Methods: 2
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/profile/viewmodels/profile_viewmodel.dart
  Lines of Code: 91
  Classes: 1
  Methods: 10
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/profile/views/edit_profile_view.dart
  Lines of Code: 392
  Classes: 2
  Methods: 9
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/profile/views/profile_view.dart
  Lines of Code: 340
  Classes: 2
  Methods: 9
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/qr_attendance/models/qr_scan_result.dart
  Lines of Code: 23
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/qr_attendance/services/qr_attendance_service.dart
  Lines of Code: 49
  Classes: 1
  Methods: 2
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/qr_attendance/viewmodels/qr_attendance_viewmodel.dart
  Lines of Code: 128
  Classes: 1
  Methods: 16
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/qr_attendance/views/qr_attendance_view.dart
  Lines of Code: 545
  Classes: 2
  Methods: 13
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/qr_attendance/widgets/qr_scanner_mobile.dart
  Lines of Code: 37
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/qr_attendance/widgets/qr_scanner_stub.dart
  Lines of Code: 25
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/qr_attendance/widgets/qr_scanner_web.dart
  Lines of Code: 37
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/features/qr_attendance/widgets/qr_scanner_widget.dart
  Lines of Code: 29
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/firebase_options.dart
  Lines of Code: 36
  Classes: 1
  Methods: 1
  Comment Lines: 0
  Comment Ratio: 0.00%

File: lib/main.dart
  Lines of Code: 21
  Classes: 0
  Methods: 0
  Comment Lines: 0
  Comment Ratio: 0.00%



## Naming Conventions

- Files following suffix convention: 32/70 (45.7%)

### File Naming Conventions

| Suffix | Count |
|--------|-------|
| `_view` | 15 |
| `_service` | 14 |
| `_helper` | 1 |
| `_model` | 1 |
| `_widget` | 1 |

### Class Naming Conventions

| Suffix | Count |
|--------|-------|
| `State` | 17 |
| `View` | 15 |
| `Service` | 14 |
| `Model` | 11 |
| `Widget` | 1 |



## File Purposes

### Purpose Summary

| Purpose | Count |
|---------|-------|
| widget | 33 |
| service | 14 |
| provider | 11 |
| model | 5 |
| other | 3 |
| core | 2 |
| helper | 1 |
| entry_point | 1 |

*70 files analyzed — detailed list omitted for brevity.*



## Aggregated Metrics

- Total Classes: 102
- Total Methods: 486
- Average LOC per file: 217.2
- Average Comment Ratio: 0.1%
- Files without comments: 64

### Largest Files (Top 5)

1. `lib/features/hall_chat/views/hall_chat_view.dart` - 1182 lines
2. `lib/features/collection_assignment/views/collection_assignment_view.dart` - 1182 lines
3. `lib/features/answer_script_collection/views/answer_script_collection_view.dart` - 1103 lines
4. `lib/features/hall_chat/views/channel_info_view.dart` - 721 lines
5. `lib/features/attendance_record/views/attendance_record_view.dart` - 659 lines



## Import Graph

- Files: 70
- Intra-project edges: 215

### Most Depended-Upon Files

| File | Imported By |
|------|-------------|
| `lib/core/models/staff_user.dart` | 26 |
| `lib/features/collection_assignment/models/collection_area_assignment.dart` | 17 |
| `lib/core/utils/app_colors.dart` | 16 |
| `lib/features/attendance_record/models/attendance_model.dart` | 15 |
| `lib/features/hall_chat/models/hall_chat_models.dart` | 9 |


