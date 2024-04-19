import time
print(time.time())
print(time.gmtime())

from datetime import datetime

def generate_invocation_ts():
    """
    Generates a timestamp for the current time formatted as 'yyyy-mm-dd hh:mm:ss'.
    
    Returns:
        str: A formatted timestamp as a string.
    """
    return datetime.now().strftime('%Y-%m-%d %H:%M:%S')

# Example usage
invocation_ts = generate_invocation_ts()
print("Invocation Timestamp:", invocation_ts)