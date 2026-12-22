MOBILE APP API
   POST http://localhost/zigma/api/login.php   login_id, password, client=app   -> access_token + refresh_token
   Send  Authorization: Bearer <access_token>  on every request.  All endpoints are in API_DOCS.md.

SERVER ADDRESS IN THE APP
   Login screen > settings icon (top right) > type the address > Test > Save.

   Android emulator        http://10.0.2.2/zigma/api/
   Real phone (same WiFi)  http://<PC address>/zigma/api/

   How to find <PC address> (real phone only):
     1. Press the Windows key + R, type  cmd  and press Enter.
     2. Type  ipconfig  and press Enter. (ipconfig shows the network address of your PC.)
     3. Under your WiFi adapter, find "IPv4 Address", for example 192.168.1.5
     4. Use it in the app:  http://192.168.1.5/zigma/api/
   The phone and the PC must be on the same WiFi, and Apache must be allowed in the Windows Firewall.

   Free hosting such as InfinityFree does not work for the app. It blocks every request that
   does not come from a web browser. Use XAMPP on a PC.
