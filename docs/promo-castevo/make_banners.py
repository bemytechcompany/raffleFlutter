"""Assets y bocetos del banner de Castevo para Raffle (a 3x: 1 dp = 3 px)."""
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO = r"C:\Users\brahi\Documents\GitHub\raffleFlutter"
OUT = os.path.join(REPO, "docs", "promo-castevo")
LOGO = r"C:\Users\brahi\AppData\Local\Temp\claude\f99fa9ba2866c5f9\cba3c8e7-e63d-4b9a-8b79-5f459bb420b4\images\9.png"
SHOT = r"C:\Users\brahi\AppData\Local\Temp\claude\s\925345292348\scratchpad\work\lista_avisos.png"
FONTS = os.path.join(REPO, "google_fonts")

PURPLE = (126, 49, 235)
PURPLE_DARK = (96, 28, 196)
LILAC = (226, 211, 252)
WHITE = (255, 255, 255)
CARD = (30, 30, 30)


def font(bold, size):
    return ImageFont.truetype(os.path.join(FONTS, "Poppins-Bold.ttf" if bold else "Poppins-Regular.ttf"), size)


def cube_icon(height):
    """El símbolo de cubos del logo, en blanco sobre transparente."""
    src = Image.open(LOGO).convert("RGB")
    box = src.crop((60, 58, 140, 114))
    lum = box.convert("L")
    base = 0.299 * PURPLE[0] + 0.587 * PURPLE[1] + 0.114 * PURPLE[2]
    alpha = lum.point(lambda v: max(0, min(255, int((v - base) / (255 - base) * 255))))
    alpha = alpha.crop(alpha.getbbox())
    w = round(alpha.width * height / alpha.height)
    alpha = alpha.resize((w * 2, height * 2), Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.6))
    alpha = alpha.point(lambda v: 255 if v > 120 else int(v * 1.6))
    alpha = alpha.resize((w, height), Image.LANCZOS)
    icon = Image.new("RGBA", (w, height), WHITE + (0,))
    icon.putalpha(alpha)
    return icon


def rounded(size, radius, fill):
    im = Image.new("RGBA", size, (0, 0, 0, 0))
    ImageDraw.Draw(im).rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), radius, fill=fill)
    return im


def purple_card(size):
    """Fondo morado plano con dos círculos suaves de adorno."""
    w, h = size
    card = rounded(size, 42, PURPLE + (255,))
    deco = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(deco)
    d.ellipse((w - 330, -170, w + 170, 330), fill=(255, 255, 255, 22))
    d.ellipse((w - 560, h - 120, w - 260, h + 180), fill=(255, 255, 255, 14))
    mask = rounded(size, 42, (255, 255, 255, 255)).split()[3]
    card.alpha_composite(Image.composite(deco, Image.new("RGBA", size, (0, 0, 0, 0)), mask))
    return card


def close_button(card):
    """X de cerrar: círculo de 24 dp dentro de un área táctil de 48 dp."""
    # Capa aparte: dibujar un color semitransparente directo sobre la imagen
    # reemplaza el morado por un hueco transparente en vez de mezclarlo.
    over = Image.new("RGBA", card.size, (0, 0, 0, 0))
    cx, cy, r = card.width - 54, 54, 36
    ImageDraw.Draw(over).ellipse((cx - r, cy - r, cx + r, cy + r), fill=(255, 255, 255, 46))
    card.alpha_composite(over)
    d = ImageDraw.Draw(card)
    k = 13
    d.line((cx - k, cy - k, cx + k, cy + k), fill=WHITE, width=6)
    d.line((cx - k, cy + k, cx + k, cy - k), fill=WHITE, width=6)


def cta(card, x, y, label):
    d = ImageDraw.Draw(card)
    f = font(True, 36)
    tw = d.textlength(label, font=f)
    w, h = int(tw + 96), 96
    d.rounded_rectangle((x, y, x + w, y + h), 48, fill=WHITE)
    d.text((x + 48, y + h / 2), label, font=f, fill=PURPLE_DARK, anchor="lm")
    return w


def dots(card, active, total=3):
    d = ImageDraw.Draw(card)
    gap, y = 30, card.height - 30
    x0 = card.width / 2 - gap * (total - 1) / 2
    for i in range(total):
        x = x0 + i * gap
        if i == active:
            d.rounded_rectangle((x - 18, y - 7, x + 18, y + 7), 7, fill=WHITE)
        else:
            d.ellipse((x - 7, y - 7, x + 7, y + 7), fill=(255, 255, 255, 110))


SIZE = (1080, 360)   # 360 x 120 dp


