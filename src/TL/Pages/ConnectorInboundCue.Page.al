namespace Qixas.TL.Integrtion;
using Qixas.TL.Integrtion.Inbound;
page 66109 "Connector Inbound Cue"
{
    PageType = CardPart;
    SourceTable = "Connector Inbound Cue";
    Caption = 'Inbound Processing';
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            cuegroup(Inbound)
            {
                field("New Requests"; Rec."New Requests")
                {
                    DrillDownPageId = "Connector Inbound Logs";
                    ApplicationArea = All;
                    ToolTip = 'Unprocssed Request';
                }

                field("Error Requests"; Rec."Error Requests")
                {
                    DrillDownPageId = "Connector Inbound Logs";
                    ApplicationArea = All;
                    Style = Attention;
                    ToolTip = 'Requests with Error Status';
                }

                field("Processed Requests"; Rec."Processed Requests")
                {
                    DrillDownPageId = "Connector Inbound Logs";
                    ApplicationArea = All;
                    ToolTip = 'Processed Requests';
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}
