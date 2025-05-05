import re


def get_hex_to_dec(vaid_in_hex):
    if vaid_in_hex and re.match(r"^[0-9A-F]+$", vaid_in_hex) and len(vaid_in_hex) == 16:
        try:
            vaid_in_decimal = int(vaid_in_hex, 16)
            return str(vaid_in_decimal)
        except Exception:
            return None
    else:
        return "nothing"


def get_dec_to_hex(vaid_in_int):
    try:
        to_hex = hex(int(vaid_in_int))[2:].upper()
        return to_hex
    except Exception:
        return None


def main():
    # Test the hex to decimal conversions
    print("DAFEDAB5E104E395: " + get_hex_to_dec("DAFEDAB5E104E395"))
    print("DAFEDD0B74412395: " + get_hex_to_dec("DAFEDD0B74412395"))
    print("DC6B2813679E1194: " + get_hex_to_dec("DC6B2813679E1194"))
    print("DCA69E18D6919191: " + get_hex_to_dec("DCA69E18D6919191"))
    print("DCC07ED025C2A594: " + get_hex_to_dec("DCC07ED025C2A594"))
    print("DC01D88342861D91: " + get_hex_to_dec("DC01D88342861D91"))
    print("DC0826BF37DF6395: " + get_hex_to_dec("DC0826BF37DF6395"))
    print("DC106D7F82018595: " + get_hex_to_dec("DC0826BF37DF6395"))
    print("DDBBC16A5A94A591: " + get_hex_to_dec("DDBBC16A5A94A591"))
    print("DDC2E5D0F270C596: " + get_hex_to_dec("DDC2E5D0F270C596"))
    print("DDF7E02CB01DD792: " + get_hex_to_dec("DDF7E02CB01DD792"))
    print("DDFD33E2B8BBED91: " + get_hex_to_dec("DDFD33E2B8BBED91"))
    print("E0A866993AE4DD92: " + get_hex_to_dec("E0A866993AE4DD92"))
    print("C38E2770C6182A83: " + get_hex_to_dec("C38E2770C6182A83"))

    # Test the decimal to hex conversions

    print("---------------------TIDA-TS-------------------")
    print("15901693399205440404: " + get_dec_to_hex("15901693399205440404"))
    print("15586006286252992677: " + get_dec_to_hex("15586006286252992677"))
    print("15994792683316412306: " + get_dec_to_hex("15994792683316412306"))
    print("16034395895098619793: " + get_dec_to_hex("16034395895098619793"))


if __name__ == "__main__":
    main()
