page 66106 "Connector Inbound Log API"
{
    PageType = API;
    SourceTable = "Connector Inbound Log";
    APIPublisher = 'qixas';
    APIGroup = 'thinklogistics';
    APIVersion = 'v2.0';
    EntityName = 'inboundLog';
    EntitySetName = 'inboundLogs';
    DelayedInsert = true;
    ApplicationArea = All;
    Caption = 'Connector Inbound Log';

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(requestType; Rec."Request Type") { }

                field(payloadText; PayloadText)
                {
                    Caption = 'Payload';
                }
                field(externalReference; Rec."External Reference") { }
            }
        }
    }

    var
        PayloadText: Text;

    trigger OnAfterGetRecord()
    begin
        PayloadText := ReadBlob();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        WriteBlob(PayloadText);
        Rec.Status := Rec.Status::New;
    end;

    local procedure WriteBlob(TextValue: Text)
    var
        OutStream: OutStream;
    begin
        Clear(Rec."Payload");
        Rec."Payload".CreateOutStream(OutStream);
        OutStream.WriteText(TextValue);
    end;

    local procedure ReadBlob(): Text
    var
        InStream: InStream;
        Result: Text;
    begin
        Rec.CalcFields("Payload");
        if Rec."Payload".HasValue then begin
            Rec."Payload".CreateInStream(InStream);
            InStream.ReadText(Result);
        end;
        exit(Result);
    end;
}
