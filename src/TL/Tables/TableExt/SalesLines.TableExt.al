namespace Qixas.TL.Integrtion;

using Microsoft.Sales.Document;

tableextension 66105 "Sales Lines" extends "Sales Line"
{
    fields
    {
        field(66100; "Synced with Warehouse"; Boolean)
        {
            DataClassification = CustomerContent;

        }
        field(66101; "Shipped from Warehouse"; Boolean)
        {
            DataClassification = CustomerContent;
        }
    }
}