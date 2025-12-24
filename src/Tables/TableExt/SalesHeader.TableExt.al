namespace BusinessUp.TL.Integrtion;

using Microsoft.Sales.Document;

tableextension 66102 "Sales Header" extends "Sales Header"
{
    fields
    {
        // Add changes to table fields here
        field(66100; "Synced with Warehouse"; Boolean)
        {
            DataClassification = CustomerContent;

        }
        field(66101; "Synced Time"; DateTime)
        {
            DataClassification = CustomerContent;
        }
        field(66102; "TL ID"; Text[50])
        {
            DataClassification = CustomerContent;
        }
    }
}