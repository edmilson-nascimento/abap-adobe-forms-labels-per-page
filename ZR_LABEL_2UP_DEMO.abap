*&---------------------------------------------------------------------*
*& Report ZR_LABEL_2UP_DEMO
*&---------------------------------------------------------------------*
*& Demo: print N labels on A6 sheets that hold 2 labels each ("2-up").
*&
*& The trick is NOT in the ABAP: the program builds one internal table
*& with all labels and calls the Adobe Form ONCE. The form has two
*& content areas on the master page (top / bottom label) and a label
*& subform that repeats per table row and flows from one content area
*& to the next.
*&
*& The print mode lets you compare both approaches with the same form:
*&   P_ONCE  one call for all labels  -> 2 labels per sheet (solution)
*&   P_EACH  one call per label       -> 1 label per sheet  (problem)
*&
*& Objects:
*&   ZAF_LABEL_2UP_DEMO  Adobe Form (A6, 2 content areas), built on the
*&                       interface of the standard test form FP_TEST_00
*&   No DDIC objects and no business data: label texts are generated.
*&
*& TODO(FP_TEST_00): confirm in SFP the table type and the name of the
*& text-lines parameter of the FP_TEST_00 interface, then adjust
*& TT_LABELS, BUILD_LABELS and CALL_FORM (marked below).
*&---------------------------------------------------------------------*
REPORT zr_label_2up_demo.

SELECTION-SCREEN BEGIN OF BLOCK b01 WITH FRAME TITLE TEXT-b01.
  PARAMETERS p_qty  TYPE i DEFAULT 3.
  PARAMETERS p_form TYPE fpname DEFAULT 'ZAF_LABEL_2UP_DEMO'.
SELECTION-SCREEN END OF BLOCK b01.

SELECTION-SCREEN BEGIN OF BLOCK b02 WITH FRAME TITLE TEXT-b02.
  PARAMETERS p_once RADIOBUTTON GROUP mode DEFAULT 'X'.
  PARAMETERS p_each RADIOBUTTON GROUP mode.
SELECTION-SCREEN END OF BLOCK b02.

*----------------------------------------------------------------------*
CLASS lcl_label_printer DEFINITION FINAL.
  PUBLIC SECTION.
    " TODO(FP_TEST_00): table type of the text-lines parameter
    TYPES tt_labels TYPE tline_tab.

    METHODS constructor
      IMPORTING iv_qty      TYPE i
                iv_form     TYPE fpname
                iv_one_call TYPE abap_bool.

    METHODS run.

  PRIVATE SECTION.
    DATA mv_qty      TYPE i.
    DATA mv_form     TYPE fpname.
    DATA mv_one_call TYPE abap_bool.
    DATA mv_fm_name  TYPE funcname.

    METHODS build_labels
      RETURNING VALUE(rt_labels) TYPE tt_labels.

    METHODS open_job
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS call_form
      IMPORTING it_labels    TYPE tt_labels
      RETURNING VALUE(rv_ok) TYPE abap_bool.

    METHODS close_job.
ENDCLASS.

*----------------------------------------------------------------------*
CLASS lcl_label_printer IMPLEMENTATION.

  METHOD constructor.
    mv_qty      = iv_qty.
    mv_form     = iv_form.
    mv_one_call = iv_one_call.
  ENDMETHOD.

  METHOD run.
    DATA(lt_labels) = build_labels( ).

    TRY.
        CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
          EXPORTING
            i_name     = mv_form
          IMPORTING
            e_funcname = mv_fm_name.
      CATCH cx_fp_api INTO DATA(lx_fp_api).
        MESSAGE lx_fp_api TYPE 'S' DISPLAY LIKE 'E'.
        RETURN.
    ENDTRY.

    IF open_job( ) = abap_false.
      RETURN.
    ENDIF.

    IF mv_one_call = abap_true.
      " Solution: ONE call for all labels -> the form paginates 2 per sheet
      call_form( lt_labels ).
    ELSE.
      " Problem: one call per label -> every call starts a new sheet
      LOOP AT lt_labels INTO DATA(ls_label).
        IF call_form( VALUE #( ( ls_label ) ) ) = abap_false.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDIF.

    close_job( ).
  ENDMETHOD.

  METHOD build_labels.
    " One table row per physical label: quantity becomes data, not copies.
    " The form decides where each row lands (top or bottom of the sheet).
    " TODO(FP_TEST_00): text field of the line type
    DO mv_qty TIMES.
      APPEND VALUE #( tdline = |DEMO-{ sy-index WIDTH = 4 ALIGN = RIGHT PAD = '0' }| )
        TO rt_labels.
    ENDDO.
  ENDMETHOD.

  METHOD open_job.
    DATA ls_outputparams TYPE sfpoutputparams.

    " Print dialog lets the user pick device / preview.
    " Copies stay at 1: the label quantity is already in the data.
    ls_outputparams-nodialog = abap_false.
    ls_outputparams-copies   = 1.

    CALL FUNCTION 'FP_JOB_OPEN'
      CHANGING
        ie_outputparams = ls_outputparams
      EXCEPTIONS
        cancel          = 1
        usage_error     = 2
        system_error    = 3
        internal_error  = 4
        OTHERS          = 5.
    IF sy-subrc = 1.
      RETURN.                                " user cancelled the dialog
    ELSEIF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE 'S' NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    rv_ok = abap_true.
  ENDMETHOD.

  METHOD call_form.
    DATA ls_docparams TYPE sfpdocparams.

    ls_docparams-langu = sy-langu.

    " TODO(FP_TEST_00): parameter name of the text-lines table
    CALL FUNCTION mv_fm_name
      EXPORTING
        /1bcdwb/docparams = ls_docparams
        it_labels         = it_labels
      EXCEPTIONS
        usage_error       = 1
        system_error      = 2
        internal_error    = 3
        OTHERS            = 4.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE 'S' NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 DISPLAY LIKE 'E'.
      RETURN.
    ENDIF.

    rv_ok = abap_true.
  ENDMETHOD.

  METHOD close_job.
    CALL FUNCTION 'FP_JOB_CLOSE'
      EXCEPTIONS
        usage_error    = 1
        system_error   = 2
        internal_error = 3
        OTHERS         = 4.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE 'S' NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 DISPLAY LIKE 'E'.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

*----------------------------------------------------------------------*
AT SELECTION-SCREEN.
  IF p_qty NOT BETWEEN 1 AND 99.
    MESSAGE 'Number of labels must be between 1 and 99' TYPE 'E'.
  ENDIF.

START-OF-SELECTION.
  NEW lcl_label_printer( iv_qty      = p_qty
                         iv_form     = p_form
                         iv_one_call = p_once )->run( ).
