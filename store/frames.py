import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ORDER = ['home', 'add', 'wallet', 'stats', 'accounts', 'categories', 'dark']
CAP = {
 'en': [('Know where your money goes', 'Balance, this month and a daily budget at a glance'),
        ('Add in seconds', 'Amount, category, account. Done.'),
        ('Apple Wallet, automatically', 'Card payments are recorded by themselves'),
        ('Clear statistics', 'Spending by category, by day, month and year'),
        ('Every account and currency', 'One total at the National Bank of Ukraine rate'),
        ('Your categories, your way', 'Group them and give them your own colours'),
        ('Easy on the eyes at night', 'Light and dark themes. No ads, no tracking')],
 'uk': [('Знайте, куди йдуть гроші', 'Баланс, підсумки місяця й бюджет на день'),
        ('Запис за секунди', 'Сума, категорія, рахунок. Готово.'),
        ('Apple Wallet автоматично', 'Оплати карткою записуються самі'),
        ('Зрозуміла статистика', 'Витрати за категоріями: день, місяць, рік'),
        ('Усі рахунки й валюти', 'Один баланс за курсом НБУ'),
        ('Категорії під вас', 'Групуйте й обирайте власні кольори'),
        ('Темна тема для вечора', 'Світла й темна теми. Без реклами й стеження')],
 'de': [('Wissen, wohin das Geld geht', 'Saldo, Monat und Tagesbudget auf einen Blick'),
        ('In Sekunden erfasst', 'Betrag, Kategorie, Konto. Fertig.'),
        ('Apple Wallet, automatisch', 'Kartenzahlungen werden von selbst erfasst'),
        ('Klare Statistik', 'Ausgaben nach Kategorie, Tag, Monat und Jahr'),
        ('Alle Konten und Währungen', 'Eine Summe zum Kurs der ukrainischen Nationalbank'),
        ('Kategorien nach deinem Geschmack', 'Gruppieren und eigene Farben vergeben'),
        ('Angenehm am Abend', 'Helles und dunkles Design. Keine Werbung, kein Tracking')],
 'fr': [('Voyez où va votre argent', 'Solde, mois en cours et budget du jour'),
        ('Ajout en quelques secondes', 'Montant, catégorie, compte. C’est fait.'),
        ('Apple Wallet, automatiquement', 'Les paiements par carte s’enregistrent seuls'),
        ('Des statistiques claires', 'Dépenses par catégorie, jour, mois et année'),
        ('Tous vos comptes et devises', 'Un total au taux de la Banque nationale d’Ukraine'),
        ('Vos catégories, à votre façon', 'Regroupez-les et choisissez leurs couleurs'),
        ('Doux pour les yeux le soir', 'Thèmes clair et sombre. Sans pub ni pistage')],
 'it': [('Sai dove vanno i tuoi soldi', 'Saldo, mese e budget giornaliero a colpo d’occhio'),
        ('Aggiungi in pochi secondi', 'Importo, categoria, conto. Fatto.'),
        ('Apple Wallet, in automatico', 'I pagamenti con carta si registrano da soli'),
        ('Statistiche chiare', 'Spese per categoria, giorno, mese e anno'),
        ('Tutti i conti e le valute', 'Un totale al cambio della Banca nazionale d’Ucraina'),
        ('Le tue categorie, a modo tuo', 'Raggruppale e scegli i tuoi colori'),
        ('Riposante di sera', 'Tema chiaro e scuro. Niente pubblicità né tracciamento')],
 'nl': [('Weet waar je geld heen gaat', 'Saldo, deze maand en dagbudget in één oogopslag'),
        ('In seconden toegevoegd', 'Bedrag, categorie, rekening. Klaar.'),
        ('Apple Wallet, automatisch', 'Kaartbetalingen worden vanzelf vastgelegd'),
        ('Heldere statistieken', 'Uitgaven per categorie, dag, maand en jaar'),
        ('Alle rekeningen en valuta', 'Eén totaal tegen de koers van de Oekraïense Nationale Bank'),
        ('Jouw categorieën, jouw manier', 'Groepeer ze en kies je eigen kleuren'),
        ('Prettig in de avond', 'Licht en donker thema. Geen advertenties, geen tracking')],
 'pl': [('Wiesz, na co idą pieniądze', 'Saldo, ten miesiąc i budżet na dziś'),
        ('Dodawanie w kilka sekund', 'Kwota, kategoria, konto. Gotowe.'),
        ('Apple Wallet automatycznie', 'Płatności kartą zapisują się same'),
        ('Czytelne statystyki', 'Wydatki według kategorii: dzień, miesiąc, rok'),
        ('Wszystkie konta i waluty', 'Jedno saldo po kursie Narodowego Banku Ukrainy'),
        ('Kategorie po Twojemu', 'Grupuj je i nadawaj własne kolory'),
        ('Przyjemny wieczorem', 'Jasny i ciemny motyw. Bez reklam i śledzenia')],
 'cs': [('Víte, kam jdou peníze', 'Zůstatek, tento měsíc a denní rozpočet'),
        ('Přidání za pár sekund', 'Částka, kategorie, účet. Hotovo.'),
        ('Apple Wallet automaticky', 'Platby kartou se zapíší samy'),
        ('Přehledné statistiky', 'Výdaje podle kategorií: den, měsíc, rok'),
        ('Všechny účty a měny', 'Jeden zůstatek podle kurzu Národní banky Ukrajiny'),
        ('Kategorie podle vás', 'Seskupujte je a dejte jim vlastní barvy'),
        ('Příjemné večer', 'Světlý a tmavý motiv. Bez reklam a sledování')],
}

