CLASS ycl_y1_sales_monitor_d_dpc_ext DEFINITION
  PUBLIC
  INHERITING FROM ycl_y1_sales_monitor_d_dpc
  CREATE PUBLIC .

  PUBLIC SECTION.

    METHODS /iwbep/if_mgw_appl_srv_runtime~changeset_begin
        REDEFINITION .
    METHODS /iwbep/if_mgw_appl_srv_runtime~changeset_end
        REDEFINITION .
    METHODS /iwbep/if_mgw_appl_srv_runtime~create_deep_entity
        REDEFINITION .
    METHODS /iwbep/if_mgw_appl_srv_runtime~create_stream
        REDEFINITION .
    METHODS /iwbep/if_mgw_appl_srv_runtime~delete_stream
        REDEFINITION .
    METHODS /iwbep/if_mgw_appl_srv_runtime~execute_action
        REDEFINITION .
    METHODS /iwbep/if_mgw_appl_srv_runtime~get_expanded_entity
        REDEFINITION .
    METHODS /iwbep/if_mgw_appl_srv_runtime~update_stream
        REDEFINITION .
    METHODS /iwbep/if_mgw_appl_srv_runtime~get_stream
        REDEFINITION .
  PROTECTED SECTION.

    METHODS attachments_get_entity
        REDEFINITION .
    METHODS attachments_get_entityset
        REDEFINITION .
    METHODS customers_create_entity
        REDEFINITION .
    METHODS customers_delete_entity
        REDEFINITION .
    METHODS customers_get_entity
        REDEFINITION .
    METHODS customers_get_entityset
        REDEFINITION .
    METHODS customers_update_entity
        REDEFINITION .
    METHODS saleitems_get_entityset
        REDEFINITION .
    METHODS sales_get_entity
        REDEFINITION .
    METHODS sales_get_entityset
        REDEFINITION .
  PRIVATE SECTION.
ENDCLASS.



CLASS ycl_y1_sales_monitor_d_dpc_ext IMPLEMENTATION.


  METHOD /iwbep/if_mgw_appl_srv_runtime~changeset_begin.
**TRY.
*CALL METHOD SUPER->/IWBEP/IF_MGW_APPL_SRV_RUNTIME~CHANGESET_BEGIN
*  EXPORTING
*    IT_OPERATION_INFO =
**  CHANGING
**    cv_defer_mode     =
*    .
** CATCH /iwbep/cx_mgw_busi_exception .
** CATCH /iwbep/cx_mgw_tech_exception .
**ENDTRY.
  ENDMETHOD.


  METHOD /iwbep/if_mgw_appl_srv_runtime~changeset_end.
