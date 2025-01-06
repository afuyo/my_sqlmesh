import logging
from datetime import datetime
from pathlib import Path


class DuplicateFilter(logging.Filter):
    def __init__(self):
        super().__init__()
        self.seen = set()

    def filter(self, record: logging.LogRecord) -> bool:
        msg_tuple = (record.levelno, record.getMessage())
        if msg_tuple in self.seen:
            # It's been logged before, block it
            return False
        # Otherwise, remember it and allow
        self.seen.add(msg_tuple)
        return True


def setup_logging(log_dir=None, log_level=logging.DEBUG, disabled=False):
    """
    Configures logging for the `metadatautils` application without affecting the root logger.

    Args:
        log_dir (str or Path): Directory to save logs. Defaults to `logs/` at the project root.
        log_level (int): Logging level (e.g., logging.DEBUG, logging.INFO). Defaults to logging.DEBUG.
    """
    # Define project root dynamically
    project_path = Path(__file__).parent.parent.resolve()

    # Define log directory and create it
    log_dir = Path(log_dir) if log_dir else project_path.parent / "logs"
    log_dir.mkdir(parents=True, exist_ok=True)

    # Generate dynamic log file name
    timestamp = datetime.now().strftime("%Y_%m_%d_%H_%M_%S")
    log_file = log_dir / f"metadatautils_{timestamp}.log"

    # Create a logger for your application
    logger = logging.getLogger("metadatautils")
    logger.setLevel(log_level)

    # Prevent propagation to the root logger
    logger.propagate = False

    # Remove existing handlers (if reconfiguring)
    if logger.hasHandlers():
        logger.handlers.clear()

    # Create a file handler
    file_handler = logging.FileHandler(log_file)
    file_handler.setLevel(log_level)
    # file_handler.setFormatter(logging.Formatter(
    #   "%(asctime)s - %(threadName)s - %(name)s - %(levelname)s - %(message)s (%(filename)s:%(lineno)d)"
    # ))

    # Explicitly set filename and lineno to make the log entrie unique in DuplicateFilter
    file_handler.setFormatter(
        logging.Formatter(
            "%(asctime)s - %(threadName)s - %(name)s - %(levelname)s - %(message)s"
        )
    )

    # Create a console handler
    console_handler = logging.StreamHandler()
    console_handler.setLevel(log_level)
    console_handler.setFormatter(
        logging.Formatter(
            "%(asctime)s - %(threadName)s - %(name)s - %(levelname)s - %(message)s (%(filename)s:%(lineno)d)"
        )
    )

    # Add handlers to the logger
    logger.addHandler(file_handler)
    # logger.addHandler(console_handler)

    # Attach the duplicate filter
    dup_filter = DuplicateFilter()
    logger.addFilter(dup_filter)

    # Log a startup message
    logger.info(f"Logging configured. Logs are being saved to: {log_file}")
    logger.disabled = disabled
    return logger
