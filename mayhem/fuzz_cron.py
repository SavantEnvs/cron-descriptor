#!/opt/toolchains/python/venv/bin/python3
"""Atheris harness: the whole cron-descriptor API on a fuzzed expression and fuzzed options."""
import sys

import atheris

with atheris.instrument_imports():
    from cron_descriptor import (CasingTypeEnum, DescriptionTypeEnum, ExpressionDescriptor, FormatError,
                                 MissingFieldError, Options, WrongArgumentError, get_description)

EXPECTED = (FormatError, MissingFieldError, WrongArgumentError)
TYPES = list(DescriptionTypeEnum)
CASINGS = list(CasingTypeEnum)
TRISTATE = [None, True, False]


def TestOneInput(data):
    fdp = atheris.FuzzedDataProvider(data)
    options = Options(
        CASINGS[fdp.ConsumeIntInRange(0, len(CASINGS) - 1)],
        verbose=fdp.ConsumeBool(),
        day_of_week_start_index_zero=fdp.ConsumeBool(),
        use_24hour_time_format=TRISTATE[fdp.ConsumeIntInRange(0, 2)],
        six_field_expression_has_seconds=TRISTATE[fdp.ConsumeIntInRange(0, 2)],
    )
    dtype = TYPES[fdp.ConsumeIntInRange(0, len(TYPES) - 1)]
    module_level = fdp.ConsumeBool()
    expression = fdp.ConsumeUnicodeNoSurrogates(fdp.remaining_bytes())
    try:
        if module_level:
            get_description(expression)
        else:
            ExpressionDescriptor(expression, options).get_description(dtype)
    except EXPECTED:
        return


def main():
    atheris.Setup(sys.argv, TestOneInput)
    atheris.Fuzz()


if __name__ == "__main__":
    main()
