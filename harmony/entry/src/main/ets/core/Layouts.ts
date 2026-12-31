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
                    "alternatives": []
                },
                {
                    "text": "e",
                    "alternatives": [
                        "é",
                        "è",
                        "ê",
                        "ë",
                        "ē"
                    ]
                },
                {
                    "text": "r",
                    "alternatives": []
                },
                {
                    "text": "t",
                    "alternatives": []
                },
                {
                    "text": "y",
                    "alternatives": []
                },
                {
                    "text": "u",
                    "alternatives": [
                        "ú",
                        "û",
                        "ü",
                        "ù",
                        "ū"
                    ]
                },
                {
                    "text": "i",
                    "alternatives": [
                        "í",
                        "î",
                        "ï",
                        "ī",
                        "ì"
                    ]
                },
                {
                    "text": "o",
                    "alternatives": [
                        "ó",
                        "ô",
                        "ö",
                        "ò",
                        "œ",
                        "ø",
                        "ō",
                        "õ"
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
                        "à",
                        "á",
                        "â",
                        "ä",
                        "æ",
                        "ã",
                        "å",
                        "ā"
                    ]
                },
                {
                    "text": "s",
                    "alternatives": [
                        "ß"
                    ]
                },
                {
                    "text": "d",
                    "alternatives": []
                },
                {
                    "text": "f",
                    "alternatives": []
                },
                {
                    "text": "g",
                    "alternatives": []
                },
                {
                    "text": "h",
                    "alternatives": []
                },
                {
                    "text": "j",
                    "alternatives": []
                },
                {
                    "text": "k",
                    "alternatives": []
                },
                {
                    "text": "l",
                    "alternatives": []
                }
            ],
            [
                {
                    "text": "z",
                    "alternatives": []
                },
                {
                    "text": "x",
                    "alternatives": []
                },
                {
                    "text": "c",
                    "alternatives": [
                        "ç"
                    ]
                },
                {
                    "text": "v",
                    "alternatives": []
                },
                {
                    "text": "b",
                    "alternatives": []
                },
                {
                    "text": "n",
                    "alternatives": [
                        "ñ"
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
                        "[",
                        "{"
                    ]
                },
                {
                    "text": "ъ",
                    "alternatives": [
                        "]",
                        "}"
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
                        "э́"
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
