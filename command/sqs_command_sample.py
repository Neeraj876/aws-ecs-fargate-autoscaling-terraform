import click
import boto3
import signal
import time


# Flag to indicate the worker should keep running
keep_running = True


def signal_handler(sig, frame):
    global keep_running
    print("Signal received, stopping worker...")
    keep_running = False


class SqsQueueSample:
    @staticmethod
    @click.command("queue-listen")
    @click.argument('queue_name')
    def run_worker(queue_name):
        global keep_running
        sqs = boto3.resource('sqs')

        try:
            queue = sqs.get_queue_by_name(QueueName=queue_name)
        except Exception as e:
            click.echo(f"Error message {e}")
            return

        # Register signal handler for graceful shutdown
        signal.signal(signal.SIGINT, signal_handler)
        signal.signal(signal.SIGTERM, signal_handler)

        click.echo("Worker started")

        while keep_running:
            messages = queue.receive_messages(MaxNumberOfMessages=1, WaitTimeSeconds=10)

            if messages:
                for message in messages:
                    click.echo(f"Processing Message: {message.body}")

                    # TODO: Add your custom processing logic here
                    time.sleep(30)

                    message.delete()
                    click.echo("Message deleted from the queue.")
            else:
                time.sleep(5)

        click.echo("Worker stopped.")


if __name__ == '__main__':
    SqsQueueSample.run_worker()
