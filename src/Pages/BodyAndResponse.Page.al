namespace BusinessUp.TL.Integrtion;
page 66105 "Body And Response"
{
    ApplicationArea = All;
    Caption = 'Connector Request Body And Response';
    PageType = Card;
    SourceTable = "Connector Logs";
    UsageCategory = None;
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
                    Caption = 'Request Body';
                    ToolTip = 'Specifies the value of the Request Body field.';
                    ApplicationArea = All;
                    MultiLine = true;
                    Width = 500;
                }
            }
            group(Other)
            {
                Caption = '';
                field(Response; vResponse)
                {
                    Caption = 'Response';
                    ToolTip = 'Specifies the value of the Response field.';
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
        ShowResponse();
    end;

    local procedure ShowBody()
    var
        InStream: InStream;
    begin
        Rec.CalcFields(Body);
        if Rec.Body.HasValue then begin
            Rec.Body.CreateInStream(InStream);
            InStream.Read(vBody);
        end;
    end;

    local procedure ShowResponse()
    var
        InStream: InStream;
    begin
        Rec.CalcFields(Response);
        if Rec.Response.HasValue then begin
            Rec.Response.CreateInStream(InStream);
            InStream.Read(vResponse);
        end;
    end;

    var
        vBody: Text;
        vResponse: Text;
}
