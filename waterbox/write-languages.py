#!/usr/bin/env python3
"""Writes the core's language tables, waterbox/languages/<code>.json, one for
each of the 26 languages Chimera has, from waterbox/languages/en.json (which
gen-config.py and the code's keys fill) and the translations below.

Every key of the English table must have a text in every language here; the
script stops and names what is missing. Names are written as they are, in
every language (tests/check-names.py checks it): ScummVM, Roland, MT-32,
CM-32L, AdLib, IBM PCjr, Creative Music System, MAME, DOSBox, Nuked, OPL,
Deflate, OpenGL, TinyGL, Mesa, softpipe, and the games named. A language whose grammar puts endings on names says the sentence
with a common noun beside the name.

The texts were translated from the English by an AI model (Claude) and have
not been read by a speaker of each language; a correction is welcome.

usage: write-languages.py
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
LANG = os.path.join(HERE, "languages")

MACHINE = {
    "de": "Es ist Teil der Maschine, daher braucht ein Film denselben Wert.",
    "es": "Forma parte de la máquina, así que una película necesita el mismo valor.",
    "fr": "Cela fait partie de la machine, donc un film a besoin de la même valeur.",
    "it": "Fa parte della macchina, quindi un filmato ha bisogno dello stesso valore.",
    "ja": "マシンの一部なので、ムービーには同じ値が必要です。",
    "pt": "Faz parte da máquina, então um filme precisa do mesmo valor.",
    "zh_CN": "它是机器的一部分，因此录像需要相同的值。",
    "ko": "기계의 일부이므로 무비에는 같은 값이 필요합니다.",
    "zh_TW": "它是機器的一部分，因此影片需要相同的值。",
    "ru": "Это часть машины, поэтому записи нужно то же значение.",
    "uk": "Це частина машини, тому запису потрібне те саме значення.",
    "pl": "To część maszyny, więc film potrzebuje tej samej wartości.",
    "cs": "Je to součást stroje, takže film potřebuje stejnou hodnotu.",
    "nl": "Het hoort bij de machine, dus een film heeft dezelfde waarde nodig.",
    "sv": "Det är en del av maskinen, så en film behöver samma värde.",
    "da": "Det er en del af maskinen, så en film skal have samme værdi.",
    "nb": "Det er en del av maskinen, så en film trenger samme verdi.",
    "fi": "Tämä kuuluu koneeseen, joten tallenne tarvitsee saman arvon.",
    "tr": "Makinenin bir parçasıdır, bu yüzden bir film aynı değere ihtiyaç duyar.",
    "hu": "A gép része, ezért egy felvételnek ugyanaz az érték kell.",
    "ro": "Face parte din mașină, deci un film are nevoie de aceeași valoare.",
    "el": "Είναι μέρος του μηχανήματος, άρα μια ταινία χρειάζεται την ίδια τιμή.",
    "id": "Ini bagian dari mesin, jadi sebuah movie memerlukan nilai yang sama.",
    "vi": "Đây là một phần của máy, nên một movie cần cùng giá trị.",
    "ca": "Forma part de la màquina, de manera que una pel·lícula necessita el mateix valor.",
}

# key -> {language: text}; "{M}" is the sentence above
T = {}


def t(key, **texts):
    T[key] = texts


t("error.game_missing",
  de="Das Zip des Spiels, %1, konnte nicht geöffnet werden.",
  es="No se pudo abrir el zip del juego, %1.",
  fr="Le zip du jeu, %1, n'a pas pu être ouvert.",
  it="Non è stato possibile aprire lo zip del gioco, %1.",
  ja="ゲームの zip、%1 を開けませんでした。",
  pt="Não foi possível abrir o zip do jogo, %1.",
  zh_CN="无法打开游戏的 zip 文件 %1。",
  ko="게임의 zip 파일 %1을(를) 열 수 없습니다.",
  zh_TW="無法開啟遊戲的 zip 檔 %1。",
  ru="Не удалось открыть zip-архив игры, %1.",
  uk="Не вдалося відкрити zip-архів гри, %1.",
  pl="Nie udało się otworzyć pliku zip gry, %1.",
  cs="Soubor zip se hrou, %1, nešlo otevřít.",
  nl="De zip van het spel, %1, kon niet worden geopend.",
  sv="Spelets zip-fil, %1, kunde inte öppnas.",
  da="Spillets zip-fil, %1, kunne ikke åbnes.",
  nb="Spillets zip-fil, %1, kunne ikke åpnes.",
  fi="Pelin zip-tiedostoa %1 ei voitu avata.",
  tr="Oyunun zip dosyası, %1, açılamadı.",
  hu="A játék zip-fájlját (%1) nem sikerült megnyitni.",
  ro="Fișierul zip al jocului, %1, nu a putut fi deschis.",
  el="Το zip του παιχνιδιού, %1, δεν άνοιξε.",
  id="Zip game, %1, tidak dapat dibuka.",
  vi="Không mở được tệp zip của trò chơi, %1.",
  ca="No s'ha pogut obrir el zip del joc, %1.")

t("error.no_game",
  de="ScummVM hat in %1 kein Spiel gefunden, das es kennt. Geben Sie den Ordner des Spiels als Zip an: die Dateien, mit denen das Spiel installiert wurde, kein Installationsprogramm und kein Disc-Abbild.",
  es="ScummVM no encontró en %1 ningún juego que conozca. Dé la carpeta del juego como un zip: los archivos con los que se instaló el juego, no un instalador ni una imagen de disco.",
  fr="ScummVM n'a trouvé dans %1 aucun jeu qu'il connaît. Donnez le dossier du jeu sous forme de zip : les fichiers du jeu installé, pas un programme d'installation ni une image de disque.",
  it="ScummVM non ha trovato in %1 nessun gioco che conosce. Fornisci la cartella del gioco come zip: i file con cui il gioco è stato installato, non un programma di installazione né un'immagine disco.",
  ja="ScummVM は %1 の中に知っているゲームを見つけられませんでした。ゲームのフォルダーを zip で指定してください。インストーラーやディスクイメージではなく、インストールされたゲームのファイルです。",
  pt="O ScummVM não encontrou em %1 nenhum jogo que conheça. Forneça a pasta do jogo como um zip: os arquivos com que o jogo foi instalado, não um instalador nem uma imagem de disco.",
  zh_CN="ScummVM 在 %1 中没有找到它认识的游戏。请把游戏的文件夹打包成 zip：即游戏安装后的文件，而不是安装程序或光盘映像。",
  ko="ScummVM이 %1에서 아는 게임을 찾지 못했습니다. 게임 폴더를 zip으로 주십시오. 설치 프로그램이나 디스크 이미지가 아니라, 설치된 게임의 파일이어야 합니다.",
  zh_TW="ScummVM 在 %1 中沒有找到它認得的遊戲。請把遊戲的資料夾打包成 zip：也就是遊戲安裝後的檔案，而不是安裝程式或光碟映像檔。",
  ru="ScummVM не нашёл в %1 ни одной знакомой ему игры. Дайте папку игры в виде zip-архива: файлы установленной игры, а не установщик и не образ диска.",
  uk="ScummVM не знайшов у %1 жодної знайомої йому гри. Дайте теку гри у вигляді zip-архіву: файли встановленої гри, а не інсталятор і не образ диска.",
  pl="Program ScummVM nie znalazł w %1 żadnej gry, którą zna. Podaj folder gry jako plik zip: pliki zainstalowanej gry, a nie instalator ani obraz płyty.",
  cs="Program ScummVM v %1 nenašel žádnou hru, kterou zná. Zadejte složku hry jako zip: soubory nainstalované hry, ne instalační program ani obraz disku.",
  nl="ScummVM vond in %1 geen spel dat het kent. Geef de map van het spel als zip: de bestanden waarmee het spel geïnstalleerd is, geen installatieprogramma of schijfimage.",
  sv="ScummVM hittade inget spel som det känner till i %1. Ge spelets mapp som en zip-fil: filerna som spelet installerades med, inte ett installationsprogram eller en skivavbild.",
  da="ScummVM fandt intet spil, det kender, i %1. Giv spillets mappe som en zip-fil: de filer, spillet blev installeret med, ikke et installationsprogram eller et diskaftryk.",
  nb="ScummVM fant ikke noe spill det kjenner i %1. Gi spillets mappe som en zip-fil: filene spillet ble installert med, ikke et installasjonsprogram eller et diskbilde.",
  fi="ScummVM-ohjelma ei löytänyt tiedostosta %1 yhtään tuntemaansa peliä. Anna pelin kansio zip-tiedostona: asennetun pelin tiedostot, ei asennusohjelmaa eikä levykuvaa.",
  tr="ScummVM programı %1 içinde tanıdığı bir oyun bulamadı. Oyunun klasörünü bir zip olarak verin: oyunun kurulu dosyaları, bir kurulum programı ya da disk görüntüsü değil.",
  hu="A ScummVM program nem talált ismert játékot ebben: %1. Adja meg a játék mappáját zip-fájlként: a telepített játék fájljait, ne telepítőt vagy lemezképet.",
  ro="Programul ScummVM nu a găsit în %1 niciun joc pe care să-l cunoască. Dați dosarul jocului ca zip: fișierele jocului instalat, nu un program de instalare sau o imagine de disc.",
  el="Το ScummVM δεν βρήκε στο %1 κανένα παιχνίδι που γνωρίζει. Δώστε τον φάκελο του παιχνιδιού ως zip: τα αρχεία του εγκατεστημένου παιχνιδιού, όχι πρόγραμμα εγκατάστασης ή εικόνα δίσκου.",
  id="ScummVM tidak menemukan game yang dikenalnya di %1. Berikan folder game sebagai zip: berkas game yang sudah terpasang, bukan program pemasang atau image disk.",
  vi="ScummVM không tìm thấy trò chơi nào nó biết trong %1. Hãy đưa thư mục của trò chơi dưới dạng zip: các tệp của trò chơi đã cài đặt, không phải trình cài đặt hay ảnh đĩa.",
  ca="ScummVM no ha trobat a %1 cap joc que conegui. Doneu la carpeta del joc com un zip: els fitxers amb què es va instal·lar el joc, no un instal·lador ni una imatge de disc.")

t("error.no_game_slot",
  de="Das Projekt hat kein Spiel. Ein ScummVM-Projekt braucht den Ordner des Spiels als Zip.",
  es="El proyecto no tiene juego. Un proyecto de ScummVM necesita la carpeta del juego como un zip.",
  fr="Le projet n'a pas de jeu. Un projet ScummVM a besoin du dossier du jeu sous forme de zip.",
  it="Il progetto non ha un gioco. Un progetto ScummVM ha bisogno della cartella del gioco come zip.",
  ja="プロジェクトにゲームがありません。ScummVM のプロジェクトには、ゲームのフォルダーの zip が必要です。",
  pt="O projeto não tem jogo. Um projeto do ScummVM precisa da pasta do jogo como um zip.",
  zh_CN="项目中没有游戏。ScummVM 项目需要把游戏的文件夹打包成 zip。",
  ko="프로젝트에 게임이 없습니다. ScummVM 프로젝트에는 게임 폴더의 zip이 필요합니다.",
  zh_TW="專案中沒有遊戲。ScummVM 專案需要把遊戲的資料夾打包成 zip。",
  ru="В проекте нет игры. Проекту ScummVM нужна папка игры в виде zip-архива.",
  uk="У проєкті немає гри. Проєкту ScummVM потрібна тека гри у вигляді zip-архіву.",
  pl="Projekt nie ma gry. Projekt programu ScummVM potrzebuje folderu gry jako pliku zip.",
  cs="Projekt nemá žádnou hru. Projekt programu ScummVM potřebuje složku hry jako zip.",
  nl="Het project heeft geen spel. Een ScummVM-project heeft de map van het spel als zip nodig.",
  sv="Projektet har inget spel. Ett ScummVM-projekt behöver spelets mapp som en zip-fil.",
  da="Projektet har intet spil. Et ScummVM-projekt skal have spillets mappe som en zip-fil.",
  nb="Prosjektet har ikke noe spill. Et ScummVM-prosjekt trenger spillets mappe som en zip-fil.",
  fi="Projektissa ei ole peliä. ScummVM-projekti tarvitsee pelin kansion zip-tiedostona.",
  tr="Projede oyun yok. Bir ScummVM projesi oyunun klasörüne bir zip olarak ihtiyaç duyar.",
  hu="A projektben nincs játék. Egy ScummVM-projekthez a játék mappája kell zip-fájlként.",
  ro="Proiectul nu are niciun joc. Un proiect ScummVM are nevoie de dosarul jocului ca zip.",
  el="Το έργο δεν έχει παιχνίδι. Ένα έργο του ScummVM χρειάζεται τον φάκελο του παιχνιδιού ως zip.",
  id="Proyek tidak memiliki game. Proyek ScummVM memerlukan folder game sebagai zip.",
  vi="Dự án không có trò chơi. Một dự án ScummVM cần thư mục của trò chơi dưới dạng zip.",
  ca="El projecte no té cap joc. Un projecte de ScummVM necessita la carpeta del joc com un zip.")

t("error.no_memory",
  de="Dem Kern ging beim Start der Speicher aus.",
  es="El núcleo se quedó sin memoria al arrancar.",
  fr="Le cœur a manqué de mémoire au démarrage.",
  it="Il core ha esaurito la memoria durante l'avvio.",
  ja="起動中にコアのメモリーが足りなくなりました。",
  pt="O núcleo ficou sem memória ao iniciar.",
  zh_CN="核心在启动时内存不足。",
  ko="코어가 시작하는 동안 메모리가 부족해졌습니다.",
  zh_TW="核心在啟動時記憶體不足。",
  ru="Ядру не хватило памяти при запуске.",
  uk="Ядру забракло пам'яті під час запуску.",
  pl="Rdzeniowi zabrakło pamięci podczas uruchamiania.",
  cs="Jádru při spouštění došla paměť.",
  nl="De core had bij het starten te weinig geheugen.",
  sv="Kärnan fick slut på minne när den startade.",
  da="Kernen løb tør for hukommelse under opstarten.",
  nb="Kjernen gikk tom for minne under oppstarten.",
  fi="Ytimen muisti loppui käynnistyksen aikana.",
  tr="Çekirdeğin belleği başlarken tükendi.",
  hu="A magnak indulás közben elfogyott a memóriája.",
  ro="Nucleul a rămas fără memorie la pornire.",
  el="Ο πυρήνας έμεινε χωρίς μνήμη κατά την εκκίνηση.",
  id="Core kehabisan memori saat memulai.",
  vi="Core đã hết bộ nhớ khi khởi động.",
  ca="El nucli s'ha quedat sense memòria en arrencar.")

t("error.not_zip",
  de="%1 ist keine Zip-Datei, die dieser Kern lesen kann, oder sie ist beschädigt.",
  es="%1 no es un archivo zip que este núcleo pueda leer, o está dañado.",
  fr="%1 n'est pas un fichier zip que ce cœur sait lire, ou il est endommagé.",
  it="%1 non è un file zip che questo core sa leggere, oppure è danneggiato.",
  ja="%1 はこのコアが読める zip ファイルではないか、壊れています。",
  pt="%1 não é um arquivo zip que este núcleo consiga ler, ou está danificado.",
  zh_CN="%1 不是本核心能读取的 zip 文件，或者已经损坏。",
  ko="%1은(는) 이 코어가 읽을 수 있는 zip 파일이 아니거나 손상되었습니다.",
  zh_TW="%1 不是本核心能讀取的 zip 檔，或者已經損壞。",
  ru="%1 — не zip-файл, который может прочитать это ядро, или он повреждён.",
  uk="%1 — не zip-файл, який може прочитати це ядро, або він пошкоджений.",
  pl="%1 nie jest plikiem zip, który ten rdzeń potrafi odczytać, albo jest uszkodzony.",
  cs="%1 není soubor zip, který toto jádro umí přečíst, nebo je poškozený.",
  nl="%1 is geen zip-bestand dat deze core kan lezen, of het is beschadigd.",
  sv="%1 är inte en zip-fil som den här kärnan kan läsa, eller så är den skadad.",
  da="%1 er ikke en zip-fil, denne kerne kan læse, eller den er beskadiget.",
  nb="%1 er ikke en zip-fil denne kjernen kan lese, eller den er skadet.",
  fi="%1 ei ole zip-tiedosto, jonka tämä ydin osaa lukea, tai se on vioittunut.",
  tr="%1, bu çekirdeğin okuyabildiği bir zip dosyası değil ya da bozuk.",
  hu="%1 nem olyan zip-fájl, amelyet ez a mag olvasni tud, vagy sérült.",
  ro="%1 nu este un fișier zip pe care acest nucleu îl poate citi sau este deteriorat.",
  el="Το %1 δεν είναι αρχείο zip που μπορεί να διαβάσει αυτός ο πυρήνας ή είναι κατεστραμμένο.",
  id="%1 bukan berkas zip yang dapat dibaca core ini, atau berkas itu rusak.",
  vi="%1 không phải tệp zip mà core này đọc được, hoặc tệp đã hỏng.",
  ca="%1 no és un fitxer zip que aquest nucli pugui llegir, o està malmès.")


t("error.scummvm",
  de="ScummVM konnte das Spiel nicht ausführen: %1",
  es="ScummVM no pudo ejecutar el juego: %1",
  fr="ScummVM n'a pas pu lancer le jeu : %1",
  it="ScummVM non è riuscito ad avviare il gioco: %1",
  ja="ScummVM はゲームを実行できませんでした: %1",
  pt="O ScummVM não conseguiu executar o jogo: %1",
  zh_CN="ScummVM 无法运行该游戏：%1",
  ko="ScummVM이 게임을 실행하지 못했습니다: %1",
  zh_TW="ScummVM 無法執行此遊戲：%1",
  ru="ScummVM не смог запустить игру: %1",
  uk="ScummVM не зміг запустити гру: %1",
  pl="Program ScummVM nie mógł uruchomić gry: %1",
  cs="Program ScummVM nemohl hru spustit: %1",
  nl="ScummVM kon het spel niet uitvoeren: %1",
  sv="ScummVM kunde inte köra spelet: %1",
  da="ScummVM kunne ikke køre spillet: %1",
  nb="ScummVM kunne ikke kjøre spillet: %1",
  fi="ScummVM-ohjelma ei pystynyt ajamaan peliä: %1",
  tr="ScummVM programı oyunu çalıştıramadı: %1",
  hu="A ScummVM program nem tudta futtatni a játékot: %1",
  ro="Programul ScummVM nu a putut rula jocul: %1",
  el="Το ScummVM δεν μπόρεσε να τρέξει το παιχνίδι: %1",
  id="ScummVM tidak dapat menjalankan game: %1",
  vi="ScummVM không chạy được trò chơi: %1",
  ca="ScummVM no ha pogut executar el joc: %1")

t("error.zip_empty",
  de="%1 enthält keine Dateien.",
  es="%1 no contiene archivos.",
  fr="%1 ne contient aucun fichier.",
  it="%1 non contiene file.",
  ja="%1 にはファイルがありません。",
  pt="%1 não contém arquivos.",
  zh_CN="%1 中没有文件。",
  ko="%1에 파일이 없습니다.",
  zh_TW="%1 中沒有檔案。",
  ru="В %1 нет файлов.",
  uk="У %1 немає файлів.",
  pl="%1 nie zawiera żadnych plików.",
  cs="%1 neobsahuje žádné soubory.",
  nl="%1 bevat geen bestanden.",
  sv="%1 innehåller inga filer.",
  da="%1 indeholder ingen filer.",
  nb="%1 inneholder ingen filer.",
  fi="Tiedostossa %1 ei ole tiedostoja.",
  tr="%1 hiç dosya içermiyor.",
  hu="%1 nem tartalmaz fájlokat.",
  ro="%1 nu conține niciun fișier.",
  el="Το %1 δεν περιέχει αρχεία.",
  id="%1 tidak berisi berkas apa pun.",
  vi="%1 không chứa tệp nào.",
  ca="%1 no conté cap fitxer.")

t("error.zip_encrypted",
  de="%1 im Zip ist durch ein Passwort geschützt. Erstellen Sie das Zip ohne Passwort neu.",
  es="%1, dentro del zip, está protegido con contraseña. Vuelva a crear el zip sin ella.",
  fr="%1, dans le zip, est protégé par un mot de passe. Refaites le zip sans mot de passe.",
  it="%1 nello zip è protetto da password. Crea di nuovo lo zip senza password.",
  ja="zip 内の %1 はパスワードで保護されています。パスワードなしで zip を作り直してください。",
  pt="%1, dentro do zip, está protegido por senha. Crie o zip de novo sem senha.",
  zh_CN="zip 中的 %1 受密码保护。请不加密码重新制作 zip。",
  ko="zip 안의 %1이(가) 암호로 보호되어 있습니다. 암호 없이 zip을 다시 만드십시오.",
  zh_TW="zip 中的 %1 受密碼保護。請不加密碼重新製作 zip。",
  ru="%1 в zip-архиве защищён паролем. Создайте архив заново без пароля.",
  uk="%1 у zip-архіві захищений паролем. Створіть архів заново без пароля.",
  pl="%1 w pliku zip jest chroniony hasłem. Utwórz plik zip ponownie bez hasła.",
  cs="%1 v souboru zip je chráněn heslem. Vytvořte zip znovu bez hesla.",
  nl="%1 in de zip is met een wachtwoord beveiligd. Maak de zip opnieuw zonder wachtwoord.",
  sv="%1 i zip-filen är skyddad med lösenord. Gör zip-filen igen utan lösenord.",
  da="%1 i zip-filen er beskyttet med en adgangskode. Lav zip-filen igen uden adgangskode.",
  nb="%1 i zip-filen er beskyttet med passord. Lag zip-filen på nytt uten passord.",
  fi="Zip-tiedoston sisältämä %1 on suojattu salasanalla. Tee zip-tiedosto uudelleen ilman salasanaa.",
  tr="Zip içindeki %1 parolayla korunuyor. Zip dosyasını parolasız yeniden oluşturun.",
  hu="A zipben lévő %1 jelszóval védett. Készítse el újra a zip-fájlt jelszó nélkül.",
  ro="%1 din zip este protejat cu parolă. Refaceți fișierul zip fără parolă.",
  el="Το %1 μέσα στο zip προστατεύεται με κωδικό. Φτιάξτε ξανά το zip χωρίς κωδικό.",
  id="%1 di dalam zip dilindungi kata sandi. Buat ulang zip tanpa kata sandi.",
  vi="%1 trong tệp zip được bảo vệ bằng mật khẩu. Hãy tạo lại tệp zip mà không có mật khẩu.",
  ca="%1, dins del zip, està protegit amb contrasenya. Torneu a fer el zip sense contrasenya.")

t("error.zip_method",
  de="%1 im Zip ist auf eine Art komprimiert, die dieser Kern nicht lesen kann. Erstellen Sie das Zip mit gewöhnlicher Komprimierung (Deflate) oder ohne Komprimierung neu.",
  es="%1, dentro del zip, está comprimido de una forma que este núcleo no puede leer. Vuelva a crear el zip con la compresión habitual (Deflate) o sin compresión.",
  fr="%1, dans le zip, est compressé d'une façon que ce cœur ne sait pas lire. Refaites le zip avec la compression habituelle (Deflate) ou sans compression.",
  it="%1 nello zip è compresso in un modo che questo core non sa leggere. Crea di nuovo lo zip con la compressione normale (Deflate) o senza compressione.",
  ja="zip 内の %1 は、このコアが読めない方式で圧縮されています。通常の圧縮 (Deflate) か無圧縮で zip を作り直してください。",
  pt="%1, dentro do zip, está comprimido de um jeito que este núcleo não consegue ler. Crie o zip de novo com a compressão comum (Deflate) ou sem compressão.",
  zh_CN="zip 中的 %1 使用了本核心无法读取的压缩方式。请用普通压缩（Deflate）或不压缩重新制作 zip。",
  ko="zip 안의 %1은(는) 이 코어가 읽을 수 없는 방식으로 압축되어 있습니다. 보통의 압축(Deflate)이나 압축 없이 zip을 다시 만드십시오.",
  zh_TW="zip 中的 %1 使用了本核心無法讀取的壓縮方式。請用一般壓縮（Deflate）或不壓縮重新製作 zip。",
  ru="%1 в zip-архиве сжат способом, который это ядро не умеет читать. Создайте архив заново с обычным сжатием (Deflate) или без сжатия.",
  uk="%1 у zip-архіві стиснутий способом, який це ядро не вміє читати. Створіть архів заново зі звичайним стисненням (Deflate) або без стиснення.",
  pl="%1 w pliku zip jest skompresowany w sposób, którego ten rdzeń nie potrafi odczytać. Utwórz plik zip ponownie ze zwykłą kompresją (Deflate) albo bez kompresji.",
  cs="%1 v souboru zip je zkomprimován způsobem, který toto jádro neumí přečíst. Vytvořte zip znovu s obvyklou kompresí (Deflate) nebo bez komprese.",
  nl="%1 in de zip is gecomprimeerd op een manier die deze core niet kan lezen. Maak de zip opnieuw met gewone compressie (Deflate) of zonder compressie.",
  sv="%1 i zip-filen är komprimerad på ett sätt som den här kärnan inte kan läsa. Gör zip-filen igen med vanlig komprimering (Deflate) eller ingen.",
  da="%1 i zip-filen er komprimeret på en måde, som denne kerne ikke kan læse. Lav zip-filen igen med almindelig komprimering (Deflate) eller ingen.",
  nb="%1 i zip-filen er komprimert på en måte denne kjernen ikke kan lese. Lag zip-filen på nytt med vanlig komprimering (Deflate) eller ingen.",
  fi="Zip-tiedoston sisältämä %1 on pakattu tavalla, jota tämä ydin ei osaa lukea. Tee zip-tiedosto uudelleen tavallisella pakkauksella (Deflate) tai ilman pakkausta.",
  tr="Zip içindeki %1, bu çekirdeğin okuyamadığı bir biçimde sıkıştırılmış. Zip dosyasını olağan sıkıştırmayla (Deflate) ya da sıkıştırmadan yeniden oluşturun.",
  hu="A zipben lévő %1 olyan módon van tömörítve, amelyet ez a mag nem tud olvasni. Készítse el újra a zip-fájlt szokásos tömörítéssel (Deflate) vagy tömörítés nélkül.",
  ro="%1 din zip este comprimat într-un fel pe care acest nucleu nu îl poate citi. Refaceți fișierul zip cu compresia obișnuită (Deflate) sau fără compresie.",
  el="Το %1 μέσα στο zip είναι συμπιεσμένο με τρόπο που αυτός ο πυρήνας δεν μπορεί να διαβάσει. Φτιάξτε ξανά το zip με τη συνηθισμένη συμπίεση (Deflate) ή χωρίς συμπίεση.",
  id="%1 di dalam zip dikompresi dengan cara yang tidak dapat dibaca core ini. Buat ulang zip dengan kompresi biasa (Deflate) atau tanpa kompresi.",
  vi="%1 trong tệp zip được nén theo cách mà core này không đọc được. Hãy tạo lại tệp zip với kiểu nén thông thường (Deflate) hoặc không nén.",
  ca="%1, dins del zip, està comprimit d'una manera que aquest nucli no pot llegir. Torneu a fer el zip amb la compressió habitual (Deflate) o sense compressió.")

t("slot.game",
  de="Spiel", es="Juego", fr="Jeu", it="Gioco", ja="ゲーム", pt="Jogo", zh_CN="游戏", ko="게임", zh_TW="遊戲",
  ru="Игра", uk="Гра", pl="Gra", cs="Hra", nl="Spel", sv="Spel", da="Spil", nb="Spill", fi="Peli", tr="Oyun",
  hu="Játék", ro="Joc", el="Παιχνίδι", id="Game", vi="Trò chơi", ca="Joc")
t("slot.game.help",
  de="Der Ordner des Spiels als Zip: alle Dateien des Spiels, so wie ScummVM sie aus einem Ordner verwenden würde. Ein Zip mit genau einem Ordner gilt als dieser Ordner. ScummVM erkennt selbst, welches Spiel es ist.",
  es="La carpeta del juego como un zip: todos los archivos del juego, tal como ScummVM los usaría desde una carpeta. Un zip que contiene una sola carpeta equivale a esa carpeta. ScummVM averigua por sí mismo qué juego es.",
  fr="Le dossier du jeu sous forme de zip : tous les fichiers du jeu, tels que ScummVM les utiliserait depuis un dossier. Un zip qui contient un seul dossier vaut ce dossier. ScummVM trouve lui-même de quel jeu il s'agit.",
  it="La cartella del gioco come zip: tutti i file del gioco, come ScummVM li userebbe da una cartella. Uno zip che contiene una sola cartella vale come quella cartella. ScummVM capisce da solo di quale gioco si tratta.",
  ja="ゲームのフォルダーの zip です。ScummVM がフォルダーから使うのと同じ、ゲームのすべてのファイルです。フォルダーを 1 つだけ含む zip は、そのフォルダーとして扱われます。どのゲームかは ScummVM 自身が判断します。",
  pt="A pasta do jogo como um zip: todos os arquivos do jogo, como o ScummVM os usaria a partir de uma pasta. Um zip com uma única pasta vale como essa pasta. O próprio ScummVM descobre qual jogo é.",
  zh_CN="打包成 zip 的游戏文件夹：游戏的全部文件，就像 ScummVM 从文件夹中使用它们那样。只含一个文件夹的 zip 就当作那个文件夹。由 ScummVM 自己识别是哪个游戏。",
  ko="게임 폴더의 zip입니다. ScummVM이 폴더에서 쓰는 것과 같은, 게임의 모든 파일입니다. 폴더 하나만 들어 있는 zip은 그 폴더로 취급됩니다. 어떤 게임인지는 ScummVM이 직접 알아냅니다.",
  zh_TW="打包成 zip 的遊戲資料夾：遊戲的全部檔案，就像 ScummVM 從資料夾中使用它們那樣。只含一個資料夾的 zip 就當作那個資料夾。由 ScummVM 自己辨識是哪個遊戲。",
  ru="Папка игры в виде zip-архива: все файлы игры, как ScummVM использовал бы их из папки. Архив с одной папкой считается этой папкой. Какая это игра, ScummVM определяет сам.",
  uk="Тека гри у вигляді zip-архіву: усі файли гри, як ScummVM використовував би їх із теки. Архів з однією текою вважається цією текою. Яка це гра, ScummVM визначає сам.",
  pl="Folder gry jako plik zip: wszystkie pliki gry, tak jak program ScummVM używałby ich z folderu. Plik zip z jednym folderem jest traktowany jak ten folder. Program ScummVM sam rozpoznaje, jaka to gra.",
  cs="Složka hry jako zip: všechny soubory hry, jak by je program ScummVM používal ze složky. Zip s jedinou složkou se bere jako tato složka. Program ScummVM sám pozná, o jakou hru jde.",
  nl="De map van het spel als zip: alle bestanden van het spel, zoals ScummVM ze uit een map zou gebruiken. Een zip met één map geldt als die map. ScummVM bepaalt zelf welk spel het is.",
  sv="Spelets mapp som en zip-fil: alla spelets filer, som ScummVM skulle använda dem från en mapp. En zip-fil med en enda mapp räknas som den mappen. ScummVM tar själv reda på vilket spel det är.",
  da="Spillets mappe som en zip-fil: alle spillets filer, som ScummVM ville bruge dem fra en mappe. En zip-fil med én mappe regnes som den mappe. ScummVM finder selv ud af, hvilket spil det er.",
  nb="Spillets mappe som en zip-fil: alle spillets filer, slik ScummVM ville brukt dem fra en mappe. En zip-fil med én mappe regnes som den mappen. ScummVM finner selv ut hvilket spill det er.",
  fi="Pelin kansio zip-tiedostona: kaikki pelin tiedostot, kuten ScummVM-ohjelma käyttäisi niitä kansiosta. Zip-tiedosto, jossa on yksi kansio, tulkitaan tuoksi kansioksi. ScummVM-ohjelma tunnistaa itse, mikä peli on kyseessä.",
  tr="Oyunun klasörü bir zip olarak: ScummVM programının bir klasörden kullanacağı gibi oyunun tüm dosyaları. Tek bir klasör içeren zip o klasör sayılır. Hangi oyun olduğunu ScummVM programı kendisi bulur.",
  hu="A játék mappája zip-fájlként: a játék összes fájlja, ahogy a ScummVM program egy mappából használná őket. Az egyetlen mappát tartalmazó zip ezt a mappát jelenti. Hogy melyik játékról van szó, azt a ScummVM program maga állapítja meg.",
  ro="Dosarul jocului ca zip: toate fișierele jocului, așa cum programul ScummVM le-ar folosi dintr-un dosar. Un zip care conține un singur dosar contează ca acel dosar. Programul ScummVM află singur ce joc este.",
  el="Ο φάκελος του παιχνιδιού ως zip: όλα τα αρχεία του παιχνιδιού, όπως θα τα χρησιμοποιούσε το ScummVM από έναν φάκελο. Ένα zip με έναν μόνο φάκελο λογίζεται ως αυτός ο φάκελος. Το ScummVM βρίσκει μόνο του ποιο παιχνίδι είναι.",
  id="Folder game sebagai zip: semua berkas game, seperti yang akan dipakai ScummVM dari sebuah folder. Zip yang berisi satu folder dianggap folder itu. ScummVM sendiri mengenali game apa itu.",
  vi="Thư mục của trò chơi dưới dạng zip: mọi tệp của trò chơi, như ScummVM sẽ dùng chúng từ một thư mục. Một tệp zip chỉ chứa một thư mục được coi là thư mục đó. ScummVM tự nhận ra đó là trò chơi nào.",
  ca="La carpeta del joc com un zip: tots els fitxers del joc, tal com ScummVM els faria servir des d'una carpeta. Un zip que conté una sola carpeta val com aquesta carpeta. ScummVM mateix esbrina quin joc és.")
t("slot.savedata",
  de="Speicherdaten", es="Datos guardados", fr="Données de sauvegarde", it="Dati di salvataggio", ja="セーブデータ",
  pt="Dados salvos", zh_CN="存档数据", ko="세이브 데이터", zh_TW="存檔資料", ru="Сохранения", uk="Збереження",
  pl="Zapisane dane", cs="Uložená data", nl="Opgeslagen gegevens", sv="Sparade data", da="Gemte data",
  nb="Lagrede data", fi="Tallennukset", tr="Kayıt verileri", hu="Mentett adatok", ro="Date salvate",
  el="Αποθηκευμένα δεδομένα", id="Data simpanan", vi="Dữ liệu lưu", ca="Dades desades")
t("slot.savedata.help",
  de="Gespeicherte Spielstände von ScummVM für den Anfang, als ein Zip der Speicherdateien (das, was der Export der Speicherdaten des Kerns schreibt). Sie sind von Anfang an im Speicher der Maschine.",
  es="Partidas guardadas de ScummVM con las que empezar, como un zip de los archivos de guardado (lo que escribe la exportación de datos guardados del núcleo). Están en la memoria de la máquina desde el principio.",
  fr="Les parties sauvegardées de ScummVM de départ, sous forme d'un zip des fichiers de sauvegarde (ce qu'écrit l'export des données de sauvegarde du cœur). Elles sont dans la mémoire de la machine dès le début.",
  it="I salvataggi di ScummVM da cui partire, come uno zip dei file di salvataggio (quello che scrive l'esportazione dei dati di salvataggio del core). Sono nella memoria della macchina fin dall'inizio.",
  ja="最初から使う ScummVM のセーブです。セーブファイルの zip (コアのセーブデータの書き出しが作るもの) で指定します。最初からマシンのメモリーに入っています。",
  pt="Jogos salvos do ScummVM para começar, como um zip dos arquivos de salvamento (o que a exportação de dados salvos do núcleo grava). Ficam na memória da máquina desde o início.",
  zh_CN="开始时就有的 ScummVM 存档，以存档文件的 zip 提供（即核心导出存档数据时写出的内容）。它们从一开始就在机器的内存中。",
  ko="처음부터 쓸 ScummVM 세이브로, 세이브 파일의 zip(코어의 세이브 데이터 내보내기가 만드는 것)입니다. 처음부터 기계의 메모리에 들어 있습니다.",
  zh_TW="開始時就有的 ScummVM 存檔，以存檔檔案的 zip 提供（即核心匯出存檔資料時寫出的內容）。它們從一開始就在機器的記憶體中。",
  ru="Сохранённые игры ScummVM для начала, одним zip-архивом файлов сохранений (тем, что пишет экспорт сохранений ядра). Они в памяти машины с самого начала.",
  uk="Збережені ігри ScummVM для початку, одним zip-архівом файлів збережень (тим, що пише експорт збережень ядра). Вони в пам'яті машини від самого початку.",
  pl="Zapisane stany gry programu ScummVM na początek, jako jeden plik zip z plikami zapisu (to, co zapisuje eksport zapisanych danych rdzenia). Są w pamięci maszyny od samego początku.",
  cs="Uložené hry programu ScummVM na začátek, jako jeden zip se soubory uložených her (to, co zapisuje export uložených dat jádra). Jsou v paměti stroje od samého začátku.",
  nl="Opgeslagen spellen van ScummVM om mee te beginnen, als één zip van de opslagbestanden (wat de export van opgeslagen gegevens van de core schrijft). Ze staan vanaf het begin in het geheugen van de machine.",
  sv="Sparade spel från ScummVM att börja med, som en zip-fil med sparfilerna (det som kärnans export av sparade data skriver). De finns i maskinens minne från början.",
  da="Gemte spil fra ScummVM at begynde med, som én zip-fil med gemmefilerne (det, kernens eksport af gemte data skriver). De er i maskinens hukommelse fra starten.",
  nb="Lagrede spill fra ScummVM å begynne med, som én zip-fil med lagringsfilene (det kjernens eksport av lagrede data skriver). De er i maskinens minne fra starten.",
  fi="ScummVM-ohjelman tallennetut pelit, joista aloitetaan, yhtenä zip-tiedostona tallennustiedostoja (sitä, minkä ytimen tallennusten vienti kirjoittaa). Ne ovat koneen muistissa alusta asti.",
  tr="Başlangıç için ScummVM programının kayıtlı oyunları, kayıt dosyalarından oluşan tek bir zip olarak (çekirdeğin kayıt verisi dışa aktarımının yazdığı). Baştan itibaren makinenin belleğindedirler.",
  hu="A ScummVM program kezdéshez használt mentett játékai, a mentési fájlok egyetlen zip-fájljaként (amit a mag mentett adatainak exportja ír). Kezdettől a gép memóriájában vannak.",
  ro="Jocuri salvate ale programului ScummVM de la care să înceapă, ca un singur zip cu fișierele de salvare (ce scrie exportul datelor salvate al nucleului). Sunt în memoria mașinii de la început.",
  el="Αποθηκευμένα παιχνίδια του ScummVM για την αρχή, ως ένα zip με τα αρχεία αποθήκευσης (ό,τι γράφει η εξαγωγή αποθηκευμένων δεδομένων του πυρήνα). Βρίσκονται στη μνήμη του μηχανήματος από την αρχή.",
  id="Game tersimpan ScummVM untuk memulai, sebagai satu zip berisi berkas simpanan (yang ditulis oleh ekspor data simpanan core). Semuanya ada di memori mesin sejak awal.",
  vi="Các bản lưu của ScummVM để bắt đầu, dưới dạng một tệp zip chứa các tệp lưu (thứ mà chức năng xuất dữ liệu lưu của core ghi ra). Chúng có trong bộ nhớ của máy ngay từ đầu.",
  ca="Partides desades de ScummVM per començar, com un zip dels fitxers de desament (el que escriu l'exportació de dades desades del nucli). Són a la memòria de la màquina des del principi.")


def main():
    en = json.load(open(os.path.join(LANG, "en.json"), encoding="utf-8"))["texts"]
    missing = [k for k in en if k not in T]
    extra = [k for k in T if k not in en]
    if missing or extra:
        sys.exit("write-languages: no translations for %s; translations of no English key: %s" % (missing, extra))
    for code in MACHINE:
        texts = {}
        for key in sorted(en):
            text = T[key].get(code)
            if text is None:
                sys.exit("write-languages: %s has no %s text" % (key, code))
            texts[key] = text.replace("{M}", MACHINE[code])
        with open(os.path.join(LANG, code + ".json"), "w", encoding="utf-8") as f:
            json.dump({"texts": texts}, f, indent="\t", ensure_ascii=False)
            f.write("\n")
    print("write-languages: %d keys in %d languages" % (len(en), len(MACHINE) + 1))


if __name__ == "__main__":
    main()
