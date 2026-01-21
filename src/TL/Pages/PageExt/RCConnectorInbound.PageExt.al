pageextension 66108 "RC Connector Inbound" extends "Business Manager Role Center"
{
    layout
    {
        addlast(rolecenter)
        {
            part(InboundCues; "Connector Inbound Cue")
            {
                ApplicationArea = All;
            }
        }
    }
}
