namespace Qixas.TL.Integrtion.Inbound;
enum 66104 "Inbound Request Status"
{
    Extensible = true;
    value(0; New)
    {
        Caption = 'New';
    }
    value(1; Processed)
    {
        Caption = 'Processed';
    }
    value(2; Error)
    {
        Caption = 'Error';
    }
}
