#!/usr/bin/env python3
"""
Генератор пиксель-арт спрайта Марины (Undertale-style)
Размер кадра: 32x48 пикселей.
Сетка: 4 колонки x 4 строки = 16 кадров:
- Строка 0: Вниз (Лицом к экрану) [Idle, Step Left, Idle, Step Right]
- Строка 1: Вверх (Спиной) [Idle, Step Left, Idle, Step Right]
- Строка 2: Влево (Профиль влево) [Idle, Step Left, Idle, Step Right]
- Строка 3: Вправо (Профиль вправо) [Idle, Step Right, Idle, Step Left]
"""

from PIL import Image

FRAME_W, FRAME_H = 32, 48
COLS, ROWS = 4, 4

# Палитра цветов (по сплеш-арту Марины)
C_OUTLINE = (24, 26, 42, 255)       # Контурный темный цвет
C_SKIN = (255, 232, 218, 255)         # Светлая кожа
C_SKIN_SHADOW = (232, 196, 182, 255)  # Тень кожи
C_BLUSH = (255, 180, 190, 255)        # Румянец

C_HAIR = (212, 232, 250, 255)         # Базовый серебристо-голубой цвет волос
C_HAIR_SHADOW = (156, 186, 220, 255)  # Тень волос
C_HAIR_LIGHT = (246, 252, 255, 255)   # Блик волос
C_RIBBON = (50, 155, 235, 255)        # Лазурные ленты
C_GOLD = (255, 215, 60, 255)          # Золотая отделка / брошь
C_GOLD_SHADOW = (200, 150, 30, 255)   # Тень золота

C_EYE_CYAN = (40, 180, 245, 255)      # Небесно-голубые глаза
C_EYE_DARK = (18, 70, 135, 255)       # Зрачок
C_WHITE = (255, 255, 255, 255)        # Белый (блик, блузка)

C_COAT = (34, 48, 94, 255)            # Тёмно-синий небесный китель
C_COAT_SHADOW = (20, 28, 62, 255)     # Тень кителя
C_COAT_LIGHT = (56, 78, 140, 255)     # Освещённая ткань
C_SKIRT = (46, 96, 178, 255)          # Плиссированная лазурная юбка
C_SKIRT_SHADOW = (28, 62, 122, 255)   # Тень юбки
C_TIGHTS = (36, 40, 60, 255)          # Тёмные чулки
C_BOOTS = (24, 28, 48, 255)           # Сапоги
C_BOOTS_LIGHT = (45, 52, 85, 255)     # Освещение сапог

def create_frame():
    return Image.new("RGBA", (FRAME_W, FRAME_H), (0, 0, 0, 0))

def put_p(img, x, y, col):
    if 0 <= x < FRAME_W and 0 <= y < FRAME_H:
        img.putpixel((x, y), col)

def fill_rect(img, x1, y1, x2, y2, col):
    for y in range(y1, y2 + 1):
        for x in range(x1, x2 + 1):
            put_p(img, x, y, col)

