namespace BusinessUp.TL.Integrtion;

using BusinessUp.TL.Integrtion;
using System.Utilities;
using Microsoft.Inventory.Transfer;
using Microsoft.Inventory.Item;
using Microsoft.Sales.Document;
using Microsoft.Sales.Customer;
using Microsoft.Purchases.Document;
using Microsoft.Purchases.Vendor;

codeunit 66100 "Connector Mgmt"
{
    //[NonDebuggable]
    procedure GetAccessToken(var ConnectorSetup: Record "Connector Setup")
    var
        HTTPClient: HttpClient;
        HttpResponse: HttpResponseMessage;
        HttpRequest: HttpRequestMessage;
        JsonObject: JsonObject;
        JToken: JsonToken;
        Content: HttpContent;
        Headers: HttpHeaders;
        Body: Text;
        ResponseText: Text;
        AccessToken: Text;
    begin
        ConnectorSetup.Get();
        ConnectorSetup.CheckSetup();

        JsonObject.Add('Login', ConnectorSetup."Login");
        JsonObject.Add('Password', ConnectorSetup."Password");
        JsonObject.Add('ClientType', 'W');
        JsonObject.WriteTo(Body);

        Content.WriteFrom(Body);
        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');

        HttpRequest.Method := 'POST';
        HttpRequest.Content := Content;
        HttpRequest.SetRequestUri(ConnectorSetup."Base URL" + ConnectorSetup."Access Token URL");

        HTTPClient.Send(HttpRequest, HttpResponse);
        HttpResponse.Content().ReadAs(ResponseText);

        InsertLogs(Enum::"Request Type"::AccessToken, Body, HttpResponse, HttpResponse.HttpStatusCode, ConnectorSetup."Access Token URL");

        if not HttpResponse.IsSuccessStatusCode() then
            Error('Failed to retrieve access token');

        JsonObject.ReadFrom(ResponseText);
        JsonObject.Get('Token', JToken);
        JToken.WriteTo(AccessToken);
        AccessToken := DelChr(AccessToken, '=', '"');

        if AccessToken = '' then
            Error('Access token not returned from API');

        ConnectorSetup."Access Token" := CopyStr(AccessToken, 1, MaxStrLen(ConnectorSetup."Access Token"));
        ConnectorSetup."Access Token Expires On" := CurrentDateTime() + 7100000;
        ConnectorSetup."Access Token Created On" := CurrentDateTime();
        ConnectorSetup.Modify(true);
    end;

    procedure PostDataTo3PL(Payload: Text; RequestType: Enum "Request Type"; var ResponseText: Text[50]): Boolean
    var
        ConnectorSetup: Record "Connector Setup";
        HttpClient: HttpClient;
        HttpResponse: HttpResponseMessage;
        Content: HttpContent;
        Headers: HttpHeaders;
        JsonObject: JsonObject;
        JToken: JsonToken;
        RelativeUrl: Text;
        FullUrl: Text[250];
        ErrorRespoonse: Text;
    begin
        ConnectorSetup.Get();
        ConnectorSetup.TestField("Base URL");
        ConnectorSetup.TestField("Access Token");
        ConnectorSetup.TestField("Store Code");

        RelativeUrl := GetApiRelativeUrl(RequestType, ConnectorSetup."Store Code");
        FullUrl := ConnectorSetup."Base URL" + RelativeUrl;
        //Access Token
        if ConnectorSetup."Access Token Expires On" < CurrentDateTime() then
            GetAccessToken(ConnectorSetup);
        // Auth
        Headers := HttpClient.DefaultRequestHeaders;
        Headers.Remove('Authorization');
        Headers.Add('Authorization', 'Bearer ' + ConnectorSetup."Access Token");

        // Body
        Content.WriteFrom(Payload);
        Content.GetHeaders(Headers);
        Headers.Remove('Content-Type');
        Headers.Add('Content-Type', 'application/json');

        // Send
        HttpClient.Post(FullUrl, Content, HttpResponse);

        InsertLogs(RequestType, Payload, HttpResponse, HttpResponse.HttpStatusCode, FullUrl);
        if HttpResponse.IsSuccessStatusCode then begin
            HttpResponse.Content.ReadAs(ResponseText);
            ResponseText := this.StripOuterQuotes(ResponseText);
        end;
        if (not HttpResponse.IsSuccessStatusCode()) and (GuiAllowed) then begin
            HttpResponse.Content.ReadAs(ErrorRespoonse);
            JsonObject.ReadFrom(ErrorRespoonse);
            JsonObject.Get('Message', JToken);
            JToken.WriteTo(ErrorRespoonse);
            ErrorRespoonse := this.StripOuterQuotes(ErrorRespoonse);
            Message('%1:%2', 'Error', ErrorRespoonse);
        end;

        exit(HttpResponse.IsSuccessStatusCode());

    end;

    procedure GetApiRelativeUrl(RequestType: Enum "Request Type"; StoreCode: Text[20]): Text
    var
        ConnectorSetup: Record "Connector Setup";
    begin
        ConnectorSetup.Get();
        case RequestType of
            RequestType::AccessToken:
                exit(ConnectorSetup."Access Token");
            RequestType::InventoryPost:
                exit(ConnectorSetup."Inventory Endpoint" + StoreCode);
            RequestType::SalesOrder:
                exit(ConnectorSetup."Sales/Transfer Endpoint" + StoreCode);
            RequestType::PurchaseOrder:
                exit(ConnectorSetup."Purchase Endpoint" + StoreCode);
            RequestType::TransferOrder:
                exit(ConnectorSetup."Sales/Transfer Endpoint" + StoreCode);
        end;
    end;

    procedure SelectJsonToken(JObject: JsonObject; Path: Text; Type: Text): Variant
    var
        JToken: JsonToken;
    begin
        if JObject.SelectToken(Path, JToken) then
            case Type of
                'Text':
                    if NOT JToken.AsValue().IsNull() then
                        exit(JToken.AsValue().AsText());
                'Integer':
                    if NOT JToken.AsValue().IsNull() then
                        exit(JToken.AsValue().AsInteger());
                'BigInteger':
                    if NOT JToken.AsValue().IsNull() then
                        exit(JToken.AsValue().AsBigInteger());
                'Decimal':
                    if NOT JToken.AsValue().IsNull() then
                        exit(JToken.AsValue().AsDecimal());
                'Boolean':
                    if NOT JToken.AsValue().IsNull() then
                        exit(JToken.AsValue().AsBoolean());
            end;
    end;

    procedure GetValue(JToken: JsonToken; ParamString: Text; Type: Text): Variant
    var
        JObject: JsonObject;
    begin
        JObject := JToken.AsObject();
        exit(SelectJsonToken(JObject, ParamString, Type));
    end;

    procedure Delete14DaysOldData()
    var
        ConnectorLogs: Record "Connector Logs";
        XDaysOldDate: DateTime;
    begin
        XDaysOldDate := CreateDateTime((Today - 14), 0T);
        ConnectorLogs.SetFilter(SystemCreatedAt, '..%1', XDaysOldDate);
        ConnectorLogs.DeleteAll();
    end;

    procedure InsertLogs(RequestType: Enum "Request Type";
                                          Body: Text;
                                          vHttpResponseMessage: HttpResponseMessage;
                                          RequestStaus: Integer;
                                          URLParameter: Text[250])
    var
        ConnectorLogs: Record "Connector Logs";
        vOutStream: OutStream;
        Response: Text;
    begin
        ConnectorLogs.Init();
        if RequestStaus in [200, 201, 204] then
            ConnectorLogs.Status := ConnectorLogs.Status::Success
        else
            ConnectorLogs.Status := ConnectorLogs.Status::Failed;
        ConnectorLogs."User ID" := CopyStr(UserId(), 1, MaxStrLen(ConnectorLogs."User ID"));
        ConnectorLogs."Call Date Time" := CurrentDateTime();
        ConnectorLogs."Request Type" := RequestType;
        if Body <> '' then begin
            ConnectorLogs.Body.CreateOutStream(vOutStream);
            vOutStream.WriteText(Body);
        end;
        ConnectorLogs."Request URL" := URLParameter;
        Clear(vOutStream);
        vHttpResponseMessage.Content.ReadAs(Response);
        ConnectorLogs.Response.CreateOutStream(vOutStream);
        vOutStream.Write(Response);
        ConnectorLogs.Insert(true);
    end;

    local procedure StripOuterQuotes(Value: Text): Text
    begin
        if (StrLen(Value) >= 2) and
           (Value[1] = '"') and
           (Value[StrLen(Value)] = '"')
        then
            exit(CopyStr(Value, 2, StrLen(Value) - 2));

        exit(Value);
    end;


    procedure ConvertDecimalToIntegerUsingRound(Decimal: Decimal): Integer
    var
        ConvertInteger: Integer;
    begin
        ConvertInteger := Decimal; // Rounds to the nearest integer
        exit(ConvertInteger);
    end;

}
