namespace Qixas.TL.Integrtion.Inbound;
using Qixas.TL.Integrtion;
table 66102 "Connector Inbound Log"
{
    Caption = 'Connector Inbound Log';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
        }

        field(2; "Request Type"; Enum "Request Type")
        {
            Caption = 'Request Type';
        }

        field(3; "Payload"; Blob)
        {
            Caption = 'Payload';
            Subtype = Memo;
        }

        field(4; "Inserted At"; DateTime)
        {
            Caption = 'Inserted At';
            Editable = false;
        }

        field(5; "Status"; Enum "Inbound Request Status")
        {
            Caption = 'Status';
        }

        field(6; "Error Message"; Text[2048])
        {
            Caption = 'Error Message';
        }

        field(7; "External Reference"; Text[100])
        {
            Caption = 'External Reference';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        "Inserted At" := CurrentDateTime;
    end;
}
