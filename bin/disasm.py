import capstone

with open("ref/files/Mephist", "rb") as f:
    code = f.read()

md = capstone.Cs(capstone.CS_ARCH_MOS65XX, capstone.CS_MODE_LITTLE_ENDIAN)
md.detail = True
for i in md.disasm(code, 0x1900, 0x800):
    print(i)
