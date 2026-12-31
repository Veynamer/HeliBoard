export interface LayoutKey {
    text: string;
    alternatives: string[];
}

export interface LanguageLayout {
    id: string;
    label: string;
    rows: LayoutKey[][];
}

export const LANGUAGE_LAYOUTS: LanguageLayout[] = [
    {
        "id": "en",
        "label": "English",
        "rows": [
            [
                {
                    "text": "q",
                    "alternatives": []
                },
                {
                    "text": "w",
                    "alternatives": [
                        "ŵ"
                    ]
                },
                {
                    "text": "e",
                    "alternatives": [
                        "é",
                        "è",
                        "ê",
                        "ë",
                        "ē",
                        "ė",
                        "ę",
                        "ě",
                        "ə",
                        "ẻ",
                        "ẽ",
                        "ẹ",
                        "ề",
                        "ế",
                        "ể",
                        "ễ",
                        "ệ",
                        "ĕ"
                    ]
                },
                {
                    "text": "r",
                    "alternatives": [
                        "ř",
                        "ŕ",
                        "ŗ"
                    ]
                },
                {
                    "text": "t",
                    "alternatives": [
                        "ť",
                        "ţ",
                        "þ",
                        "ț",
                        "ŧ"
                    ]
                },
                {
                    "text": "y",
                    "alternatives": [
                        "ý",
                        "ÿ",
                        "ĳ",
                        "ŷ",
                        "þ",
                        "ỳ",
                        "ỷ",
                        "ỹ",
                        "ỵ"
                    ]
                },
                {
                    "text": "u",
                    "alternatives": [
                        "ú",
                        "ü",
                        "ù",
                        "ū",
                        "û",
                        "ů",
                        "ű",
                        "ų",
                        "ũ",
                        "µ",
                        "ủ",
                        "ụ",
                        "ư",
                        "ừ",
                        "ứ",
                        "ử",
                        "ữ",
                        "ự",
                        "ŭ"
                    ]
                },
                {
                    "text": "i",
                    "alternatives": [
                        "í",
                        "ì",
                        "ï",
                        "î",
                        "ī",
                        "į",
                        "ı",
                        "ĳ",
                        "ĩ",
                        "ỉ",
                        "ị",
                        "ĭ"
                    ]
                },
                {
                    "text": "o",
                    "alternatives": [
                        "ó",
                        "ô",
                        "ö",
                        "ò",
                        "õ",
                        "œ",
                        "ø",
                        "ō",
                        "º",
                        "ő",
                        "ỏ",
                        "ọ",
                        "ồ",
                        "ố",
                        "ổ",
                        "ỗ",
                        "ộ",
                        "ơ",
                        "ờ",
                        "ớ",
                        "ở",
                        "ỡ",
                        "ợ",
                        "ŏ"
                    ]
                },
                {
                    "text": "p",
                    "alternatives": []
                }
            ],
            [
                {
                    "text": "a",
                    "alternatives": [
                        "á",
                        "â",
                        "ä",
                        "à",
                        "ã",
                        "æ",
                        "å",
                        "ā",
                        "ą",
                        "ª",
                        "ă",
                        "ả",
                        "ạ",
                        "ằ",
                        "ắ",
                        "ẳ",
                        "ẵ",
                        "ặ",
                        "ầ",
                        "ấ",
                        "ẩ",
                        "ẫ",
                        "ậ"
                    ]
                },
                {
                    "text": "s",
                    "alternatives": [
                        "ß",
                        "š",
                        "ś",
                        "ş",
                        "ș",
                        "ŝ",
                        "ſ"
                    ]
                },
                {
                    "text": "d",
                    "alternatives": [
                        "ď",
                        "đ",
                        "ð"
                    ]
                },
                {
                    "text": "f",
                    "alternatives": []
                },
                {
                    "text": "g",
                    "alternatives": [
                        "ğ",
                        "ģ",
                        "ġ",
                        "g\\'",
                        "ĝ"
                    ]
                },
                {
                    "text": "h",
                    "alternatives": [
                        "ĥ",
                        "ħ"
                    ]
                },
                {
                    "text": "j",
                    "alternatives": [
                        "ĵ"
                    ]
                },
                {
                    "text": "k",
                    "alternatives": [
                        "ķ",
                        "ĸ"
                    ]
                },
                {
                    "text": "l",
                    "alternatives": [
                        "ł",
                        "ĺ",
                        "ļ",
                        "ľ",
                        "ŀ",
                        "l·l"
                    ]
                }
            ],
            [
                {
                    "text": "z",
                    "alternatives": [
                        "ž",
                        "ź",
                        "ż"
                    ]
                },
                {
                    "text": "x",
                    "alternatives": []
                },
                {
                    "text": "c",
                    "alternatives": [
                        "ç",
                        "ć",
                        "č",
                        "ċ",
                        "ĉ"
                    ]
                },
                {
                    "text": "v",
                    "alternatives": [
                        "w",
                        "ŵ"
                    ]
                },
                {
                    "text": "b",
                    "alternatives": []
                },
                {
                    "text": "n",
                    "alternatives": [
                        "ñ",
                        "ń",
                        "ň",
                        "ņ",
                        "ŉ",
                        "ŋ"
                    ]
                },
                {
                    "text": "m",
                    "alternatives": []
                }
            ]
        ]
    },
    {
        "id": "ru",
        "label": "Русский",
        "rows": [
            [
                {
                    "text": "й",
                    "alternatives": []
                },
                {
                    "text": "ц",
                    "alternatives": []
                },
                {
                    "text": "у",
                    "alternatives": []
                },
                {
                    "text": "к",
                    "alternatives": []
                },
                {
                    "text": "е",
                    "alternatives": [
                        "ё",
                        "е́",
                        "ѣ"
                    ]
                },
                {
                    "text": "н",
                    "alternatives": []
                },
                {
                    "text": "г",
                    "alternatives": []
                },
                {
                    "text": "ш",
                    "alternatives": []
                },
                {
                    "text": "щ",
                    "alternatives": []
                },
                {
                    "text": "з",
                    "alternatives": []
                },
                {
                    "text": "х",
                    "alternatives": [
                        "ъ",
                        "[",
                        "{"
                    ]
                }
            ],
            [
                {
                    "text": "ф",
                    "alternatives": [
                        "ѳ"
                    ]
                },
                {
                    "text": "ы",
                    "alternatives": [
                        "ы́"
                    ]
                },
                {
                    "text": "в",
                    "alternatives": []
                },
                {
                    "text": "а",
                    "alternatives": [
                        "а́"
                    ]
                },
                {
                    "text": "п",
                    "alternatives": []
                },
                {
                    "text": "р",
                    "alternatives": []
                },
                {
                    "text": "о",
                    "alternatives": [
                        "о́"
                    ]
                },
                {
                    "text": "л",
                    "alternatives": []
                },
                {
                    "text": "д",
                    "alternatives": []
                },
                {
                    "text": "ж",
                    "alternatives": []
                },
                {
                    "text": "э",
                    "alternatives": [
                        "э́",
                        "]",
                        "}"
                    ]
                }
            ],
            [
                {
                    "text": "я",
                    "alternatives": [
                        "я́"
                    ]
                },
                {
                    "text": "ч",
                    "alternatives": []
                },
                {
                    "text": "с",
                    "alternatives": []
                },
                {
                    "text": "м",
                    "alternatives": []
                },
                {
                    "text": "и",
                    "alternatives": [
                        "и́"
                    ]
                },
                {
                    "text": "т",
                    "alternatives": []
                },
                {
                    "text": "ь",
                    "alternatives": [
                        "ъ",
                        "ы"
                    ]
                },
                {
                    "text": "б",
                    "alternatives": [
                        "<"
                    ]
                },
                {
                    "text": "ю",
                    "alternatives": [
                        ">",
                        "ю́"
                    ]
                }
            ]
        ]
    }
];
