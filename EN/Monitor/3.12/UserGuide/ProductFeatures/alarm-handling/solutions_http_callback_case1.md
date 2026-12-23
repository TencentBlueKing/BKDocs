# Send alert callbacks to a WeChat group bot

This example connects an alert rule to a group bot through a reusable [HTTP callback](./solutions_http_callback.md). A second example shows how to test a custom receiver.

## Configure the bot callback

The alarm callback uses WeChat's custom robot to send messages. Please refer to the document https://work.weixin.qq.com/api/doc/90000/90136/91770

<!-- FIGURE-PENDING EN-0190 -->

Create an HTTP callback action. Use the bot’s webhook URL, select POST, and supply the JSON payload required by the bot. Keep the webhook address private and test with an authorized group before connecting a live rule.

<!-- FIGURE-PENDING EN-0191 -->

## Test a custom receiver

This Go example accepts POST requests on the root path and prints the request body. Use only test data in an isolated environment because the output may contain alert details.

```go
package main

import (
"fmt"
"io/ioutil"
"log"
"net/http"
)

func hello(w http.ResponseWriter, r *http.Request) {
if r.URL.Path != "/" {
http.Error(w, "404 not found.", http.StatusNotFound)
return
}

switch r.Method {
case "POST":
         //If you need to do more formatting on the alarm, you can handle it yourself
reqBody, err := ioutil.ReadAll(r.Body)
if err != nil {
log.Fatal(err)
}

fmt.Printf("%s\n", reqBody)
w.Write([]byte("Received a POST request\n"))
default:
fmt.Fprintf(w, "Sorry, only POST method is supported.")
}
}

func main() {
http.HandleFunc("/", hello)

fmt.Printf("Starting server for testing HTTP POST...\n")
if err := http.ListenAndServe(":8080", nil); err != nil {
log.Fatal(err)
}
}

```

Save the code as `main.go`. For a Linux x86-64 test host, build it with `CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o http_svr main.go`. Start `./http_svr` on the test host.

<!-- FIGURE-PENDING EN-0192 -->

Send a test POST request to the root path on port 8080. Check the response and confirm that the test payload appears in the receiver output.

<!-- FIGURE-PENDING EN-0193 -->

Configure an HTTP callback action with the receiver URL, POST method, content type, and a test request body.

<!-- FIGURE-PENDING EN-0194 -->

Attach the action to a test alert rule and trigger a test event.

Compare the request received by the server with the expected fields in the alert.

<!-- FIGURE-PENDING EN-0195 -->

Check the handling record as well as the receiver output to confirm that the callback reached its destination.