**TRY.
*CALL METHOD SUPER->/IWBEP/IF_MGW_APPL_SRV_RUNTIME~CHANGESET_END
*    .
** CATCH /iwbep/cx_mgw_busi_exception .
** CATCH /iwbep/cx_mgw_tech_exception .
**ENDTRY.
  ENDMETHOD.


  METHOD /iwbep/if_mgw_appl_srv_runtime~create_deep_entity.

    DATA: BEGIN OF ls_sale_entity.
            INCLUDE TYPE ycl_y1_sales_monitor_d_mpc=>ts_sale.
            DATA:   toitems TYPE STANDARD TABLE OF ycl_y1_sales_monitor_d_mpc=>ts_saleitem WITH DEFAULT KEY.
    DATA: END OF ls_sale_entity.

    DATA: ls_salehdr TYPE y1tsaleshdr_dflc,
          lt_itens   TYPE TABLE OF y1tsalesitm_dflc.

    DATA(lv_entityset_name) = io_tech_request_context->get_entity_set_name( ).

    CASE lv_entityset_name.
      WHEN 'Sales'.

        io_data_provider->read_entry_data(
        IMPORTING
          es_data = ls_sale_entity ).

        SELECT MAX( id ) FROM y1tsaleshdr_dflc INTO @DATA(lv_max).

        MOVE-CORRESPONDING ls_sale_entity TO ls_salehdr.
        ls_salehdr-id = lv_max + 1.

        CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
          EXPORTING
            input  = ls_salehdr-id
          IMPORTING
            output = ls_salehdr-id.

        ls_salehdr-creation_date = sy-datum.
        ls_salehdr-created_by = sy-uname.

        "INLINE FIELD SYMBOL DECLARATION
        DATA(lv_item_number) = 0.
        LOOP AT ls_sale_entity-toitems ASSIGNING FIELD-SYMBOL(<ls_item_entity>).

          lv_item_number = lv_item_number + 1.
          <ls_item_entity>-id = ls_salehdr-id.
          <ls_item_entity>-item = lv_item_number.

          APPEND INITIAL LINE TO lt_itens  ASSIGNING FIELD-SYMBOL(<fs_item>).
          MOVE-CORRESPONDING <ls_item_entity> TO <fs_item>.

        ENDLOOP.

        INSERT y1tsaleshdr_dflc FROM ls_salehdr.
        INSERT y1tsalesitm_dflc FROM TABLE lt_itens.

        DATA(lo_container) = mo_context->get_message_container(  ).

        lo_container->add_message_text_only(
          EXPORTING
            iv_msg_type               = 'S'
            iv_msg_text               =  |Deep-Create with Success|
            iv_add_to_response_header = abap_true
        ).

        copy_data_to_ref(
        EXPORTING
          is_data = ls_sale_entity
        CHANGING
          cr_data = er_deep_entity ).

      WHEN OTHERS.

    ENDCASE.

  ENDMETHOD.


  METHOD /iwbep/if_mgw_appl_srv_runtime~create_stream.

    DATA: ls_file   TYPE y1files_dflc,
          lt_entity TYPE ycl_y1_sales_monitor_d_mpc=>ts_attachment.

    ls_file-filename = iv_slug.
    ls_file-value    = is_media_resource-value.
    ls_file-mimetype = is_media_resource-mime_type.
    ls_file-created_date  = sy-datum.
    ls_file-created_time  = sy-uzeit.

    SELECT MAX( id )
      FROM y1files_dflc
      INTO ls_file-id.

    ls_file-id = ls_file-id + 1.

    INSERT INTO y1files_dflc VALUES ls_file.

    MOVE-CORRESPONDING ls_file TO lt_entity.

    DATA(lo_container) = mo_context->get_message_container(  ).

    lo_container->add_message_text_only(
      EXPORTING
        iv_msg_type               = 'S'
        iv_msg_text               =  |File { ls_file-id } created with Success|
        iv_add_to_response_header = abap_true
    ).

    copy_data_to_ref(
    EXPORTING
        is_data = lt_entity
    CHANGING
        cr_data = er_entity
      ).

  ENDMETHOD.


  METHOD /iwbep/if_mgw_appl_srv_runtime~delete_stream.

    DATA: ls_entity TYPE ycl_y1_sales_monitor_d_mpc=>ts_attachment.

    io_tech_request_context->get_converted_keys(
    IMPORTING
      es_key_values = ls_entity ).

    DELETE FROM y1files_dflc WHERE id = ls_entity-id.

    DATA(lo_container) = mo_context->get_message_container(  ).

    lo_container->add_message_text_only(
      EXPORTING
        iv_msg_type               = 'S'
        iv_msg_text               =  |File { ls_entity-id } Deleted with Success|
        iv_add_to_response_header = abap_true
    ).

  ENDMETHOD.


  METHOD /iwbep/if_mgw_appl_srv_runtime~execute_action.

    DATA:
      ls_entity   TYPE ycl_y1_sales_monitor_d_mpc=>ts_customer,
      ls_customer TYPE y1tcustmers_dflc,
      lv_status   TYPE i.


    CASE iv_action_name.
      WHEN 'ChangeStatus'.

        io_tech_request_context->get_converted_parameters(
        IMPORTING
          es_parameter_values = ls_entity
          ).

        SELECT SINGLE * FROM y1tcustmers_dflc INTO ls_customer WHERE id EQ ls_entity-id.

        CALL FUNCTION 'GENERAL_GET_RANDOM_INT'
          EXPORTING
            range  = 9
          IMPORTING
            random = lv_status.

        ls_customer-status = lv_status.
        UPDATE y1tcustmers_dflc FROM ls_customer.

        "devolve dados atualizados para front end
        MOVE-CORRESPONDING ls_customer TO ls_entity.

        DATA(lo_container) = mo_context->get_message_container(  ).

        lo_container->add_message_text_only(
          EXPORTING
            iv_msg_type               = 'S'
            iv_msg_text               =  |Status of Customer { ls_entity-id } changed to { lv_status }|
            iv_add_to_response_header = abap_true
        ).

        copy_data_to_ref(
        EXPORTING
          is_data = ls_entity
        CHANGING
          cr_data = er_data ).


    ENDCASE.

  ENDMETHOD.


  METHOD /iwbep/if_mgw_appl_srv_runtime~get_expanded_entity.

    DATA: ls_sale TYPE ycl_y1_sales_monitor_d_mpc=>ts_sale.

    "NESTED STRUCTURE
    DATA: BEGIN OF ls_customer.
            INCLUDE TYPE ycl_y1_sales_monitor_d_mpc=>ts_sale.
            DATA:   tocustomer TYPE ycl_y1_sales_monitor_d_mpc=>ts_customer,
          END OF ls_customer.

    "ENTITY NAME
    DATA(lv_entityset) = io_tech_request_context->get_entity_set_name( ).

    "EXPAND TECHNICAL CHARACTER
    DATA(lv_compare) = io_expand->compare_to_tech_names( 'TOCUSTOMER' ).

    IF lv_entityset = 'Sales' AND
    ( lv_compare EQ io_expand->gcs_compare_result-match_subset OR
    lv_compare EQ io_expand->gcs_compare_result-match_equals ).

      "SELECT ENTITY KEYS
      io_tech_request_context->get_converted_keys(
      IMPORTING
        es_key_values = ls_sale ).

      SELECT SINGLE * FROM y1tsaleshdr_dflc
      INTO CORRESPONDING FIELDS OF ls_customer
      WHERE id EQ ls_sale-id.

      "FILL NESTED STRUCTURE
      SELECT SINGLE *
      FROM y1tcustmers_dflc
      INTO CORRESPONDING FIELDS OF ls_customer-tocustomer
      WHERE id EQ ls_customer-customer_id.

      copy_data_to_ref(
      EXPORTING
        is_data = ls_customer
      CHANGING
        cr_data = er_entity ).

      "FINALIZES EXPAND
      DATA(ls_expanded_clause) = 'TOCUSTOMER'.
      APPEND ls_expanded_clause TO et_expanded_tech_clauses.

    ELSE.

      "Call super method
      CALL METHOD super->/iwbep/if_mgw_appl_srv_runtime~get_expanded_entity
        EXPORTING
          iv_entity_name           = iv_entity_name
          iv_entity_set_name       = iv_entity_set_name
          iv_source_name           = iv_source_name
          it_key_tab               = it_key_tab
          it_navigation_path       = it_navigation_path
          io_expand                = io_expand
          io_tech_request_context  = io_tech_request_context
        IMPORTING
          er_entity                = er_entity
          es_response_context      = es_response_context
          et_expanded_clauses      = et_expanded_clauses
          et_expanded_tech_clauses = et_expanded_clauses.

    ENDIF.

  ENDMETHOD.


  METHOD /iwbep/if_mgw_appl_srv_runtime~get_stream.

    DATA :
      ls_stream TYPE ty_s_media_resource,
      ls_upld   TYPE y1files_dflc.

    DATA: ls_entity TYPE ycl_y1_sales_monitor_d_mpc=>ts_attachment.

    io_tech_request_context->get_converted_keys(
    IMPORTING
      es_key_values = ls_entity ).

    SELECT SINGLE * FROM y1files_dflc INTO ls_upld WHERE id = ls_entity-id.

    IF ls_upld IS NOT INITIAL.

      ls_stream-value = ls_upld-value.
      ls_stream-mime_type = ls_upld-mimetype.

      copy_data_to_ref(
      EXPORTING
        is_data = ls_stream
      CHANGING
        cr_data = er_stream
        ).

    ENDIF.

  ENDMETHOD.


  METHOD /iwbep/if_mgw_appl_srv_runtime~update_stream.

    DATA: ls_entity TYPE ycl_y1_sales_monitor_d_mpc=>ts_attachment.

    DATA: ls_file   TYPE y1files_dflc.

    io_tech_request_context->get_converted_keys(
    IMPORTING
      es_key_values = ls_entity ).

    ls_file-id = ls_entity-id.
    ls_file-filename = ls_file-id.
    ls_file-value    = is_media_resource-value.
    ls_file-mimetype = is_media_resource-mime_type.
    ls_file-created_date  = sy-datum.
    ls_file-created_time  = sy-uzeit.

    MODIFY y1files_dflc FROM ls_file.

    DATA(lo_container) = mo_context->get_message_container(  ).

    lo_container->add_message_text_only(
      EXPORTING
        iv_msg_type               = 'S'
        iv_msg_text               =  |File { ls_entity-id } Updataed With Success|
        iv_add_to_response_header = abap_true
    ).

  ENDMETHOD.


  METHOD attachments_get_entity.

    DATA: ls_entity LIKE er_entity.

    io_tech_request_context->get_converted_keys(
    IMPORTING
      es_key_values = ls_entity ).

    SELECT SINGLE *
    FROM y1files_dflc
    INTO CORRESPONDING FIELDS OF er_entity
      WHERE id = ls_entity-id.

  ENDMETHOD.


  METHOD attachments_get_entityset.

    SELECT
    *
    FROM y1files_dflc
    INTO CORRESPONDING FIELDS OF TABLE et_entityset.

  ENDMETHOD.


  METHOD customers_create_entity.

    "Structure to insert
    DATA:
      ls_customer TYPE y1tcustmers_dflc,
      lv_max      TYPE y1tcustmers_dflc-id.

    "dados da solicitação
    io_data_provider->read_entry_data(
      IMPORTING
        es_data = er_entity
    ).

    MOVE-CORRESPONDING er_entity TO ls_customer.

    "Increment count
    SELECT MAX( id ) FROM y1tcustmers_dflc INTO lv_max.
    ls_customer-id = lv_max + 1.


    "Convert
    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = ls_customer-id
      IMPORTING
        output = ls_customer-id.


    "Insert
    INSERT y1tcustmers_dflc FROM ls_customer.

    "Return data
    MOVE-CORRESPONDING ls_customer TO er_entity.

    "Messages

    "type /IWBEP/IF_MESSAGE_CONTAINER
    DATA(lv_container) = mo_context->get_message_container( ).

    lv_container->add_message_text_only(
        EXPORTING
        iv_msg_type = 'S'
        iv_msg_text = |{ ls_customer-id } Created with success|
        iv_add_to_response_header = abap_true
    ).

