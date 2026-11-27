"""B2 canary job (ci/b2-canary/README.md).

KEDA starts one execution per message on the b2-canary queue. Each
execution receives one message, completes it and exits 0. The queue name,
namespace and client ID come from the platform bindings
(PLATFORM_SERVICEBUS_*, AZURE_CLIENT_ID), never from this repo.

An execution that finds no message (another execution took it first) logs
that and exits 0: it isn't a fault, and a failure would raise the job's
alert for nothing. check.sh counts executions against messages sent.
"""

import os
import sys

from azure.identity import ManagedIdentityCredential
from azure.servicebus import ServiceBusClient


def main() -> int:
    namespace = os.environ["PLATFORM_SERVICEBUS_NAMESPACE"]
    queue = os.environ["PLATFORM_SERVICEBUS_QUEUE_B2_CANARY"]
    credential = ManagedIdentityCredential(client_id=os.environ["AZURE_CLIENT_ID"])
    with ServiceBusClient(namespace, credential) as client:
        with client.get_queue_receiver(queue, max_wait_time=20) as receiver:
            messages = receiver.receive_messages(max_message_count=1, max_wait_time=20)
            if not messages:
                print(f"b2-canary: no message waiting on {queue}")
                return 0
            message = messages[0]
            receiver.complete_message(message)
            print(f"b2-canary: completed {message.message_id} from {queue}: {message}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
