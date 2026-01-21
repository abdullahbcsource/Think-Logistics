page 66107 "Connector Inbound Logs"
{
    PageType = List;
    SourceTable = "Connector Inbound Log";
    InsertAllowed = false;
    ModifyAllowed = false;
    UsageCategory = Administration;
    // Editable = false;
    ApplicationArea = All;
    Caption = 'Connector Inbound Logs';

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Request Type"; Rec."Request Type") { ToolTip = 'Request Type'; }
                field("External Reference"; Rec."External Reference") { ToolTip = 'External Reference'; }
                field("Status"; Rec."Status") { ToolTip = 'Status of the log entry.'; }
                field("Error Message"; Rec."Error Message") { ToolTip = 'Error Message if any.'; }
            }
        }

    }
    actions
    {
        area(Processing)
        {
            action("Show Payload")
            {
                ToolTip = 'Show Inbound Log Payload';
                Image = ShowSelected;
                RunObject = page "Connector Inbound Log";
                RunPageLink = "Entry No." = field("Entry No.");
            }
            action("Process Sales Inbound Log")
            {
                Caption = 'Process Sales Inbound Log';
                ApplicationArea = All;
                Image = LogSetup;
                ToolTip = 'Process Sales Inbound Log';
                trigger OnAction()
                var
                    ConnectorInboundProcesser: Codeunit "Connector Inbound Processer";
                begin
                    ConnectorInboundProcesser.ProcessInboundSalesRequests();
                end;
            }
            action("Process Purch Inbound Log")
            {
                Caption = 'Process Purch Inbound Log';
                ApplicationArea = All;
                Image = LogSetup;
                ToolTip = 'Process Purch Inbound Log';
                trigger OnAction()
                var
                    ConnectorInboundProcesser: Codeunit "Connector Inbound Processer";
                begin
                    ConnectorInboundProcesser.ProcessInboundPurchaseRequests();
                end;
            }
            action("Process Inbound Inventory")
            {
                Caption = 'Process Inbound Inventory';
                ApplicationArea = All;
                Image = LogSetup;
                ToolTip = 'Process Inbound Inventory';
                trigger OnAction()
                var
                    ConnectorInboundProcesser: Codeunit "Connector Inbound Processer";
                begin
                    ConnectorInboundProcesser.ProcessInboundInventoryRequests();
                end;
            }
        }
        area(Promoted)
        {
            actionref(ShowPayloadPromoted; "Show Payload")
            {
            }
            actionref(GetInboundLogPromoted; "Process Sales Inbound Log")
            { }
            actionref(GetPurchInboundLogPromoted; "Process Purch Inbound Log")
            { }
            actionref(ProcessInboundInventoryPromoted; "Process Inbound Inventory")
            { }
        }
    }


    var
        PayloadText: Text;

    trigger OnAfterGetRecord()
    begin
        PayloadText := ReadBlob();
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
