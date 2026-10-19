import glob
import os

def list_dates_or_names_or_dirs(mode=1):
    if mode == 1:
        listing = glob.glob("*.jpg")
    elif mode == 2:
        listing = glob.glob("*_*")
    else:
        listing = []

    LF = len(listing)

    # clear screen (optional, like clc)
    os.system('cls' if os.name == 'nt' else 'clear')

    for option in range(1, 5):
        for ii in range(LF):
            fname = listing[ii]

            if option == 1:
                to_list = fname[:-4]          # remove last 4 chars
            elif option == 2:
                to_list = fname               # full name
            elif option == 3:
                to_list = fname[:10]          # first 10 chars
            elif option == 4:
                to_list = fname[:4]           # first 4 chars

            print(to_list)

            dum = 1  # unused, kept for fidelity

        print()  # blank line like disp(' ')

list_dates_or_names_or_dirs(mode=1)