# --- 1. ПЕРЕДНИЙ ВИД (ВНИЗ) ---
def draw_front_frame(step=0):
    img = create_frame()
    # step: 0 = idle, 1 = left step, 2 = idle, 3 = right step
    leg_offset = 0
    if step == 1:
        leg_offset = -1
    elif step == 3:
        leg_offset = 1
    
    bob_y = 1 if (step in (1, 3)) else 0

    # 1. Тень под ногами
    fill_rect(img, 10, 45, 21, 46, (0, 0, 0, 90))
    fill_rect(img, 8, 46, 23, 46, (0, 0, 0, 60))

    # 2. Ноги и сапоги
    # Левая нога
    lx = 11 + (1 if step == 1 else 0)
    ly = 36 + bob_y
    fill_rect(img, lx, ly, lx + 3, ly + 4, C_TIGHTS)
    fill_rect(img, lx - 1, ly + 5, lx + 4, ly + 9, C_BOOTS)
    fill_rect(img, lx, ly + 5, lx + 3, ly + 5, C_WHITE) # белый манжет сапога
    put_p(img, lx + 1, ly + 7, C_GOLD) # пряжка
    # Правая нога
    rx = 17 - (1 if step == 3 else 0)
    ry = 36 + bob_y
    fill_rect(img, rx, ry, rx + 3, ry + 4, C_TIGHTS)
    fill_rect(img, rx - 1, ry + 5, rx + 4, ry + 9, C_BOOTS)
    fill_rect(img, rx, ry + 5, rx + 3, ry + 5, C_WHITE)
    put_p(img, rx + 2, ry + 7, C_GOLD)

    # 3. Юбка
    sy = 29 + bob_y
    fill_rect(img, 10, sy, 21, sy + 6, C_SKIRT)
    fill_rect(img, 9, sy + 3, 22, sy + 6, C_SKIRT)
    # Складки и тень
    fill_rect(img, 10, sy + 6, 21, sy + 6, C_WHITE) # белое кружево
    fill_rect(img, 13, sy, 14, sy + 5, C_SKIRT_SHADOW)
    fill_rect(img, 17, sy, 18, sy + 5, C_SKIRT_SHADOW)
    # Золотая окантовка юбки
    fill_rect(img, 10, sy + 5, 21, sy + 5, C_GOLD)

    # 4. Китель / Корпус
    ty = 19 + bob_y
    fill_rect(img, 10, ty, 21, ty + 10, C_COAT)
    fill_rect(img, 12, ty, 19, ty + 5, C_WHITE) # белая блузка в вырезе
    fill_rect(img, 14, ty + 4, 17, ty + 7, C_GOLD) # золотой пояс / брошь
    put_p(img, 15, ty + 5, C_GOLD_SHADOW)
    put_p(img, 16, ty + 5, C_GOLD_SHADOW)

    # Рукава и руки
    # Левая рука
    fill_rect(img, 7, ty + 1, 9, ty + 7, C_COAT)
    fill_rect(img, 7, ty + 8, 9, ty + 9, C_WHITE) # манжет
    fill_rect(img, 7, ty + 10, 9, ty + 11, C_SKIN) # кисть
    # Правая рука
    fill_rect(img, 22, ty + 1, 24, ty + 7, C_COAT)
    fill_rect(img, 22, ty + 8, 24, ty + 9, C_WHITE)
    fill_rect(img, 22, ty + 10, 24, ty + 11, C_SKIN)

    # Золотые эполеты / плечи
    fill_rect(img, 8, ty, 10, ty + 1, C_GOLD)
    fill_rect(img, 21, ty, 23, ty + 1, C_GOLD)

    # 5. Шея и воротник
    fill_rect(img, 14, ty - 1, 17, ty, C_SKIN)
    put_p(img, 15, ty, C_GOLD) # золотая брошь
    put_p(img, 16, ty, C_GOLD)

    # 6. Задние пряди волос (свисающие по бокам за плечами)
    fill_rect(img, 6, ty - 2, 8, ty + 12, C_HAIR)
    fill_rect(img, 23, ty - 2, 25, ty + 12, C_HAIR)
    fill_rect(img, 7, ty + 6, 8, ty + 12, C_HAIR_SHADOW)
    fill_rect(img, 23, ty + 6, 24, ty + 12, C_HAIR_SHADOW)

    # 7. Голова и Лицо
    hy = 4 + bob_y
    # Лицо
    fill_rect(img, 9, hy + 4, 22, hy + 14, C_SKIN)
    fill_rect(img, 10, hy + 13, 21, hy + 15, C_SKIN)
    fill_rect(img, 12, hy + 15, 19, hy + 16, C_SKIN)
    # Румянец
    fill_rect(img, 10, hy + 12, 12, hy + 13, C_BLUSH)
    fill_rect(img, 19, hy + 12, 21, hy + 13, C_BLUSH)
    # Глаза (Undertale anime style)
    # Левый глаз
    fill_rect(img, 11, hy + 9, 13, hy + 12, C_EYE_CYAN)
    put_p(img, 12, hy + 9, C_EYE_DARK)
    put_p(img, 12, hy + 10, C_EYE_DARK)
    put_p(img, 11, hy + 9, C_WHITE) # блик
    # Правый глаз
    fill_rect(img, 18, hy + 9, 20, hy + 12, C_EYE_CYAN)
    put_p(img, 19, hy + 9, C_EYE_DARK)
    put_p(img, 19, hy + 10, C_EYE_DARK)
    put_p(img, 18, hy + 9, C_WHITE) # блик
    # Ресницы сверху
    fill_rect(img, 11, hy + 8, 14, hy + 8, C_OUTLINE)
    fill_rect(img, 17, hy + 8, 20, hy + 8, C_OUTLINE)
    # Улыбка
    put_p(img, 15, hy + 14, C_SKIN_SHADOW)
    put_p(img, 16, hy + 14, C_SKIN_SHADOW)

    # 8. Волосы спереди (челка, объем, блик)
    # Шапка волос
    fill_rect(img, 9, hy, 22, hy + 4, C_HAIR)
    fill_rect(img, 8, hy + 2, 23, hy + 6, C_HAIR)
    fill_rect(img, 7, hy + 4, 24, hy + 8, C_HAIR)
    # Блик по макушке
    fill_rect(img, 12, hy + 1, 19, hy + 2, C_HAIR_LIGHT)
    # Челка и пряди на лбу
    fill_rect(img, 9, hy + 4, 11, hy + 7, C_HAIR)
    fill_rect(img, 14, hy + 4, 17, hy + 7, C_HAIR)
    fill_rect(img, 20, hy + 4, 22, hy + 7, C_HAIR)
    put_p(img, 15, hy + 8, C_HAIR)
    put_p(img, 16, hy + 8, C_HAIR)

    # 9. Украшение в волосах (Золотая звезда и лазурные ленты)
    # Левая заколка
    put_p(img, 7, hy + 3, C_GOLD)
    put_p(img, 8, hy + 3, C_GOLD)
    put_p(img, 6, hy + 4, C_RIBBON)
    put_p(img, 6, hy + 5, C_RIBBON)
    # Правая заколка
    put_p(img, 23, hy + 3, C_GOLD)
    put_p(img, 24, hy + 3, C_GOLD)
    put_p(img, 25, hy + 4, C_RIBBON)
    put_p(img, 25, hy + 5, C_RIBBON)

    # Контур персонажа (черный 1px)
    _apply_outline(img)
    return img