def single_card():
    """Recomendado: un solo banner con las tres ideas juntas."""
    card = purple_card(SIZE)
    logo = Image.open(os.path.join(OUT, "castevo-logo-vertical-blanco.png"))
    h = 230
    logo = logo.resize((round(logo.width * h / logo.height), h), Image.LANCZOS)
    card.alpha_composite(logo, (48, (SIZE[1] - h) // 2))
    d = ImageDraw.Draw(card)
    x = 48 + logo.width + 48
    d.text((x, 64), "Gestiona todo tu negocio", font=font(True, 46), fill=WHITE)
    d.text((x, 128), "con castevo.com", font=font(False, 38), fill=LILAC)
    d.text((x, 188), "Un producto de BEMYTECH", font=font(False, 27), fill=(255, 255, 255, 190))
    cta(card, x, 236, "Conocer")
    close_button(card)
    return card


SLIDES = [
    ("Gestiona todo tu negocio", "Ventas, inventario y clientes", "en un solo lugar"),
    ("castevo.com", "Todo tu negocio,", "en un solo lugar"),
    ("Un producto de BEMYTECH", "Los creadores de Raffle", ""),
]


def slide(i):
    card = purple_card(SIZE)
    icon = cube_icon(130)
    card.alpha_composite(icon, (54, 70))
    d = ImageDraw.Draw(card)
    x = 54 + icon.width + 44
    title, l1, l2 = SLIDES[i]
    d.text((x, 54), title, font=font(True, 50 if i != 1 else 62), fill=WHITE)
    y = 128 if i != 1 else 142
    d.text((x, y), l1, font=font(False, 34), fill=LILAC)
    if l2:
        d.text((x, y + 46), l2, font=font(False, 34), fill=LILAC)
    cta(card, SIZE[0] - 54 - 300, SIZE[1] - 150, "Conocer")
    close_button(card)
    dots(card, i)
    return card


def other_products_card():
    """Tarjeta para «Otros productos de BEMYTECH» (tema oscuro de la app)."""
    w, h = 1080, 420
    card = rounded((w, h), 36, CARD + (255,))
    d = ImageDraw.Draw(card)
    d.text((48, 40), "OTROS PRODUCTOS DE BEMYTECH", font=font(True, 28), fill=(170, 170, 170))
    band = rounded((w - 96, 120), 28, PURPLE + (255,))
    logo = Image.open(os.path.join(OUT, "castevo-logo-horizontal-blanco.png"))
    lh = 84
    logo = logo.resize((round(logo.width * lh / logo.height), lh), Image.LANCZOS)
    band.alpha_composite(logo, (36, (120 - lh) // 2))
    card.alpha_composite(band, (48, 96))
    d.text((48, 236), "Todo tu negocio, en un solo lugar: ventas, inventario y clientes.",
           font=font(False, 30), fill=(210, 210, 210))
    by = 300
    f = font(True, 34)
    d.rounded_rectangle((48, by, w - 48, by + 88), 44, outline=(160, 110, 245), width=4)
    d.text((w / 2, by + 44), "Visitar castevo.com", font=f, fill=(196, 160, 250), anchor="mm")
    return card


def phone_mockup(card):
    """El banner en la lista de Rifas, debajo de la búsqueda y los filtros."""
    shot = Image.open(SHOT).convert("RGBA")
    W, H = shot.size                      # 1280 x 2856 (emulador)
    cut = 720                             # justo debajo de los filtros
    m = 48
    bw = W - 2 * m
    banner = card.resize((bw, round(card.height * bw / card.width)), Image.LANCZOS)
    gap = 40
    out = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    out.alpha_composite(shot.crop((0, 0, W, cut)), (0, 0))
    out.alpha_composite(banner, (m, cut + 8))
    rest = shot.crop((0, cut, W, H - banner.height - gap - 8 - 330))
    out.alpha_composite(rest, (0, cut + banner.height + gap))
    bottom = shot.crop((0, H - 560, W, H))  # barra inferior y botón + en su sitio
    out.alpha_composite(bottom, (0, H - 560))
    return out


def main():
    os.makedirs(OUT, exist_ok=True)
    single = single_card()
    single.save(os.path.join(OUT, "banner-castevo-recomendado.png"))
    for i in range(3):
        slide(i).save(os.path.join(OUT, f"banner-castevo-carrusel-{i + 1}.png"))
    other_products_card().save(os.path.join(OUT, "tarjeta-otros-productos.png"))
    cube_icon(512).save(os.path.join(OUT, "castevo-simbolo-blanco.png"))
    phone_mockup(single).convert("RGB").resize((640, 1428), Image.LANCZOS).save(
        os.path.join(OUT, "boceto-lista-rifas.png"))
    print("listo:", sorted(os.listdir(OUT)))


if __name__ == "__main__":
    main()
