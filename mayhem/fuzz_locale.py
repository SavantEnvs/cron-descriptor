#!/opt/toolchains/python/venv/bin/python3
"""Atheris harness: locale loading (GetText / babel / .mo catalogs) via Options.locale_code."""
import sys

import atheris

with atheris.instrument_imports():
    from cron_descriptor import (DescriptionTypeEnum, ExpressionDescriptor, FormatError, MissingFieldError, Options,
                                 WrongArgumentError)

EXPECTED = (FormatError, MissingFieldError, WrongArgumentError)
LOCALES = ["cs_CZ", "da_DK", "de_DE", "el_GR", "en_US", "es_ES", "es_MX", "fa_IR", "fi_FI", "fr_FR", "he_IL",
           "hu_HU", "it_IT", "ja_JP", "kk_KZ", "ko_KR", "nb_NO", "nl_NL", "pl_PL", "pt_PT", "pt_BR", "ro_RO",
           "ru_RU", "sk_SK", "sl_SI", "sv_SE", "tr_TR", "uk_UA", "zh_CN", "zh_TW"]
VALID = ["*/5 * * * *", "0 0 1 1 *", "0 0 12 ? * MON-FRI 2020/2", "30 10 * * 1,3,5", "0 0 L * *", "@daily",
         "15 14 1 * *", "0 22 * * 1-5", "5 4 * * sun", "0 0/10 * * * * 2024"]


def TestOneInput(data):
    fdp = atheris.FuzzedDataProvider(data)
    if fdp.ConsumeBool():
        locale_code = LOCALES[fdp.ConsumeIntInRange(0, len(LOCALES) - 1)]
    else:
        locale_code = fdp.ConsumeUnicodeNoSurrogates(fdp.ConsumeIntInRange(0, 12))
    if fdp.ConsumeBool():
        expression = VALID[fdp.ConsumeIntInRange(0, len(VALID) - 1)]
    else:
        expression = fdp.ConsumeUnicodeNoSurrogates(fdp.remaining_bytes())
    options = Options(locale_code=locale_code, verbose=fdp.ConsumeBool(), use_24hour_time_format=fdp.ConsumeBool())
    try:
        ExpressionDescriptor(expression, options).get_description(DescriptionTypeEnum.FULL)
    except EXPECTED:
        return


def main():
    atheris.Setup(sys.argv, TestOneInput)
    atheris.Fuzz()


if __name__ == "__main__":
    main()