*    lv_container->add_message(
*        EXPORTING
*        iv_msg_type = 'S'
*        iv_msg_id = 'ZFIORI'
*        iv_msg_number = '001'
**    IV_ADD_TO_RESPONSE_HEADER = ABAP_TRUE
*        ).

*    RAISE EXCEPTION TYPE /IWBEP/CX_MGW_BUSI_EXCEPTION
*      EXPORTING
*        MESSAGE_CONTAINER = LV_CONTAINER.

  ENDMETHOD.


  METHOD customers_delete_entity.

    DATA: lv_customer TYPE y1tcustmers_dflc-id.
    DATA: er_customer TYPE ycl_y1_sales_monitor_d_mpc=>ts_customer.

    io_tech_request_context->get_converted_keys(
          IMPORTING
            es_key_values = er_customer  ).

    lv_customer = er_customer-id.

    DELETE
    FROM y1tcustmers_dflc
    WHERE id EQ lv_customer.

    DATA(lo_container) = mo_context->get_message_container(  ).

    lo_container->add_message_text_only(
      EXPORTING
        iv_msg_type               = 'S'
        iv_msg_text               =  |Customer { lv_customer } deleted with success|
        iv_add_to_response_header = abap_true
    ).

  ENDMETHOD.


  METHOD customers_get_entity.

    "NAVEGAÇÃO
    DATA: ls_sale TYPE ycl_y1_sales_monitor_d_mpc=>ts_sale.
    DATA(lv_entityset) = io_tech_request_context->get_source_entity_set_name( ).

    IF lv_entityset = 'Sales'.

      io_tech_request_context->get_converted_source_keys(
      IMPORTING
        es_key_values = ls_sale ).

      SELECT SINGLE * FROM y1tsaleshdr_dflc
      INTO @DATA(ls_salehdr)
            WHERE id EQ @ls_sale-id.

      SELECT SINGLE *
      FROM y1tcustmers_dflc
      INTO CORRESPONDING FIELDS OF er_entity
      WHERE id EQ ls_salehdr-customer_id.

    ELSE.

      DATA: ls_entity TYPE ycl_y1_sales_monitor_d_mpc=>ts_customer.

      io_tech_request_context->get_converted_keys(
        IMPORTING
          es_key_values = ls_entity                 " Entity Key Values - converted
      ).

      SELECT SINGLE *
      FROM y1tcustmers_dflc
      INTO CORRESPONDING FIELDS OF er_entity
      WHERE id = ls_entity-id.

    ENDIF.

  ENDMETHOD.


  METHOD customers_get_entityset.

    "Where conditions = $filter
    DATA(lv_where) = io_tech_request_context->get_osql_where_clause_convert( ).

    "Count
    IF io_tech_request_context->has_count( ) = abap_true.

      SELECT COUNT(*)
      FROM y1tcustmers_dflc
      INTO @DATA(lv_count)
      WHERE (lv_where).

      es_response_context-count = lv_count.

    ELSE.

      "Fields Selection
      DATA(lt_select) = io_tech_request_context->get_select_with_mandtry_fields( ).

      "Order
      DATA: lv_db_orderby TYPE string.
      DATA(lt_orderby) = io_tech_request_context->get_orderby( ).

      LOOP AT lt_orderby REFERENCE INTO DATA(ls_orderby).

        IF ls_orderby->order EQ 'desc'.

          DATA(lv_sort_order) = 'DESCENDING'.
        ELSE.
          lv_sort_order = 'ASCENDING'.
        ENDIF.

        CONCATENATE lv_db_orderby
                    ls_orderby->property
                    lv_sort_order
         INTO lv_db_orderby SEPARATED BY space.

      ENDLOOP.

      "Paging
      DATA(lv_up_to) = is_paging-top + is_paging-skip.

      SELECT (lt_select)
      FROM y1tcustmers_dflc
      UP TO lv_up_to ROWS
      INTO CORRESPONDING FIELDS OF TABLE et_entityset
      WHERE (lv_where)
      ORDER BY (lv_db_orderby).

      "Skip
      IF is_paging-skip > 0.
        DELETE et_entityset FROM 1 TO is_paging-skip.
      ENDIF.

    ENDIF.

  ENDMETHOD.


  METHOD customers_update_entity.

    "Retrieve body data
    io_data_provider->read_entry_data(
          IMPORTING
            es_data = er_entity ).

    "OPCIONAL: select key fields
    DATA: er_customer TYPE ycl_y1_sales_monitor_d_mpc=>ts_customer.
    io_tech_request_context->get_converted_keys(
          IMPORTING
            es_key_values = er_customer  ).

    DATA: ls_customer TYPE y1tcustmers_dflc.

    MOVE-CORRESPONDING er_entity TO ls_customer.

    ls_customer-id = er_customer-id.

    UPDATE y1tcustmers_dflc FROM ls_customer.

    DATA(lo_container) = mo_context->get_message_container(  ).

    lo_container->add_message_text_only(
      EXPORTING
        iv_msg_type               = 'S'
        iv_msg_text               =  |Customer { ls_customer-id } Changed with Success|
        iv_add_to_response_header = abap_true
    ).

  ENDMETHOD.


  METHOD saleitems_get_entityset.

    DATA: ls_sale TYPE ycl_y1_sales_monitor_d_mpc=>ts_sale.

    DATA(lv_entityset) = io_tech_request_context->get_source_entity_set_name( ).

    IF lv_entityset = 'Sales'.

      io_tech_request_context->get_converted_source_keys(
      IMPORTING
        es_key_values = ls_sale ).

      SELECT *
      FROM y1tsalesitm_dflc
      INTO CORRESPONDING FIELDS OF TABLE et_entityset
      WHERE id EQ ls_sale-id.

    ENDIF.

  ENDMETHOD.


  METHOD sales_get_entity.

    DATA: ls_entity TYPE ycl_y1_sales_monitor_d_mpc=>ts_sale.

    io_tech_request_context->get_converted_keys(
    IMPORTING
      es_key_values = ls_entity
      ).

    SELECT SINGLE *
    FROM y1tsaleshdr_dflc
    INTO CORRESPONDING FIELDS OF er_entity
    WHERE id EQ ls_entity-id.

  ENDMETHOD.


  METHOD sales_get_entityset.

    "SELECT
    DATA(lt_select) = io_tech_request_context->get_select_with_mandtry_fields( ).

    "FILTER
    DATA(lv_where) = io_tech_request_context->get_osql_where_clause_convert( ).

    "Paging
    DATA(lv_up_to) = is_paging-top + is_paging-skip.

    "Navigation/Association
    DATA: ls_customer TYPE ycl_y1_sales_monitor_d_mpc=>ts_customer.
    DATA(lv_entityset) = io_tech_request_context->get_source_entity_set_name( ).

    IF lv_entityset = 'Customers'.

      "opcional: checking the navigation property, if there is more than one for the same origin/destination entity
      "READ TABLE IT_NAVIGATION_PATH
      "        WITH KEY NAV_PROP = 'vendas'
      "        TRANSPORTING NO FIELDS.

      io_tech_request_context->get_converted_source_keys(
      IMPORTING
        es_key_values = ls_customer ).

      SELECT (lt_select)
      FROM y1tsaleshdr_dflc
      UP TO lv_up_to ROWS
      INTO CORRESPONDING FIELDS OF TABLE et_entityset
      WHERE customer_id = ls_customer-id
        ORDER BY id.

    ELSE.

      SELECT (lt_select)
      FROM y1tsaleshdr_dflc
      UP TO lv_up_to ROWS
      INTO CORRESPONDING FIELDS OF TABLE et_entityset
      WHERE (lv_where)
      ORDER BY id .

    ENDIF.

    "Skip
    IF is_paging-skip > 0.
      DELETE et_entityset FROM 1 TO is_paging-skip.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
