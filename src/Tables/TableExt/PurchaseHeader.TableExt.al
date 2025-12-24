namespace BusinessUp.TL.Integrtion;


using Microsoft.Purchases.Document;

tableextension 66104 "Purchase Header" extends "Purchase Header"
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