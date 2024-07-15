import argparse


def get_args():
    parser = argparse.ArgumentParser(description="generate models")
    parser.add_argument(
        "--domain", type=str, help="domain name for ex: agreement, claim"
    )
    args = parser.parse_args()
    return args
