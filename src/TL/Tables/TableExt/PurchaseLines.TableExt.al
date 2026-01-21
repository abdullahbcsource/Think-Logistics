namespace Qixas.TL.Integrtion;

using Microsoft.Purchases.Document;

tableextension 66106 "Purchase Lines" extends "Purchase Line"
{
    fields
    {
        field(66100; "Synced with Warehouse"; Boolean)
        {
            DataClassification = CustomerContent;

        }
        field(66101; "Received In Warehouse"; Boolean)
        {
            DataClassification = CustomerContent;
        }
    }
}