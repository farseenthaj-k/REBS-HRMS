# REBS-HRMS
Offline-Capable Employee Workspace:

This is a Flutter application that allows an employee to view their attendance, 
check in and out, and apply for leave. The app must remain usable when 
connectivity is unavailable and handle synchronization reliably.


--Setup--
1) flutter create --platforms=android .
2) flutter pubget
3) dart run mock_api/server.dart

open a new terminal

4) ngrok http 8080
5) copy the url getting from ngrok, and paste it in our baseUrl (eg: https://speed-outpost-moodiness.ngrok-free.dev)

open a new terminal

6)  flutter run --dart-define=SIMULATE_LOCATION=true

