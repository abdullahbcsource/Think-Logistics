namespace Qixas.TL.Integrtion;
page 66104 "Connector Logs"
{
    ApplicationArea = All;
    Caption = 'Think Logistics Connector Logs';
    PageType = List;
    SourceTable = "Connector Logs";
    UsageCategory = Lists;
    InsertAllowed = false;
    ModifyAllowed = false;
    Editable = false;
    SourceTableView = sorting("No.") order(descending);

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(Status; Rec.Status)
                {
                    ToolTip = 'Specifies the value of the Status field.';
                }
                field("Request Type"; Rec."Request Type")
                {
                    ToolTip = 'Specifies the value of the Request Type field.', Comment = '%';
                }
                field("Request URL"; Rec."Request URL")
                {
                    ToolTip = 'Specifies the value of the Request URL field.';
                }
                field("Call Date Time"; Rec."Call Date Time")
                {
                    ToolTip = 'Specifies the value of the Call Date Time field.';
                }
                field("User ID"; Rec."User ID")
                {
                    ToolTip = 'Specifies the value of the User ID field.';
                }
                field(SystemCreatedAt; Rec.SystemCreatedAt)
                {
                    ToolTip = 'Specifies the value of the SystemCreatedAt field.';
                }
                field(SystemModifiedAt; Rec.SystemModifiedAt)
                {
                    ToolTip = 'Specifies the value of the SystemModifiedAt field.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Show Request Body & Response")
            {
                ToolTip = 'Show Request Body & Response';
                Image = ShowSelected;
                RunObject = page "Connector Outbound Logs";
                RunPageLink = "No." = field("No.");
            }
            action("Delete 14 Days Old Logs")
            {
                ToolTip = 'Delete 14 Days old logs';
                Image = DeleteAllBreakpoints;
                trigger OnAction()
                var
                    ConnectorMgmt: Codeunit "Connector Mgmt";
                begin
                    ConnectorMgmt.Delete14DaysOldData();
                end;
            }
        }
    }
}
