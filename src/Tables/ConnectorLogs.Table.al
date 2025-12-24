namespace BusinessUp.TL.Integrtion;
table 66103 "Connector Logs"
{
    Caption = 'Connector Logs';
    DrillDownPageId = "Connector Logs";
    LookupPageId = "Connector Logs";
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer)
        {
            Caption = 'No.';
            AutoIncrement = true;
        }
        field(2; "User ID"; Text[200])
        {
            Caption = 'User ID';
        }
        field(3; "Call Date Time"; DateTime)
        {
            Caption = 'Call Date Time';
        }
        field(4; Body; Blob)
        {
            Caption = 'Body';
        }
        field(5; Response; Blob)
        {
            Caption = 'Response';
        }
        field(6; "Request URL"; Text[500])
        {
            Caption = 'Request URL';
        }
        field(7; Status; Enum "Request Status")
        {
            Caption = 'Status';
        }
        field(8; "Request Type"; Enum "Request Type")
        {
            DataClassification = ToBeClassified;
        }
    }
    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}