# --- 2. ВИД СЗАДИ (ВВЕРХ) ---
def draw_back_frame(step=0):
    img = create_frame()
    bob_y = 1 if (step in (1, 3)) else 0

    # 1. Тень
    fill_rect(img, 10, 45, 21, 46, (0, 0, 0, 90))
    fill_rect(img, 8, 46, 23, 46, (0, 0, 0, 60))

    # 2. Ноги сзади
    lx = 11 + (1 if step == 1 else 0)
    ly = 36 + bob_y
    fill_rect(img, lx, ly, lx + 3, ly + 9, C_BOOTS)
    fill_rect(img, lx, ly + 5, lx + 3, ly + 5, C_BOOTS_LIGHT)
    rx = 17 - (1 if step == 3 else 0)
    ry = 36 + bob_y
    fill_rect(img, rx, ry, rx + 3, ry + 9, C_BOOTS)
    fill_rect(img, rx, ry + 5, rx + 3, ry + 5, C_BOOTS_LIGHT)

    # 3. Юбка сзади
    sy = 29 + bob_y
    fill_rect(img, 9, sy, 22, sy + 6, C_SKIRT)
    fill_rect(img, 10, sy + 6, 21, sy + 6, C_WHITE)
    fill_rect(img, 10, sy + 5, 21, sy + 5, C_GOLD)

    # 4. Китель со спины
    ty = 19 + bob_y
    fill_rect(img, 10, ty, 21, ty + 10, C_COAT)
    fill_rect(img, 7, ty + 1, 9, ty + 7, C_COAT)
    fill_rect(img, 22, ty + 1, 24, ty + 7, C_COAT)
    fill_rect(img, 8, ty, 10, ty + 1, C_GOLD)
    fill_rect(img, 21, ty, 23, ty + 1, C_GOLD)
    # Золотой знак Эмпирейцев на спине
    fill_rect(img, 14, ty + 4, 17, ty + 7, C_GOLD)
    put_p(img, 15, ty + 5, C_HAIR_LIGHT)
    put_p(img, 16, ty + 5, C_HAIR_LIGHT)

    # 5. Длинные волосы, ниспадающие на спину
    hy = 4 + bob_y
    fill_rect(img, 9, hy, 22, hy + 6, C_HAIR)
    fill_rect(img, 8, hy + 4, 23, hy + 18, C_HAIR)
    fill_rect(img, 9, hy + 14, 22, hy + 24, C_HAIR)
    fill_rect(img, 11, hy + 20, 20, hy + 28, C_HAIR) # конец кос/хвоста
    # Тени в складках волос
    fill_rect(img, 10, hy + 8, 12, hy + 22, C_HAIR_SHADOW)
    fill_rect(img, 19, hy + 8, 21, hy + 22, C_HAIR_SHADOW)
    fill_rect(img, 14, hy + 12, 17, hy + 26, C_HAIR_SHADOW)
    # Блик по макушке
    fill_rect(img, 12, hy + 1, 19, hy + 2, C_HAIR_LIGHT)
    # Лазурные ленты сзади
    fill_rect(img, 7, hy + 4, 8, hy + 10, C_RIBBON)
    fill_rect(img, 23, hy + 4, 24, hy + 10, C_RIBBON)

    _apply_outline(img)
    return img

