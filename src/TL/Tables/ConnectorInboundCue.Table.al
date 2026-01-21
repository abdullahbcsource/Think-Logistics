namespace Qixas.TL.Integrtion.Inbound;
table 66110 "Connector Inbound Cue"
{
    Caption = 'Connector Inbound Cue';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }

        field(2; "New Requests"; Integer)
        {
            Caption = 'New';
            FieldClass = FlowField;
            CalcFormula = count("Connector Inbound Log"
                where(Status = const(New)));
        }

        field(3; "Error Requests"; Integer)
        {
            Caption = 'Error';
            FieldClass = FlowField;
            CalcFormula = count("Connector Inbound Log"
                where(Status = const(Error)));
        }

        field(4; "Processed Requests"; Integer)
        {
            Caption = 'Processed';
            FieldClass = FlowField;
            CalcFormula = count("Connector Inbound Log"
                where(Status = const(Processed)));
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
