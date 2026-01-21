namespace Qixas.Planogram.Utilities;

using System.Integration.Excel;

page 66122 "Planogram Lines"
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
                }
                field("Store Description"; Rec."Store Description")
                {
                    ToolTip = 'Store Name';
                    Editable = false;
                }
                field("Sequence"; Rec."Sequence") { ToolTip = 'Sequence'; }
                field("Print Label"; Rec."Print Label") { ToolTip = 'Indicates whether to print a label for this planogram line'; }
                field("Barcode"; Rec."Barcode") { ToolTip = 'Barcode'; }
                field("SKU"; Rec."SKU") { ToolTip = 'SKU'; }
                field("Retail Price"; Rec."Retail Price") { ToolTip = 'Retail Price'; }
                field("Product Description"; Rec."Product Description")
                {
                    ToolTip = 'Product Description';
                    Editable = false;
                }
                field("Item Category Code"; Rec."Item Category Code")
                {
                    ToolTip = 'Specifies the item category code from the item card.';
                }
                field("Notes"; Rec."Notes") { ToolTip = 'Notes'; }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(EditInExcel)
            {
                Caption = 'Edit in Excel';
                Image = Excel;
                ToolTip = 'Open the planogram lines in Excel for bulk editing';
                ApplicationArea = All;
                Visible = true;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    EditinExcel: Codeunit "Edit in Excel";
                    EditinExcelFilters: Codeunit "Edit in Excel Filters";
                begin
                    EditinExcelFilters.AddFieldV2('Planogram_x0020_Code', Enum::"Edit in Excel Filter Type"::Equal, Rec."Planogram Code", Enum::"Edit in Excel Edm Type"::"Edm.String");
                    EditinExcel.EditPageInExcel(
                        CopyStr('Planogram Lines', 1, 240),
                        Page::"Planogram Lines",
                        EditinExcelFilters,
                        '');
                end;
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