W, H = 1320, 2868
FONT = '/System/Library/Fonts/SFNS.ttf'

def font(size, weight):
    f = ImageFont.truetype(FONT, size)
    try:
        f.set_variation_by_axes([100, 28 if size < 80 else 80, 400, weight])
    except Exception:
        pass
    return f

def wrap(d, text, f, maxw):
    words, lines, cur = text.split(), [], ''
    for w in words:
        t = (cur + ' ' + w).strip()
        if d.textlength(t, font=f) <= maxw:
            cur = t
        else:
            lines.append(cur); cur = w
    lines.append(cur)
    return lines

def frame(lang, i, shot, out):
    dark = ORDER[i] == 'dark'
    bg, fg, sub = ((17, 17, 17), (245, 245, 245), (160, 160, 160)) if dark else ((242, 242, 240), (17, 17, 17), (110, 110, 110))
    im = Image.new('RGB', (W, H), bg)
    d = ImageDraw.Draw(im)
    title, subtitle = CAP[lang][i]
    tf, sf = font(100, 700), font(50, 400)
    y = 170
    for ln in wrap(d, title, tf, W - 160):
        d.text((W / 2, y), ln, font=tf, fill=fg, anchor='ma'); y += 122
    y += 22
    for ln in wrap(d, subtitle, sf, W - 200):
        d.text((W / 2, y), ln, font=sf, fill=sub, anchor='ma'); y += 66
    top = max(y + 70, 620)
    s = Image.open(shot).convert('RGB')
    sh = H - top + 140  # runs off the bottom edge a little
    sw = int(s.width * sh / s.height)
    if sw > W - 180:
        sw = W - 180; sh = int(s.height * sw / s.width)
    s = s.resize((sw, sh), Image.LANCZOS)
    r = 80
    mask = Image.new('L', (sw, sh), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, sw - 1, sh - 1), r, fill=255)
    x = (W - sw) // 2
    # soft shadow + hairline border
    shadow = Image.new('L', (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle((x, top + 18, x + sw, top + sh + 18), r, fill=90 if not dark else 0)
    shadow = shadow.filter(ImageFilter.GaussianBlur(36))
    im.paste(Image.new('RGB', (W, H), (0, 0, 0)), (0, 0), shadow)
    border = (210, 210, 210) if not dark else (60, 60, 60)
    ImageDraw.Draw(im).rounded_rectangle((x - 3, top - 3, x + sw + 2, top + sh + 2), r + 3, fill=border)
    im.paste(s, (x, top), mask)
    im.save(out, 'PNG')

if __name__ == '__main__':
    os.makedirs('framed', exist_ok=True)
    for lang in CAP:
        for i, n in enumerate(ORDER):
            frame(lang, i, f'raw/{lang}_{n}.png', f'framed/{lang}_{i + 1}_{n}.png')
    print('done')
