CREATE TABLE pies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    prediction TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO pies (prediction) VALUES
    ('Удача уже в пути.'),
    ('Маленький шаг приведёт к большим переменам.'),
    ('Скоро найдётся время для любимого дела.'),
    ('Чашка чая подскажет хорошую идею.'),
    ('Неожиданный разговор вдохновит вас.'),
    ('Старый друг напомнит о себе.'),
    ('Любопытство приведёт к открытию.'),
    ('Сегодня стоит довериться интуиции.'),
    ('У вас получится лучше, чем вы думаете.');