# --- 3. БОКОВОЙ ВИД (ВЛЕВО) ---
def draw_left_frame(step=0):
    img = create_frame()
    bob_y = 1 if (step in (1, 3)) else 0

    # Тень
    fill_rect(img, 10, 45, 21, 46, (0, 0, 0, 90))

    # Ноги в профиль
    # step 1 = шаг левой ногой вперед, 3 = шаг правой ногой назад
    leg_fwd = -2 if step == 1 else (2 if step == 3 else 0)
    # Передняя нога
    fx = 12 + leg_fwd
    fy = 36 + bob_y
    fill_rect(img, fx, fy, fx + 3, fy + 4, C_TIGHTS)
    fill_rect(img, fx - 1, fy + 5, fx + 4, fy + 9, C_BOOTS)
    fill_rect(img, fx, fy + 5, fx + 3, fy + 5, C_WHITE)
    put_p(img, fx, fy + 7, C_GOLD)
    # Задняя нога (если шаг)
    if step != 0 and step != 2:
        bx = 16 - leg_fwd
        fill_rect(img, bx, fy, bx + 3, fy + 4, C_TIGHTS)
        fill_rect(img, bx - 1, fy + 5, bx + 4, fy + 9, C_BOOTS_LIGHT)

    # Юбка в профиль
    sy = 29 + bob_y
    fill_rect(img, 10, sy, 20, sy + 6, C_SKIRT)
    fill_rect(img, 10, sy + 5, 20, sy + 5, C_GOLD)
    fill_rect(img, 10, sy + 6, 20, sy + 6, C_WHITE)

    # Китель в профиль
    ty = 19 + bob_y
    fill_rect(img, 11, ty, 19, ty + 10, C_COAT)
    fill_rect(img, 10, ty + 2, 14, ty + 5, C_WHITE) # белый воротник
    fill_rect(img, 10, ty + 4, 12, ty + 6, C_GOLD)  # брошь
    # Рука в профиль
    arm_x = 13 + (-1 if step == 1 else (1 if step == 3 else 0))
    fill_rect(img, arm_x, ty + 1, arm_x + 3, ty + 7, C_COAT)
    fill_rect(img, arm_x, ty + 8, arm_x + 3, ty + 9, C_WHITE)
    fill_rect(img, arm_x, ty + 10, arm_x + 2, ty + 11, C_SKIN)

    # Голова в профиль
    hy = 4 + bob_y
    fill_rect(img, 9, hy + 4, 18, hy + 14, C_SKIN)
    fill_rect(img, 11, hy + 13, 17, hy + 15, C_SKIN)
    # Носик и щека
    put_p(img, 8, hy + 11, C_SKIN)
    fill_rect(img, 10, hy + 12, 12, hy + 13, C_BLUSH)
    # Глаз в профиль (смотрит влево)
    fill_rect(img, 10, hy + 8, 12, hy + 12, C_EYE_CYAN)
    put_p(img, 11, hy + 9, C_EYE_DARK)
    put_p(img, 10, hy + 9, C_WHITE)
    fill_rect(img, 9, hy + 7, 13, hy + 7, C_OUTLINE)

    # Волосы в профиль
    fill_rect(img, 9, hy, 21, hy + 5, C_HAIR)
    fill_rect(img, 13, hy + 4, 23, hy + 22, C_HAIR) # шлейф волос сзади
    fill_rect(img, 16, hy + 16, 24, hy + 26, C_HAIR)
    fill_rect(img, 17, hy + 8, 22, hy + 22, C_HAIR_SHADOW)
    # Челка спереди
    fill_rect(img, 9, hy + 3, 11, hy + 8, C_HAIR)
    # Лента
    put_p(img, 18, hy + 4, C_GOLD)
    fill_rect(img, 19, hy + 5, 20, hy + 10, C_RIBBON)

    _apply_outline(img)
    return img

