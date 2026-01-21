namespace Qixas.Planogram.Utilities;

using Qixas.Planogram.Utilities;
table 66121 "Planogram Line"
{
    Caption = 'Planogram Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Planogram Code"; Code[20])
        {
            TableRelation = "Planogram Header".Code;
        }

        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
        }

        field(3; "Store No."; Code[20])
        {
            Caption = 'Store No.';
            ToolTip = 'LS Retail Store No.';
            //TableRelation = "LSC Store"."No.";
            //FieldClass = FlowField;
            //CalcFormula = lookup("Planogram Header"."Store Filter" where("Code" = field("Planogram Code")));
        }

        field(4; "Sequence"; Decimal)
        {
            Caption = 'Sequence';
            DecimalPlaces = 0 : 5;
        }

        field(5; "Print Label"; Boolean)
        {
            Caption = 'Print Label';
            trigger OnValidate()
            begin
                TestField("Store No.");
                if Sequence < 0 then
                    Error('Sequence must be greater than or equal to zero before printing a label.');
                if (Barcode = '') then
                    if (SKU = '') then
                        Error('Barcode OR SKU must be filled in before printing a label.');

            end;
        }

        field(6; "Barcode"; Code[50])
        {
            Caption = 'Barcode';
        }

        field(7; "SKU"; Code[50])
        {
            Caption = 'SKU';
        }

        field(8; "Retail Price"; Decimal)
        {
            Caption = 'Retail Price';
        }

        field(9; "Product Description"; Text[100])
        {
            Caption = 'Product Description';
        }

        field(10; "Notes"; Text[250])
        {
            Caption = 'Notes';
        }

        field(11; "Product Status"; Code[20])
        {
            Caption = 'Product Status';
        }

        field(12; "Size"; Text[30])
        {
            Caption = 'Size';
        }

        field(13; "Category"; Code[20])
        {
            Caption = 'Category';
        }

        field(14; "Category Description"; Text[100])
        {
            Caption = 'Category Description';
        }
    }

    keys
    {
        key(PK; "Planogram Code", "Line No.")
        {
            Clustered = true;
        }
        key(PK2; "Planogram Code", "Store No.", "Line No.")
        {
            //  MaintainSQLIndex = true;
        }

        key(PrintKey; "Planogram Code", "Store No.", "Sequence", "Line No.")
        {
            MaintainSQLIndex = true;
        }
    }

    trigger OnInsert()
    begin
        EnsureLineNo();
    end;


    local procedure EnsureLineNo()
    var
        Line: Record "Planogram Line";
        PlanogramHeader: Record "Planogram Header";

    begin
        if "Line No." <> 0 then
            exit;

        Line.SetRange("Planogram Code", "Planogram Code");
        if Line.FindLast() then
            "Line No." := Line."Line No." + 10000
        else
            "Line No." := 10000;
        PlanogramHeader.Get("Planogram Code");
        "Store No." := PlanogramHeader."Store Filter";

    end;
}
