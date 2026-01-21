namespace Qixas.Planogram.Utilities;

page 66126 "Planogram Store Lines"
{
    PageType = ListPart;
    SourceTable = "Planogram Line";
    Caption = 'Planogram Lines';
    ApplicationArea = All;

    SourceTableView =
        SORTING("Store No.", "Sequence", "Line No.");

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Store No."; Rec."Store No.")
                {
                    ToolTip = 'LS Retail Store No.';
                    Editable = false;
                }
                field("Store Description"; Rec."Store Description")
                {
                    ToolTip = 'Store Name';
                    Editable = false;
                }
                field("Sequence"; Rec."Sequence") { ToolTip = 'Sequence'; }
                field("Print Label"; Rec."Print Label") { ToolTip = 'Indicates whether to print a label for this planogram line'; }
                field("Barcode"; Rec."Barcode")
                {
                    ToolTip = 'Barcode';
                    Editable = false;
                }
                field("SKU"; Rec."SKU")
                {
                    ToolTip = 'SKU';
                    Editable = false;
                }
                field("Retail Price"; Rec."Retail Price")
                {
                    ToolTip = 'Retail Price';
                    Editable = false;
                }
                field("Product Description"; Rec."Product Description")
                {
                    ToolTip = 'Product Description';
                    Editable = false;
                }
                field("Item Category Code"; Rec."Item Category Code")
                {
                    ToolTip = 'Specifies the item category code from the item card.';
                    Editable = false;
                }
                field("Notes"; Rec."Notes") { ToolTip = 'Notes'; }
            }
        }
    }

    procedure GetFilteredLines(var PlanogramLine: Record "Planogram Line")
    var
        SelectedLine: Record "Planogram Line";
        SelectionCount: Integer;
    begin
        // First check if user has selected specific lines
        CurrPage.SetSelectionFilter(SelectedLine);
        SelectionCount := SelectedLine.Count();

        // If user selected multiple lines (more than just the current row), use selection
        if SelectionCount > 1 then begin
            CurrPage.SetSelectionFilter(PlanogramLine);
            exit;
        end;

        // Otherwise use the current view (includes SetTableView filters)
        PlanogramLine.SetView(Rec.GetView(false));
    end;
}
