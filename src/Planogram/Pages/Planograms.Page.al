namespace Qixas.Planogram.Utilities;
page 66120 "Planograms"
{
    PageType = List;
    SourceTable = "Planogram Header";
    Caption = 'Planograms';
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageID = Planogram;
    Editable = false;
    SourceTableView = sorting(Code) order(descending);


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
