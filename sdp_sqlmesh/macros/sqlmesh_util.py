from sqlmesh import macro
from datetime import datetime
import uuid
@macro()
def generate_invocation_id(evaluator):
     """
    Generates a unique invocation ID using UUID4.
    
    Returns:
        str: A unique identifier in string format.
    """
     invocation_id = str(uuid.uuid4())
     return f"'{invocation_id}'"
@macro()
def generate_invocation_ts(evaluator):
    """
    Generates a timestamp for the current time formatted as 'yyyy-mm-dd hh:mm:ss'.
    
    Returns:
        str: A formatted timestamp as a string.
    """
    invocation_ts = str(datetime.now().strftime('%Y-%m-%d %H:%M:%S'))
    return f"'{invocation_ts}'"