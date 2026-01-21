namespace Qixas.Planogram.Utilities;
table 66120 "Planogram Header"
{
    Caption = 'Planogram Header';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Planogram Code';
        }

        field(2; "Description"; Text[100])
        {
            Caption = 'Description';
        }

        field(3; "Effective Date"; Date)
        {
            Caption = 'Effective Date';
        }

        field(4; "Status"; Enum "Planogram Status")
        {
            Caption = 'Status';
        }

        field(5; "Store Filter"; Code[20])
        {
            Caption = 'Store Filter';
            TableRelation = "LSC Store"."No.";
        }
    }

    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }
}
