# Effect-proposal fixture: open/read → propose !fs (and often !io).
def read_greeting(path):
    with open(path) as f:
        return f.read()
