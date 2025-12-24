namespace BusinessUp.TL.Integrtion;
enum 66101 "Request Status"
{
    Extensible = true;

    value(0; Success)
    {
        Caption = 'Success';
    }
    value(1; Failed)
    {
        Caption = 'Failed';
    }
    value(2; "Not Sent")
    {
        Caption = 'Not Sent';
    }
}