def _apply_outline(img):
    """Добавляет классический тёмный контур Undertale вокруг видимых пикселей"""
    w, h = img.size
    pixels = img.load()
    to_outline = []
    
    for y in range(h):
        for x in range(w):
            if pixels[x, y][3] == 0:
                # Проверяем соседей
                has_opaque_neighbor = False
                for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h:
                        if pixels[nx, ny][3] > 150 and pixels[nx, ny] != (0, 0, 0, 90) and pixels[nx, ny] != (0, 0, 0, 60):
                            has_opaque_neighbor = True
                            break
                if has_opaque_neighbor:
                    to_outline.append((x, y))

    for x, y in to_outline:
        pixels[x, y] = C_OUTLINE

def build_spritesheet(output_path):
    sheet = Image.new("RGBA", (FRAME_W * COLS, FRAME_H * ROWS), (0, 0, 0, 0))

    # Row 0: DOWN (0: idle, 1: step_l, 2: idle, 3: step_r)
    sheet.paste(draw_front_frame(0), (0 * FRAME_W, 0 * FRAME_H))
    sheet.paste(draw_front_frame(1), (1 * FRAME_W, 0 * FRAME_H))
    sheet.paste(draw_front_frame(2), (2 * FRAME_W, 0 * FRAME_H))
    sheet.paste(draw_front_frame(3), (3 * FRAME_W, 0 * FRAME_H))

    # Row 1: UP
    sheet.paste(draw_back_frame(0), (0 * FRAME_W, 1 * FRAME_H))
    sheet.paste(draw_back_frame(1), (1 * FRAME_W, 1 * FRAME_H))
    sheet.paste(draw_back_frame(2), (2 * FRAME_W, 1 * FRAME_H))
    sheet.paste(draw_back_frame(3), (3 * FRAME_W, 1 * FRAME_H))

    # Row 2: LEFT
    left_0 = draw_left_frame(0)
    left_1 = draw_left_frame(1)
    left_2 = draw_left_frame(2)
    left_3 = draw_left_frame(3)
    sheet.paste(left_0, (0 * FRAME_W, 2 * FRAME_H))
    sheet.paste(left_1, (1 * FRAME_W, 2 * FRAME_H))
    sheet.paste(left_2, (2 * FRAME_W, 2 * FRAME_H))
    sheet.paste(left_3, (3 * FRAME_W, 2 * FRAME_H))

    # Row 3: RIGHT (зеркалим кадры LEFT)
    sheet.paste(left_0.transpose(Image.FLIP_LEFT_RIGHT), (0 * FRAME_W, 3 * FRAME_H))
    sheet.paste(left_1.transpose(Image.FLIP_LEFT_RIGHT), (1 * FRAME_W, 3 * FRAME_H))
    sheet.paste(left_2.transpose(Image.FLIP_LEFT_RIGHT), (2 * FRAME_W, 3 * FRAME_H))
    sheet.paste(left_3.transpose(Image.FLIP_LEFT_RIGHT), (3 * FRAME_W, 3 * FRAME_H))

    sheet.save(output_path, "PNG")
    print(f"Spritesheet successfully generated at: {output_path}")

if __name__ == "__main__":
    build_spritesheet("assets/characters/marina_pixel_spritesheet.png")
