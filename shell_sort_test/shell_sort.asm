
# -----------------------------------------
# Programa MIPS reconstruido
# 32 instrucciones
# -----------------------------------------

    lw    $s0, 0($zero)

    add   $s0, $s0, $s0
    add   $s0, $s0, $s0

    addiu $t5, $zero, 7
    addiu $t6, $zero, -1

    add   $s1, $s0, $zero
    add   $t0, $s1, $zero

    add   $s1, $zero, $zero

# -----------------------------------------
# Bucle de ajuste
# -----------------------------------------

ajustar:
    slt   $t1, $t5, $t0
    beq   $t1, $zero, inicio

    addiu $t0, $t0, -8
    addiu $s1, $s1, 4

    beq   $zero, $zero, ajustar

# -----------------------------------------
# Bucle principal
# -----------------------------------------

inicio:
    beq   $s1, $zero, fin

bucle_externo:
    add   $s2, $s1, $zero

comparar_limite:
    slt   $t1, $s2, $s0
    beq   $t1, $zero, ajustar

    lw    $t0, 4($s2)
    add   $s3, $s2, $zero

bucle_interno:
    sub   $t1, $s3, $s1
    slt   $t3, $t6, $t1
    beq   $t3, $zero, siguiente

    lw    $t2, 4($t1)
    slt   $t3, $t0, $t2
    beq   $t3, $zero, siguiente

    sw    $t2, 4($s3)
    add   $s3, $t1, $zero

    beq   $zero, $zero, bucle_interno

siguiente:
    sw    $t0, 4($s3)
    addiu $s2, $s2, 4

    beq   $zero, $zero, comparar_limite

# -----------------------------------------
# Fin: bucle infinito
# -----------------------------------------

fin:
    beq   $zero, $zero, fin
