namespace Qixas.Planogram.Utilities;

page 66124 "Planogram Store List"
{
    PageType = List;
    SourceTable = "Planogram Header";
    Caption = 'Planogram Stores';
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageID = "Planogram Store";
    Editable = false;
    SourceTableView = sorting(Code) order(descending) where(Status = const(Released));

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Code"; Rec."Code") { ToolTip = 'Specifies the code of the planogram.'; }
                field("Description"; Rec."Description") { ToolTip = 'Specifies the description of the planogram.'; }
                field("Effective Date"; Rec."Effective Date") { ToolTip = 'Specifies the effective date of the planogram.'; }
                field("Status"; Rec."Status") { ToolTip = 'Specifies the status of the planogram.'; }
            }
        }
    }
}
