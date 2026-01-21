namespace Qixas.Planogram.Utilities;
page 66123 "Planogram"
{
    PageType = Document;
    SourceTable = "Planogram Header";
    Caption = 'Planogram';
    ApplicationArea = All;
    UsageCategory = Documents;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Code"; Rec."Code") { ToolTip = 'Specifies the code of the planogram.'; }
                field("Description"; Rec."Description") { ToolTip = 'Specifies the description of the planogram.'; }
                field("Effective Date"; Rec."Effective Date") { ToolTip = 'Specifies the effective date of the planogram.'; }
                field("Status"; Rec."Status") { Editable = false; ToolTip = 'Specifies the status of the planogram.'; }
                field("Store Filter"; Rec."Store Filter")
                {
                    ToolTip = 'Filter to limit the planogram to specific stores. Leave blank to show all stores.';

                    trigger OnValidate()
                    begin
                        UpdateLinesFilter();
                    end;
                }
                field("Item Category Filter"; Rec."Item Category Filter")
                {
                    ToolTip = 'Filter to limit the planogram to a specific item category. Leave blank to show all categories.';

                    trigger OnValidate()
                    begin
                        UpdateLinesFilter();
                    end;
                }
            }

            part(Lines; "Planogram Lines")
            {
                SubPageLink = "Planogram Code" = field(Code);
                //Editable = IsDraft;
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(AddItems)
            {
                Caption = 'Add Items';
                Image = NewItem;
                ToolTip = 'Add items to the planogram lines';
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    AddItemsReport: Report "Add Items to Planogram";
                begin
                    AddItemsReport.SetPlanogramCode(Rec.Code);
                    AddItemsReport.SetStoreNo(Rec."Store Filter");
                    AddItemsReport.RunModal();
                    CurrPage.Update(false);
                end;
            }
            action(ClearStoreFilter)
            {
                Caption = 'Clear Store Filter';
                Image = ClearFilter;
                ToolTip = 'Clears the store filter to show all stores';
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    Rec."Store Filter" := '';
                    Rec.Modify(true);
                    UpdateLinesFilter();
                end;
            }
            action(ClearCategoryFilter)
            {
                Caption = 'Clear Category Filter';
                Image = ClearFilter;
                ToolTip = 'Clears the item category filter to show all categories';
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    Rec."Item Category Filter" := '';
                    Rec.Modify(true);
                    UpdateLinesFilter();
                end;
            }
            action(PrepareLabels)
            {
                Caption = 'Prepare Labels';
                Image = Calculate;
                ToolTip = 'Validates planogram lines and marks valid lines for label printing.';
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    PreparePrintableLines();
                    Message('Label preparation completed.');
                end;
            }
            action(ValidateLines)
            {
                Caption = 'Validate Lines';
                ToolTip = 'Validates the planogram lines for required fields.';
                Image = Check;
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    ValidatePlanogram();
                    Message('Validation completed successfully.');
                end;
            }
            action(Release)
            {
                Caption = 'Release';
                Image = ReleaseDoc;
                Enabled = IsDraft;
                ToolTip = 'Releases the planogram for use.';
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Rec.Status := Rec.Status::Released;
                    Rec.Modify(true);
                    IsDraft := false;
                    CurrPage.Update(false);
                end;
            }
            action(Reopen)
            {
                Caption = 'Reopen';
                Image = ReOpen;
                Enabled = not IsDraft;
                ToolTip = 'Reopens the planogram for editing.';
                ApplicationArea = All;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                begin
                    Rec.Status := Rec.Status::Draft;
                    Rec.Modify(true);
                    IsDraft := true;
                    CurrPage.Update(false);
                end;
            }

        }
    }

    var
        IsDraft: Boolean;

    trigger OnAfterGetRecord()
    begin
        IsDraft := Rec.Status = Rec.Status::Draft;
        UpdateLinesFilter();
    end;

    local procedure UpdateLinesFilter()
    var
        PlanogramLine: Record "Planogram Line";
    begin
        PlanogramLine.Reset();
        PlanogramLine.SetRange("Planogram Code", Rec.Code);

        if Rec."Store Filter" <> '' then
            PlanogramLine.SetRange("Store No.", Rec."Store Filter");

        if Rec."Item Category Filter" <> '' then
            PlanogramLine.SetRange("Item Category Code", Rec."Item Category Filter");

        CurrPage.Lines.Page.SetTableView(PlanogramLine);
        CurrPage.Lines.Page.Update(false);
    end;

    local procedure ValidatePlanogram()
    var
        PlanogramLine: Record "Planogram Line";
    begin
        PlanogramLine.SetRange("Planogram Code", Rec.Code);
        PlanogramLine.SetRange("Print Label", true);

        if PlanogramLine.FindSet() then
            repeat
                if PlanogramLine."Store No." = '' then
                    Error('Store No. missing on line %1', PlanogramLine."Line No.");

                if PlanogramLine."Sequence" = 0 then
                    Error('Sequence missing on line %1', PlanogramLine."Line No.");
            until PlanogramLine.Next() = 0;
    end;

    local procedure PreparePrintableLines()
    var
        PlanogramLine: Record "Planogram Line";
        ValidCount: Integer;
        InvalidCount: Integer;
    begin
        ValidCount := 0;
        InvalidCount := 0;

        // Get the currently filtered lines from the subpage (respects all user-applied filters)
        CurrPage.Lines.Page.GetFilteredLines(PlanogramLine);

        if PlanogramLine.FindSet(true) then
            repeat
                // Reset first
                PlanogramLine."Print Label" := false;

                if IsLinePrintable(PlanogramLine) then begin
                    PlanogramLine."Print Label" := true;
                    ValidCount += 1;
                end else
                    InvalidCount += 1;

                PlanogramLine.Modify(true);
            until PlanogramLine.Next() = 0;

        Message(
            'Prepare Labels completed.\%1 valid lines marked for printing.\%2 lines skipped.',
            ValidCount,
            InvalidCount);
    end;

    local procedure IsLinePrintable(var PlanogramLine: Record "Planogram Line"): Boolean
    begin
        if PlanogramLine."Store No." = '' then
            exit(false);

        if PlanogramLine.Sequence <= 0 then
            exit(false);

        if (PlanogramLine.Barcode = '') and (PlanogramLine.SKU = '') then
            exit(false);

        exit(true);
    end;


}
