CLASS z2ui5_cl_demo_data DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS seed RAISING cx_static_check.
ENDCLASS.

CLASS z2ui5_cl_demo_data IMPLEMENTATION.
  METHOD seed.
    DATA row TYPE t100.
    row-sprsl = 'E'.
    row-arbgb = 'ZDEMO'.
    row-msgnr = '001'.
    row-text = 'Purchase order created'.
    INSERT t100 FROM row.
    row-msgnr = '002'.
    row-text = 'Delivery scheduled'.
    INSERT t100 FROM row.
    row-msgnr = '003'.
    row-text = 'Invoice posted'.
    INSERT t100 FROM row.
  ENDMETHOD.
ENDCLASS.
