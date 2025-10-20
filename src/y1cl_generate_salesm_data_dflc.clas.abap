CLASS y1cl_generate_salesm_data_dflc DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS y1cl_generate_salesm_data_dflc IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    TYPES: ty_t_customers TYPE TABLE OF y1tcustmers_dflc WITH DEFAULT KEY.

    DATA(lt_customers) = VALUE ty_t_customers(
                                ( id = 1
                                  name = 'Davi'
                                  phone = 1
                                  email = 'davi@gmail.com'
                                  uf = 'CE' )

                                 ( id = 2
                                  name = 'Bia'
                                  phone = 2
                                  email = 'bia@hotmail.com'
                                  uf = 'CE' )
                                 ( id = 3
                                  name = 'Jesse'
                                  phone = 3
                                  email = 'jeg@gmail.com'
                                  uf = 'CE' )

                                 ( id = 4
                                  name = 'Carol'
                                  phone = 4
                                  email = 'jegrol@gmail.com'
                                  uf = 'CE' )
                                   ).

    MODIFY  y1tcustmers_dflc FROM TABLE lt_customers.

    IF sy-subrc IS INITIAL.
      COMMIT WORK AND WAIT.
    ENDIF.

    out->write_data( lt_customers ).

    TYPES: ty_t_sales TYPE TABLE OF y1tsaleshdr_dflc WITH DEFAULT KEY.

    DATA(lt_sales) = VALUE ty_t_sales(
                                ( id = 1
                                  creation_date = sy-datum
                                  description = 'Notebook'
                                  customer_id = 1
                                  net_value   = 10
                                  currency    = 'BRL'
                                  created_by  = sy-uname )

                                 ( id = 2
                                   creation_date = sy-datum
                                   description = 'Notebook 2'
                                   customer_id = 1
                                   net_value   = 100
                                   currency    = 'BRL'
                                   created_by  = sy-uname )

                                 ( id = 3
                                   creation_date = sy-datum
                                   description = 'Iphone 2'
                                   customer_id = 2
                                   net_value   = 200
                                   currency    = 'BRL'
                                   created_by  = sy-uname ) ).

    MODIFY  y1tsaleshdr_dflc FROM TABLE lt_sales.

    IF sy-subrc IS INITIAL.
      COMMIT WORK AND WAIT.
    ENDIF.

    out->write_data( lt_sales ).


    TYPES: ty_t_salesitem TYPE TABLE OF y1tsalesitm_dflc WITH DEFAULT KEY.

    DATA(lt_salesitem) = VALUE ty_t_salesitem(
                                ( id = 1
                                  item = 1
                                  material  = 1
                                  quantity  = 1
                                  unit      = 'UN'
                                  net_value = 5 )

                                 ( id = 1
                                  item = 2
                                  material  = 2
                                  quantity  = 2
                                  unit      = 'UN'
                                  net_value = 5 )

                                  ( id = 2
                                  item = 1
                                  material  = 2
                                  quantity  = 2
                                  unit      = 'UN'
                                  net_value = 100 )

                                  ( id = 3
                                  item = 1
                                  material  = 2
                                  quantity  = 2
                                  unit      = 'UN'
                                  net_value = 200 ) ).

    MODIFY  y1tsalesitm_dflc FROM TABLE lt_salesitem.

    IF sy-subrc IS INITIAL.
      COMMIT WORK AND WAIT.
    ENDIF.

    out->write_data( lt_salesitem ).

  ENDMETHOD.

ENDCLASS.
