namespace Qixas.TL.Integrtion;
using Qixas.TL.Integrtion.Inbound;
page 66108 "Connector Inbound Log"
{
    ApplicationArea = All;
    Caption = 'Connector Inbound Log';
    PageType = Card;
    SourceTable = "Connector Inbound Log";
    UsageCategory = None;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(content)
        {
            group(General)
            {
                Caption = '';
                field(Body; vBody)
                {
                    Caption = 'Payload';
                    ToolTip = 'Payload recceived from Think Logistics.';
                    ApplicationArea = All;
                    MultiLine = true;
                    Width = 500;
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ShowBody();
    end;

    local procedure ShowBody()
    var
        InStream: InStream;
    begin
        Rec.CalcFields(Payload);
        if Rec.Payload.HasValue then begin
            Rec.Payload.CreateInStream(InStream);
            InStream.Read(vBody);
        end;
    end;

    var
        vBody: Text;
}
