; ==========================================================================
; Stepper - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" e INIT en 8012h
;   0x8000..0x8012  (18 bytes)
DATA_cabecera:
	defb 041h,042h,012h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB..............
	defb 000h,000h	; 8010

; ======================================================================
; CODIGO 0x8012..0x970e  (5884 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ARRANQUE Y LA PORTADA =====
; ----------------------------------------------------------------------
inicio:
	call despliega_los_pisos		;8012   ; los 32 pisos, desplegados en la RAM
	ld hl,097aah		;8015   ; y una rutina corta, para escribir en el video
	ld de,0eb00h		;8018   ; la rutina que escribe en el video, copiada en la RAM
	ld bc,0000ah		;801b
	ldir		;801e   ; 10 bytes
	ld a,(00007h)		;8020   ; con el puerto de este MSX
	ld (0eb07h),a		;8023   ; el puerto del video
	ld hl,0f3e0h		;8026
	set 1,(hl)		;8029   ; sprites de 16 por 16
	call 00072h		;802b   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels) | SCREEN 2
	ld bc,00007h		;802e   ; borde negro
	call 00047h		;8031   ; BIOS WRTVDP - Writes data in the VDP-register
	xor a			;8034
	ld (0e903h),a		;8035   ; si se viene del editor
	ld (0f3dbh),a		;8038   ; sin ruido al pulsar
	ld hl,00000h		;803b   ; sin record
	ld (0e907h),hl		;803e   ; el record
portada:
	call borra_la_pantalla		;8041   ; la pantalla, en blanco
	call 00069h		;8044   ; BIOS CLRSPR - Initialises all sprites | sin sprites
	call calla		;8047   ; sin sonido
	call dibujos		;804a   ; los dibujos
	ld hl,01a8ah		;804d   ; PUSH ANY KEY
	ld de,0992bh		;8050   ; texto PUSH ANY KEY
	ld b,040h		;8053
	call escribe		;8055   ; b, el color; de, el texto
	ld hl,01ac4h		;8058   ; quien lo ha hecho
	ld de,09938h		;805b   ; textos de la portada
	ld b,000h		;805e
	call escribe		;8060   ; b, el color; de, el texto
	ld hl,019eah		;8063   ; y PUSH ANY KEY
	ld de,09951h		;8066   ; texto PUSH ANY KEY 2
	ld b,080h		;8069
	call escribe		;806b   ; b, el color; de, el texto
	ld a,01fh		;806e   ; el titulo son las ocho primeras filas del piso 32
	ld (0e900h),a		;8070   ; el piso, de 0 a 31
	call despliega_el_piso		;8073
	xor a			;8076
	ld (0e900h),a		;8077   ; el piso, de 0 a 31
	ld a,0ffh		;807a   ; nadie lo lee
	ld (0e910h),a		;807c   ; un hueco que no se usa
	call 00156h		;807f   ; BIOS KILBUF - Clears keyboard buffer
espera_en_la_portada:
	ld a,(0fc9eh)		;8082
	rlca			;8085   ; cada cierto tiempo
	rlca			;8086
	and 003h		;8087
	add a,030h		;8089   ; otro de los cuatro ladrillos
	ld c,a			;808b
	ld hl,01860h		;808c
	call 00053h		;808f   ; BIOS SETWRT - Enables VDP to write
	ld de,0ed20h		;8092   ; las letras
	ld b,000h		;8095   ; 256 casillas
una_casilla_del_titulo:
	ld a,(de)			;8097
	dec a			;8098   ; si es pared
	ld a,02fh		;8099   ; si no, hueco
	jr nz,pinta_la_casilla		;809b
	ld a,c			;809d
pinta_la_casilla:
	call 0eb05h		;809e   ; la rutina que escribe en el video, copiada en la RAM
	inc de			;80a1
	djnz una_casilla_del_titulo		;80a2
	ld a,(0fc9eh)		;80a4   ; los dos monigotes, a un lado y a otro
	rrca			;80a7
	rrca			;80a8
	rrca			;80a9
	ld b,a			;80aa
	and 003h		;80ab
	ld h,a			;80ad
	ld l,00bh		;80ae
	ld de,070c0h		;80b0
	xor a			;80b3
	call sprite_entero		;80b4   ; el enemigo
	bit 1,b		;80b7   ; otro dibujo
	ld hl,01607h		;80b9
	jr z,el_de_la_derecha		;80bc
	inc h			;80be
el_de_la_derecha:
	ld de,07034h		;80bf
	ld a,001h		;80c2
	call sprite_entero		;80c4   ; y el jugador
	ld a,007h		;80c7   ; la fila de STOP
	call 00141h		;80c9   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 4,a		;80cc
	jp z,mandos		;80ce   ; al editor
	call 0009ch		;80d1   ; BIOS CHSNS - Tests the status of the keyboard buffer
	jr z,espera_en_la_portada		;80d4   ; ninguna tecla
	ld hl,01860h		;80d6
	ld bc,00020h		;80d9   ; 32 bytes
	ld a,02fh		;80dc
	call 00056h		;80de   ; BIOS FILVRM - Fills VRAM with value | borra
	call esconde_los_sprites		;80e1
partida_nueva:
	ld hl,00000h		;80e4   ; cero puntos
	ld (0e909h),hl		;80e7   ; los puntos, de diez en diez
	xor a			;80ea
	ld (0e904h),a		;80eb   ; si lleva una manzana
	ld a,0ffh		;80ee   ; FFh: si
	ld (0e910h),a		;80f0   ; un hueco que no se usa
	ld a,064h		;80f3   ; la barra, de 100
	ld (0e902h),a		;80f5   ; hasta donde llega la barra
	ld a,005h		;80f8   ; cinco, contando el primero
	ld (0e901h),a		;80fa   ; los monigotes que quedan, contando este
empieza_el_piso:
	call esconde_los_sprites		;80fd
	call colorea_las_estrellas		;8100   ; los colores de las estrellas
	ld hl,0ec80h		;8103   ; una fila de pared por encima
	ld de,0ec81h		;8106   ; una fila de pared por encima
	ld bc,00020h		;8109   ; 32 bytes
	ld (hl),001h		;810c   ; una fila de pared por encima
	ldir		;810e   ; 32 bytes
	ld bc,0035fh		;8110   ; y el piso, vacio
	ld (hl),000h		;8113
	ldir		;8115   ; 863 bytes
	ld hl,0e915h		;8117   ; la cuenta de las vueltas
	ld de,0e916h		;811a   ; el ultimo numero al azar
	ld bc,000c0h		;811d   ; las variables tambien
	ld (hl),000h		;8120   ; la cuenta de las vueltas
	ldir		;8122   ; 192 bytes
	call despliega_el_piso		;8124   ; despliega el piso
	call monta_el_piso		;8127   ; y lo monta
	jp nz,mandos		;812a   ; no tiene jugador: al editor
	ld hl,01803h		;812d   ; el marcador
	ld a,011h		;8130
	call 0eb00h		;8132   ; la rutina que escribe en el video, copiada en la RAM
	ld l,005h		;8135
	inc a			;8137
	call 0eb00h		;8138   ; la rutina que escribe en el video, copiada en la RAM
	ld l,00fh		;813b
	ld de,0995eh		;813d   ; texto STEPPER
	ld a,(0e903h)		;8140   ; si se viene del editor
	or a			;8143   ; no viene del editor
	ld b,080h		;8144   ; en amarillo si se viene del editor
	jr nz,pinta_el_marcador		;8146
	ld b,0c0h		;8148   ; en rojo si no
pinta_el_marcador:
	call escribe		;814a   ; b, el color; de, el texto
	ld hl,09966h		;814d   ; texto FLOOR
	ld de,01818h		;8150
	ld bc,0000fh		;8153
	call 0005ch		;8156   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0181dh		;8159   ; el numero del piso
	ld a,(0e900h)		;815c   ; el piso, de 0 a 31
	call escribe_el_piso		;815f   ; a, el numero
	ld bc,00000h		;8162   ; cero puntos mas, para pintarlos
	call suma_puntos		;8165   ; bc, de diez en diez
	ld hl,(0e907h)		;8168   ; el record
	ld de,0e90bh		;816b   ; un hueco para escribir numeros
	call numero_a_cifras		;816e
	ld hl,01807h		;8171
	ld de,0e90bh		;8174   ; un hueco para escribir numeros
	ld b,000h		;8177
	call escribe_con_un_cero		;8179
	ld a,(0e901h)		;817c   ; los monigotes que quedan, contando este
	dec a			;817f   ; los de repuesto
	jr z,llena_la_barra		;8180
	cp 010h		;8182   ; caben dieciseis
	jr c,pinta_los_que_quedan		;8184
	ld a,010h		;8186
pinta_los_que_quedan:
	ld c,a			;8188
	ld b,000h		;8189
	ld hl,0182fh		;818b
	ld a,03ch		;818e   ; un monigote por cada uno
	call 00056h		;8190   ; BIOS FILVRM - Fills VRAM with value
llena_la_barra:
	ld a,(0e902h)		;8193   ; hasta donde llega la barra
	ld (0e91ch),a		;8196   ; la barra
	call gasta_la_barra		;8199   ; la pinta
	ld hl,098dah		;819c   ; los cuatro colores
	ld de,0e932h		;819f   ; las cuatro ranuras: arriba, el color pedido; abajo, el cogido
	ld bc,00004h		;81a2
	ldir		;81a5   ; 4 bytes
	ld hl,098e3h		;81a7   ; y sus caracteres
	ld bc,00004h		;81aa
	ldir		;81ad   ; 4 bytes
	ld hl,098e2h		;81af   ; en el marcador
	ld de,0186eh		;81b2
	ld bc,00006h		;81b5
	call 0005ch		;81b8   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call saca_las_ranuras		;81bb   ; los baraja, con musica, y espera una flecha
	call empieza_a_caer		;81be   ; empieza cayendo
	ld a,007h		;81c1   ; la musica, cada siete
	ld (0e922h),a		;81c3   ; lo que falta para la nota siguiente
	ld hl,00000h		;81c6
	ld (0e915h),hl		;81c9   ; la cuenta de las vueltas
	ld (0fc9eh),hl		;81cc
vuelta_del_juego:		; una por cuadro
	ld hl,(0fc9eh)		;81cf
	ld (0e915h),hl		;81d2   ; la cuenta de las vueltas
	ld a,(0e91dh)		;81d5   ; si ha perdido
	or a			;81d8   ; sigue en pie
	jp nz,pierde		;81d9   ; ha perdido
	call mueve_a_los_enemigos		;81dc   ; los enemigos, en todas
	ld a,(0e915h)		;81df   ; la cuenta de las vueltas
	bit 0,a		;81e2   ; lo demas, una vuelta si y otra no
	jr nz,mira_la_salida		;81e4
	bit 1,a		;81e6
	call z,sigue_el_efecto		;81e8   ; los efectos, de cuatro en cuatro
	call mueve_al_jugador		;81eb   ; el jugador
	call quinto_sprite		;81ee   ; que no se vean cinco sprites en linea
	call colorea_los_puntitos		;81f1   ; los puntitos
	call mueve_la_manzana		;81f4   ; la manzana lanzada
	call los_puntitos_se_cierran		;81f7   ; los puntitos que ya ha dejado
mira_la_salida:
	call musica		;81fa   ; la musica
	ld a,(0e91bh)		;81fd   ; la linea del jugador
	sub 0c4h		;8200   ; por debajo del suelo
	cp 010h		;8202
	jp c,piso_hecho		;8204   ; ha salido
	ld a,007h		;8207   ; la fila 7 del teclado
	call 00141h		;8209   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;820c   ; ESC
	jp z,pausa		;820e   ; la pausa
espera_el_cuadro:
	call parpadea_la_ranura		;8211   ; la ranura que toca, a parpadeos
	ld hl,0e929h		;8214   ; si sigue apretado el boton
	ld a,(hl)			;8217   ; si sigue apretado el boton
	or a			;8218
	call nz,mira_si_suelta		;8219   ; si el boton sigue apretado
	ld hl,0fc9eh		;821c   ; el reloj de la BIOS
	ld a,(0e915h)		;821f   ; la cuenta de las vueltas
espera_al_reloj:
	cp (hl)			;8222
	jr z,espera_al_reloj		;8223   ; aun no
	jr vuelta_del_juego		;8225   ; una por cuadro
parpadea_la_ranura:
	ld a,(0e930h)		;8227   ; cuantas estrellas lleva
	cp 004h		;822a   ; ya estan las cuatro
	jr z,parpadea_la_salida		;822c
	ret nc			;822e   ; y ha salido
	push af			;822f
	ld hl,0e936h		;8230   ; su caracter
	call suma_a_hl		;8233
	ld b,(hl)			;8236
	pop af			;8237
	ld hl,0186fh		;8238   ; su sitio
	call suma_a_hl		;823b
enciende_y_apaga:
	ld a,(0e915h)		;823e   ; la cuenta de las vueltas
	bit 5,a		;8241   ; cada medio segundo
	ld a,02fh		;8243
	jr nz,pinta_la_ranura		;8245
	ld a,b			;8247
pinta_la_ranura:
	jp 0eb00h		;8248   ; la rutina que escribe en el video, copiada en la RAM
parpadea_la_salida:
	ld hl,(0e918h)		;824b   ; donde esta la salida
	ld a,l			;824e
	or h			;824f
	ret z			;8250   ; este piso no tiene
	ld b,0edh		;8251   ; una flecha
	jr enciende_y_apaga		;8253
mira_si_suelta:
	ld a,(0e925h)		;8255   ; con que se juega: 0, flechas; 1, palanca
	call 000d8h		;8258   ; BIOS GTTRIG - Returns current trigger status
	or a			;825b
	ret nz			;825c   ; sigue apretado
	ld (hl),a			;825d
	ret			;825e
quinto_sprite:
	ld a,(0f3e7h)		;825f
	bit 6,a		;8262   ; lo dice el video
	ret z			;8264
	ld hl,01b08h		;8265
	ld a,0c8h		;8268   ; fuera
	call 0eb00h		;826a   ; la rutina que escribe en el video, copiada en la RAM
	ld hl,01b0ch		;826d
	jp 0eb00h		;8270   ; la rutina que escribe en el video, copiada en la RAM
colorea_los_puntitos:
	ld a,(0e915h)		;8273   ; la cuenta de las vueltas
	rrca			;8276
	rrca			;8277
	rrca			;8278
	ld b,a			;8279
	and 007h		;827a   ; ocho colores
	ld hl,09b0eh		;827c   ; colores que cambian
	call suma_a_hl		;827f
	ex de,hl			;8282
	bit 3,b		;8283   ; una mitad cada vez
	ld hl,021a8h		;8285
	jr z,media_docena_de_lineas		;8288
	ld hl,021ach		;828a
media_docena_de_lineas:
	call en_los_tres_tercios		;828d
	ld hl,02173h		;8290
	call en_los_tres_tercios		;8293
	ld hl,021bah		;8296
en_los_tres_tercios:
	ld b,003h		;8299   ; 3 veces
tres_lineas:
	ld a,(de)			;829b
	call 0eb00h		;829c   ; la rutina que escribe en el video, copiada en la RAM
	call 0eb05h		;829f   ; la rutina que escribe en el video, copiada en la RAM
	ld a,h			;82a2
	add a,008h		;82a3
	ld h,a			;82a5
	djnz tres_lineas		;82a6
	ex de,hl			;82a8
	ld bc,00008h		;82a9
	add hl,bc			;82ac
	ex de,hl			;82ad
	ret			;82ae
colorea_las_estrellas:
	call dibujos_del_piso		;82af
	ld hl,02160h		;82b2   ; los de los cuatro caracteres
	ld de,098dah		;82b5   ; colores pedidos
	ld b,004h		;82b8   ; 4 veces
un_color:
	push bc			;82ba
	ld bc,00008h		;82bb
	ld a,(de)			;82be
	call 00056h		;82bf   ; BIOS FILVRM - Fills VRAM with value
	inc de			;82c2
	inc h			;82c3
	inc h			;82c4
	pop bc			;82c5
	djnz un_color		;82c6
	ret			;82c8

; ----------------------------------------------------------------------
; ===== LOS PISOS =====
; ----------------------------------------------------------------------
despliega_los_pisos:
	ld ix,0a000h		;82c9   ; 256 bytes cada uno
	xor a			;82cd
	ld (0e900h),a		;82ce   ; el piso, de 0 a 31
despliega_un_piso:
	push ix		;82d1
	ld hl,0ed00h		;82d3   ; el piso, una casilla por byte
	ld c,0a0h		;82d6   ; 160 bytes: 640 casillas
cuatro_casillas:
	ld a,(ix+000h)		;82d8   ; cuatro casillas
	ld b,004h		;82db   ; dos bits cada una
una_casilla:
	ld d,000h		;82dd
	sla a		;82df
	rl d		;82e1
	sla a		;82e3
	rl d		;82e5
	ld (hl),d			;82e7
	inc hl			;82e8
	djnz una_casilla		;82e9
	inc ix		;82eb
	dec c			;82ed
	jr nz,cuatro_casillas		;82ee
	call pon_las_cosas_sueltas		;82f0   ; y las cosas sueltas
	exx			;82f3
	call guarda_el_piso		;82f4   ; lo guarda a cuatro bits por casilla
	exx			;82f7
	pop ix		;82f8
	ld bc,00100h		;82fa
	add ix,bc		;82fd
	ld a,(0e900h)		;82ff   ; el piso, de 0 a 31
	inc a			;8302
	and 01fh		;8303   ; treinta y dos
	ld (0e900h),a		;8305   ; el piso, de 0 a 31
	jr nz,despliega_un_piso		;8308
	ret			;830a
pon_las_cosas_sueltas:		; que es, y donde
	ld a,(ix+000h)		;830b   ; que es, o el sitio
	or a			;830e
	ret z			;830f   ; no hay mas
	inc ix		;8310
	ld b,(ix+000h)		;8312   ; que es, o el sitio
	inc ix		;8315
	ld c,(ix+000h)		;8317   ; que es, o el sitio
	inc ix		;831a
	ld hl,0ed00h		;831c   ; el piso, una casilla por byte
	add hl,bc			;831f   ; el de ese
	ld (hl),a			;8320   ; el piso, una casilla por byte
	jr pon_las_cosas_sueltas		;8321   ; que es, y donde
saca_las_ranuras:
	ld h,010h		;8323
	ld l,00bh		;8325
	ld a,(0e904h)		;8327   ; si lleva una manzana
	or a			;832a   ; no lleva manzana
	jr z,pon_al_jugador		;832b
	ld l,009h		;832d   ; rojo, si lleva una manzana
pon_al_jugador:
	ld de,(0e91ah)		;832f   ; la columna del jugador
	call sube_ocho_lineas		;8333
	xor a			;8336
	call sprite_entero		;8337   ; a, cual; d y e, linea y columna; h, dibujo; l, color
	ld hl,097cch		;833a   ; el tono
	call toca_hasta_una_espera		;833d
	ld hl,01b00h		;8340
	ld b,0f0h		;8343   ; dieciseis vueltas
una_vuelta_de_la_tombola:
	inc b			;8345
	ld a,b			;8346
	call 0eb00h		;8347   ; la rutina que escribe en el video, copiada en la RAM
	and 003h		;834a
	exx			;834c
	call z,cambia_dos		;834d   ; cambia dos
	ld a,001h		;8350   ; una vuelta
	call espera_cuadros		;8352   ; a, cuantos
	xor a			;8355
	call 00096h		;8356   ; BIOS RDPSG - Reads value from PSG-register | el tono sube
	inc a			;8359
	ld e,a			;835a
	xor a			;835b   ; tono de la voz A, parte fina
	call 00093h		;835c   ; BIOS WRTPSG - Writes data to PSG-register
	exx			;835f
	ld a,b			;8360
	cp d			;8361
	jr nz,una_vuelta_de_la_tombola		;8362   ; hasta donde este el jugador
	call calla		;8364
	call 00156h		;8367   ; BIOS KILBUF - Clears keyboard buffer
	ld hl,01b00h		;836a
espera_una_flecha:
	ld a,e			;836d
	and 001h		;836e
	exx			;8370
	call 000d5h		;8371   ; BIOS GTSTCK - Returns the joystick status | el teclado o la palanca, por turnos
	exx			;8374
	or a			;8375
	jr nz,ya_ha_elegido		;8376   ; con la que se empiece, se sigue
	inc e			;8378
	ld a,(0fc9eh)		;8379
	and 03fh		;837c
	cp 028h		;837e   ; parpadea
	ld a,d			;8380
	jr c,parpadea_el_jugador		;8381
	ld a,0d0h		;8383
parpadea_el_jugador:
	call 0eb00h		;8385   ; la rutina que escribe en el video, copiada en la RAM
	jr espera_una_flecha		;8388
ya_ha_elegido:
	ld a,e			;838a
	and 001h		;838b
	ld (0e925h),a		;838d   ; con que se juega: 0, flechas; 1, palanca
	ld a,d			;8390
	jp 0eb00h		;8391   ; la rutina que escribe en el video, copiada en la RAM
ranura_al_azar:
	ld hl,0e932h		;8394   ; las cuatro ranuras: arriba, el color pedido; abajo, el cogido
	call al_azar		;8397   ; un numero
	and 003h		;839a
la_de_mas_alla:
	call suma_a_hl		;839c
	ld a,(hl)			;839f
	ret			;83a0
cambia_dos:
	call ranura_al_azar		;83a1
	ld b,a			;83a4
	ex de,hl			;83a5
	call ranura_al_azar		;83a6
	ld (de),a			;83a9
	ld (hl),b			;83aa   ; los colores
	ld a,004h		;83ab
	call la_de_mas_alla		;83ad
	ld b,a			;83b0
	ex de,hl			;83b1
	ld a,004h		;83b2
	call la_de_mas_alla		;83b4
	ld (de),a			;83b7
	ld (hl),b			;83b8
	ld hl,0e936h		;83b9   ; y los caracteres
	ld de,0186fh		;83bc
	ld bc,00004h		;83bf
	jp 0005ch		;83c2   ; BIOS LDIRVM - Block transfers to VRAM from memory

; ----------------------------------------------------------------------
; ===== PERDER Y ACABAR UN PISO =====
; ----------------------------------------------------------------------
pierde:
	call calla		;83c5
	ld hl,01b02h		;83c8
	ld a,014h		;83cb   ; panza arriba
	call 0eb00h		;83cd   ; la rutina que escribe en el video, copiada en la RAM
	ld a,00fh		;83d0   ; blanco
	call 0eb05h		;83d2   ; la rutina que escribe en el video, copiada en la RAM
	call pon_el_volumen		;83d5   ; los volumenes
	ld ix,0985ah		;83d8   ; la musica
	ld hl,038a0h		;83dc   ; su dibujo
	ld b,010h		;83df   ; 16 veces
borra_una_linea:		; de arriba abajo
	xor a			;83e1
	call 0eb00h		;83e2   ; la rutina que escribe en el video, copiada en la RAM
	push hl			;83e5
	ld a,010h		;83e6
	call suma_a_hl		;83e8
	xor a			;83eb
	call 0eb00h		;83ec   ; la rutina que escribe en el video, copiada en la RAM
	call tres_voces_a_la_vez		;83ef   ; y suena una nota
	pop hl			;83f2
	inc hl			;83f3
	djnz borra_una_linea		;83f4   ; las dieciseis
	call calla		;83f6
	ld a,030h		;83f9   ; casi un segundo
	call espera_cuadros		;83fb   ; a, cuantos
	ld a,(0e901h)		;83fe   ; los monigotes que quedan, contando este
	dec a			;8401   ; uno menos
	ld (0e901h),a		;8402   ; los monigotes que quedan, contando este
	jr z,fin_de_la_partida		;8405   ; era el ultimo
	call borra_la_pantalla		;8407
	jp empieza_el_piso		;840a
fin_de_la_partida:
	ld hl,0196ah		;840d
	ld bc,0000eh		;8410
	ld a,02fh		;8413
	call 00056h		;8415   ; BIOS FILVRM - Fills VRAM with value
	ld l,0aah		;8418
	ld bc,0000eh		;841a
	ld a,02fh		;841d
	call 00056h		;841f   ; BIOS FILVRM - Fills VRAM with value
	ld l,08ah		;8422   ; GAME OVER
	ld de,098e8h		;8424   ; texto GAME OVER
	ld b,0c0h		;8427
	call escribe		;8429   ; b, el color; de, el texto
	call espera_mas_de_un_segundo		;842c   ; segundo y medio
	jp portada		;842f
tres_voces_a_la_vez:
	xor a			;8432
	ld c,003h		;8433   ; tres
una_voz:
	ld e,(ix+000h)		;8435   ; el tono; FFh, silencio
	inc e			;8438   ; FFh, callada
	jr z,voz_callada		;8439
	dec e			;843b
	call 00093h		;843c   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,000h		;843f
la_voz_siguiente:
	inc a			;8441
	call 00093h		;8442   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;8445
	inc ix		;8446
	dec c			;8448
	jr nz,una_voz		;8449
	ld a,008h		;844b
	jp espera_cuadros		;844d   ; a, cuantos
voz_callada:
	ld e,040h		;8450
	call 00093h		;8452   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,001h		;8455
	jr la_voz_siguiente		;8457
pon_el_volumen:
	ld b,003h		;8459   ; 3 veces
	ld a,008h		;845b   ; volumen de la voz A
	ld e,00dh		;845d   ; a los tres
un_volumen:
	call 00093h		;845f   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;8462
	djnz un_volumen		;8463
	ret			;8465
piso_hecho:
	call calla		;8466
	ld a,020h		;8469
	call espera_cuadros		;846b   ; a, cuantos
	call pon_el_volumen		;846e
	ld ix,0988ah		;8471   ; la musica
	ld b,010h		;8475   ; 16 veces
una_nota:
	call tres_voces_a_la_vez		;8477
	djnz una_nota		;847a   ; dieciseis
	call calla		;847c
	ld a,020h		;847f
	call espera_cuadros		;8481   ; a, cuantos
cambia_la_barra_por_puntos:
	ld hl,097bfh		;8484   ; sonido del recuento
	call toca_hasta_una_espera		;8487
	ld bc,00003h		;848a   ; treinta puntos por cada dos de barra
	call suma_puntos		;848d   ; bc, de diez en diez
	ld a,003h		;8490
	call espera_cuadros		;8492   ; a, cuantos
	call gasta_la_barra		;8495   ; y la barra baja
	jr nc,cambia_la_barra_por_puntos		;8498   ; aun queda
	ld hl,0e932h		;849a   ; las cuatro ranuras: arriba, el color pedido; abajo, el cogido
	ld b,004h		;849d   ; las cuatro ranuras
mira_una_ranura:
	xor a			;849f
	rrd		;84a0   ; lo pedido
	cp (hl)			;84a2   ; contra lo cogido
	jp nz,sin_bonus		;84a3   ; una mal, y nada
	inc hl			;84a6
	djnz mira_una_ranura		;84a7
	ld hl,097d3h		;84a9   ; sonido del bonus
	call toca_hasta_una_espera		;84ac
	ld b,004h		;84af   ; cuatro destellos
un_destello:
	ld c,004h		;84b1
	ld hl,0186fh		;84b3
	ld de,0e936h		;84b6   ; los caracteres de las ranuras
una_ranura:
	push bc			;84b9
	bit 0,b		;84ba
	ld b,000h		;84bc
	jr nz,pinta_y_toca		;84be
	ld b,008h		;84c0
pinta_y_toca:
	ld a,(de)			;84c2
	add a,b			;84c3
	call 0eb00h		;84c4   ; la rutina que escribe en el video, copiada en la RAM
	ld a,c			;84c7
	exx			;84c8
	ld hl,097d9h		;84c9   ; un tono por ranura
	call suma_a_hl		;84cc
	ld e,(hl)			;84cf
	xor a			;84d0   ; tono de la voz A, parte fina
	call 00093h		;84d1   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,008h		;84d4
	call espera_cuadros		;84d6   ; a, cuantos
	exx			;84d9
	inc de			;84da
	inc hl			;84db
	pop bc			;84dc
	dec c			;84dd
	jr nz,una_ranura		;84de
	djnz un_destello		;84e0
	call calla		;84e2
	ld hl,01876h		;84e5   ; 5000 PTS
	ld de,098c3h		;84e8   ; texto 5000 PTS
	ld b,0c0h		;84eb
	call escribe		;84ed   ; b, el color; de, el texto
	ld hl,01864h		;84f0   ; BONUS
	ld de,098bdh		;84f3
	call escribe		;84f6   ; b, el color; de, el texto
	call espera_mas_de_un_segundo		;84f9
	ld hl,097bfh		;84fc   ; sonido del recuento
	call toca_hasta_una_espera		;84ff
	ld bc,001f4h		;8502   ; los cinco mil
	call suma_puntos		;8505   ; bc, de diez en diez
al_piso_siguiente:
	call espera_mas_de_un_segundo		;8508
	ld hl,0e901h		;850b   ; los monigotes que quedan, contando este
	inc (hl)			;850e   ; y uno mas de repuesto
	ld a,(0e900h)		;850f   ; el piso, de 0 a 31
	inc a			;8512
	and 01fh		;8513   ; del 32 se vuelve al primero
	ld (0e900h),a		;8515   ; el piso, de 0 a 31
	ld hl,0e903h		;8518   ; si se viene del editor
	or (hl)			;851b   ; si no se viene del editor
	call z,final		;851c   ; el final
	jp empieza_el_piso		;851f
sin_bonus:
	ld hl,01864h		;8522
	ld de,098bah		;8525   ; texto NO BONUS
	ld b,000h		;8528
	call escribe		;852a   ; b, el color; de, el texto
	jr al_piso_siguiente		;852d
final:
	call borra_la_pantalla		;852f
	call esconde_los_sprites		;8532
	ld hl,018a9h		;8535   ; CONGRATULATION
	ld de,09975h		;8538   ; texto CONGRATULATION
	ld b,0c0h		;853b
	call escribe		;853d   ; b, el color; de, el texto
	ld hl,01968h		;8540   ; los puntos
	ld de,09984h		;8543   ; texto SCORE PTS
	ld b,040h		;8546
	call escribe		;8548   ; b, el color; de, el texto
	ld hl,01972h		;854b
	ld de,0e90bh		;854e   ; un hueco para escribir numeros
	ld b,080h		;8551
	call escribe_con_un_cero		;8553
	ld hl,019c8h		;8556   ; y cuantos quedan
	ld de,0999ah		;8559   ; texto STEPPER 2
	ld b,040h		;855c
	call escribe		;855e   ; b, el color; de, el texto
	ld hl,019d6h		;8561
	ld a,(0e901h)		;8564   ; los monigotes que quedan, contando este
	dec a			;8567
	call escribe_el_piso		;8568   ; a, el numero
	call pide_una_tecla		;856b
	call espera_mas_de_un_segundo		;856e
	ld hl,01866h		;8571   ; el mensaje
	ld de,099a4h		;8574   ; En japones, con letras latinas
una_linea_del_mensaje:
	call 00053h		;8577   ; BIOS SETWRT - Enables VDP to write
	push hl			;857a
	call una_letra		;857b
	pop hl			;857e
	ld bc,00020h		;857f   ; la de abajo
	add hl,bc			;8582
	inc a			;8583
	jr nz,una_linea_del_mensaje		;8584
	call calla		;8586
pide_una_tecla:
	ld hl,01acah		;8589
	ld de,09951h		;858c   ; texto PUSH ANY KEY 2
	ld b,080h		;858f
	call escribe		;8591   ; b, el color; de, el texto
	call 00156h		;8594   ; BIOS KILBUF - Clears keyboard buffer
espera_una_tecla:
	call 0009ch		;8597   ; BIOS CHSNS - Tests the status of the keyboard buffer
	jr z,espera_una_tecla		;859a
	call borra_la_pantalla		;859c
	ret			;859f
una_letra:
	ld a,00ah		;85a0   ; seis por segundo
	call espera_cuadros		;85a2   ; a, cuantos
	ld a,(de)			;85a5
	inc de			;85a6
	or a			;85a7
	ret m			;85a8   ; fin de la linea
	add a,040h		;85a9   ; en verde
	call 0eb05h		;85ab   ; la rutina que escribe en el video, copiada en la RAM
	sub 040h		;85ae
	cp 02fh		;85b0   ; los espacios no suenan
	jr z,una_letra		;85b2
	ld hl,097deh		;85b4   ; sonido de cada letra
	call toca_hasta_una_espera		;85b7
	jr una_letra		;85ba

; ----------------------------------------------------------------------
; ===== PIEZAS SUELTAS =====
; ----------------------------------------------------------------------
espera_mas_de_un_segundo:
	ld a,060h		;85bc
espera_cuadros:		; a, cuantos
	ld hl,0fc9eh		;85be
	ld (hl),000h		;85c1
espera_un_cuadro:
	cp (hl)			;85c3
	jr nz,espera_un_cuadro		;85c4
	ret			;85c6
borra_la_pantalla:
	ld hl,01800h		;85c7
	ld bc,00300h		;85ca
	ld a,02fh		;85cd
	jp 00056h		;85cf   ; BIOS FILVRM - Fills VRAM with value
esconde_los_sprites:
	ld hl,01b00h		;85d2
	ld bc,00100h		;85d5
	ld a,0c8h		;85d8
	jp 00056h		;85da   ; BIOS FILVRM - Fills VRAM with value
suma_a_hl:
	add a,l			;85dd
	ld l,a			;85de
	ret nc			;85df
	inc h			;85e0
	ret			;85e1
resta_de_de_bc:
	ld a,e			;85e2
	sub c			;85e3   ; las columnas
	ld e,a			;85e4
	ld a,d			;85e5
	sub b			;85e6   ; las lineas
	ld d,a			;85e7
	ret			;85e8
al_azar:		; sale en a
	push hl			;85e9
	ld a,(0e916h)		;85ea   ; el ultimo numero al azar
	and 01fh		;85ed
	add a,080h		;85ef
	ld h,a			;85f1
	ld a,r		;85f2   ; del contador de refresco
	ld l,a			;85f4
	add a,(hl)			;85f5   ; un byte de la ROM cualquiera
	ld (0e916h),a		;85f6   ; el ultimo numero al azar
	ld (hl),a			;85f9
	pop hl			;85fa
	ret			;85fb
busca_la_casilla:		; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	push de			;85fc
	call casilla_de_la_pantalla		;85fd
	push hl			;8600
	pop iy		;8601
	ld de,0d480h		;8603   ; lo que hay entre una y otra
	add iy,de		;8606
	pop de			;8608
	ret			;8609
casilla_de_la_pantalla:
	ld h,000h		;860a
	ld a,d			;860c
	rla			;860d   ; la linea, entre ocho y por treinta y dos
	rl h		;860e
	rla			;8610
	rl h		;8611
	and 0e0h		;8613   ; la fila
	ld l,a			;8615
	srl e		;8616   ; entre ocho
	srl e		;8618
	srl e		;861a
	ld d,018h		;861c
	add hl,de			;861e
	ret			;861f
sprite_numero:		; a
	ld h,01bh		;8620
	add a,a			;8622   ; por 4
	add a,a			;8623
	ld l,a			;8624
	ret			;8625
linea_del_sprite:
	call sprite_numero		;8626   ; a
	ld a,d			;8629
	jp 0eb00h		;862a   ; la rutina que escribe en el video, copiada en la RAM
linea_y_columna:
	call linea_del_sprite		;862d
	ld a,e			;8630
	jp 0eb05h		;8631   ; la rutina que escribe en el video, copiada en la RAM
dibujo_del_sprite:
	call sprite_numero		;8634   ; a
	inc l			;8637
	inc l			;8638
	ld a,b			;8639
	add a,a			;863a   ; por 4
	add a,a			;863b
	jp 0eb00h		;863c   ; la rutina que escribe en el video, copiada en la RAM
sprite_entero:		; a, cual; d y e, linea y columna; h, dibujo; l, color
	push hl			;863f
	call linea_y_columna		;8640
	pop hl			;8643
	ld a,h			;8644
	add a,a			;8645   ; por 4
	add a,a			;8646
	call 0eb05h		;8647   ; la rutina que escribe en el video, copiada en la RAM
	ld a,l			;864a
	jp 0eb05h		;864b   ; la rutina que escribe en el video, copiada en la RAM
alarga_la_barra:
	ld a,(0e902h)		;864e   ; hasta donde llega la barra
	add a,008h		;8651   ; el tope sube ocho
	cp 0c8h		;8653   ; 200 como mucho
	jr c,tope_nuevo		;8655
	ld a,0c8h		;8657
tope_nuevo:
	ld (0e902h),a		;8659   ; hasta donde llega la barra
	ld c,008h		;865c   ; y la barra, otros ocho
	jr suma_a_la_barra		;865e
come:
	ld a,(0e902h)		;8660   ; hasta donde llega la barra
	ld c,014h		;8663   ; veinte
suma_a_la_barra:
	ld b,a			;8665
	ld a,(0e91ch)		;8666   ; la barra
	add a,c			;8669
	cp b			;866a   ; sin pasar del tope
	jr c,pinta_la_barra		;866b
	ld a,b			;866d
	jr pinta_la_barra		;866e
gasta_la_barra:
	ld a,(0e902h)		;8670   ; hasta donde llega la barra
	ld b,a			;8673
	ld a,(0e91ch)		;8674   ; la barra
	sub 002h		;8677   ; dos
	ret c			;8679
	jr nz,pinta_la_barra		;867a
	ld a,001h		;867c   ; se acabo
	ld (0e91dh),a		;867e   ; si ha perdido
	xor a			;8681
pinta_la_barra:
	ld (0e91ch),a		;8682   ; la barra
	ld c,a			;8685
	srl b		;8686   ; una casilla por cada ocho
	srl b		;8688
	srl b		;868a
	ld hl,01842h		;868c
	call 00053h		;868f   ; BIOS SETWRT - Enables VDP to write
una_casilla_de_la_barra:
	ld a,c			;8692
	sub 008h		;8693
	jr c,la_casilla_partida		;8695
	ld c,a			;8697
	ld a,0ffh		;8698
una_casilla_de_la_barra_p1:
	call 0eb05h		;869a   ; la rutina que escribe en el video, copiada en la RAM
	djnz una_casilla_de_la_barra		;869d
	xor a			;869f
	ret			;86a0
la_casilla_partida:
	add a,0ffh		;86a1
	ld c,000h		;86a3
	jr una_casilla_de_la_barra_p1		;86a5
se_tocan:		; de contra bc; h y l, el alcance; con acarreo, si
	push de			;86a7
	ld a,b			;86a8
	ex af,af'			;86a9   ; lo guarda en los de repuesto
	ld a,c			;86aa
	add a,010h		;86ab
	cp 020h		;86ad   ; en el borde de la pantalla
	jr nc,mira_la_columna		;86af
	ld a,e			;86b1
	add a,020h		;86b2
	ld e,a			;86b4
	ld a,c			;86b5
	add a,020h		;86b6
	ld c,a			;86b8
mira_la_columna:
	ld a,c			;86b9
	ld bc,00707h		;86ba
	call mira_si_esta_dentro		;86bd
	pop de			;86c0
	ret			;86c1
mira_si_esta_dentro:
	add a,c			;86c2
	cp e			;86c3
	jr c,no_se_tocan		;86c4
	sub c			;86c6   ; el margen de la izquierda
	sub l			;86c7
	cp e			;86c8
	jr nc,no_se_tocan		;86c9
	ex af,af'			;86cb   ; y lo recupera
	add a,b			;86cc   ; lo mismo, en la otra direccion
	cp d			;86cd
	jr c,no_se_tocan		;86ce
	sub b			;86d0   ; el margen de arriba
	sub h			;86d1
	cp d			;86d2
	ret c			;86d3
no_se_tocan:
	or a			;86d4
	ret			;86d5
suma_puntos:		; bc, de diez en diez
	ld hl,(0e909h)		;86d6   ; los puntos, de diez en diez
	add hl,bc			;86d9
	ld (0e909h),hl		;86da   ; los puntos, de diez en diez
	push hl			;86dd
	ld de,0e90bh		;86de   ; un hueco para escribir numeros
	call numero_a_cifras		;86e1
	ld hl,01827h		;86e4   ; su sitio
	ld b,080h		;86e7
	call escribe_el_numero		;86e9
	pop de			;86ec
	ld hl,(0e907h)		;86ed   ; el record
	or a			;86f0   ; sin acarreo, para restar
	sbc hl,de		;86f1   ; contra el record
	ret nc			;86f3
	ld (0e907h),de		;86f4   ; el record
	ld hl,01807h		;86f8   ; record nuevo
	ld b,000h		;86fb
escribe_el_numero:
	ld de,0e90bh		;86fd   ; un hueco para escribir numeros
	jr escribe_con_un_cero		;8700
numero_a_cifras:
	ld bc,02710h		;8702   ; las cinco cifras
	call saca_una_cifra		;8705
	ld bc,003e8h		;8708
	call saca_una_cifra		;870b
tres_cifras:
	ld bc,00064h		;870e
	call saca_una_cifra		;8711
	ld bc,0000ah		;8714
	call saca_una_cifra		;8717
	ld a,l			;871a   ; lo que sobra son las unidades
	ld (de),a			;871b
	ret			;871c
saca_una_cifra:
	xor a			;871d
resta_otra_vez:
	sbc hl,bc		;871e   ; cuantas veces cabe
	inc a			;8720
	jr nc,resta_otra_vez		;8721
	add hl,bc			;8723   ; una de mas
	dec a			;8724
	ld (de),a			;8725
	inc de			;8726
	ret			;8727
escribe_con_un_cero:
	call salta_los_ceros		;8728
	ld a,b			;872b
	jp 0eb05h		;872c   ; la rutina que escribe en el video, copiada en la RAM
salta_los_ceros:
	ld a,(de)			;872f
	or a			;8730
	jr nz,escribe		;8731   ; b, el color; de, el texto
	ld a,02bh		;8733
	add a,b			;8735   ; un punto en su lugar
	call 0eb00h		;8736   ; la rutina que escribe en el video, copiada en la RAM
	inc de			;8739
	inc hl			;873a
	jr salta_los_ceros		;873b
escribe:		; b, el color; de, el texto
	call 00053h		;873d   ; BIOS SETWRT - Enables VDP to write
escribe_una_letra:
	ld a,(de)			;8740
	or a			;8741
	ret m			;8742
	add a,b			;8743
	call 0eb05h		;8744   ; la rutina que escribe en el video, copiada en la RAM
	inc de			;8747
	jr escribe_una_letra		;8748
escribe_el_piso:		; a, el numero
	push hl			;874a
	inc a			;874b   ; empiezan en uno
	ld l,a			;874c
	ld h,000h		;874d
	ld de,0e90dh		;874f   ; un hueco para escribir numeros
	call tres_cifras		;8752
	pop hl			;8755
	ld de,0e90eh		;8756   ; un hueco para escribir numeros
	ld b,080h		;8759
	jp salta_los_ceros		;875b
suena:		; hl, el efecto; solo si importa mas que el que suena
	ld a,(0e91eh)		;875e   ; cuanto importa el efecto que suena
	cp (hl)			;8761
	ret c			;8762
	ld a,(hl)			;8763
	ld (0e91eh),a		;8764   ; cuanto importa el efecto que suena
	inc hl			;8767
	ld (0e920h),hl		;8768   ; por donde va el efecto
	ld a,001h		;876b
	ld (0e91fh),a		;876d   ; si suena un efecto
	ret			;8770
sigue_el_efecto:
	ld a,(0e91fh)		;8771   ; si suena un efecto
	or a			;8774   ; no suena nada
	ret z			;8775
	ld hl,(0e920h)		;8776   ; por donde va el efecto
	call toca_hasta_una_espera		;8779
	ld (0e920h),hl		;877c   ; por donde va el efecto
	or a			;877f
	ret p			;8780
quita_el_efecto:
	xor a			;8781
	ld (0e91fh),a		;8782   ; si suena un efecto
	ld a,00ah		;8785
	ld (0e91eh),a		;8787   ; cuanto importa el efecto que suena
	ret			;878a
calla:
	call quita_el_efecto		;878b
	ld hl,097b4h		;878e   ; calla todo
toca_hasta_una_espera:
	ld a,(hl)			;8791
	inc hl			;8792
	cp 010h		;8793
	ret nc			;8795   ; 20h, espera; FFh, se acabo
	push de			;8796
	ld e,(hl)			;8797
	inc hl			;8798
	call 00093h		;8799   ; BIOS WRTPSG - Writes data to PSG-register
	pop de			;879c
	jr toca_hasta_una_espera		;879d

; ----------------------------------------------------------------------
; ===== LOS PUNTITOS Y LA MANZANA =====
; ----------------------------------------------------------------------
los_puntitos_se_cierran:
	ld a,(0e931h)		;879f   ; cuantos puntitos estan pisados
	or a			;87a2   ; ninguno
	ret z			;87a3
	ld ix,0e942h		;87a4   ; los puntitos pisados, cuatro sitios
	ld b,004h		;87a8   ; cuatro a la vez
mira_un_puntito:
	exx			;87aa
	ld a,(ix+001h)		;87ab   ; su linea
	or a			;87ae
	call nz,cierra_un_puntito		;87af
	inc ix		;87b2
	inc ix		;87b4
	exx			;87b6
	djnz mira_un_puntito		;87b7
	ret			;87b9
cierra_un_puntito:
	ld d,a			;87ba
	ld e,(ix+000h)		;87bb   ; su columna
	ld hl,00808h		;87be
	ld bc,(0e91ah)		;87c1   ; la columna del jugador
	call se_tocan		;87c5   ; de contra bc; h y l, el alcance; con acarreo, si
	ret c			;87c8   ; aun lo esta pisando
	call busca_la_casilla		;87c9   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld (iy+000h),001h		;87cc   ; ahora es pared
	ld a,(0e900h)		;87d0   ; el piso, de 0 a 31
	and 003h		;87d3
	add a,030h		;87d5   ; con el ladrillo de este piso
	call 0eb00h		;87d7   ; la rutina que escribe en el video, copiada en la RAM
	ld hl,0e931h		;87da   ; cuantos puntitos estan pisados
	dec (hl)			;87dd   ; cuantos puntitos estan pisados
	ld (ix+001h),000h		;87de   ; su linea
	ld hl,0983ch		;87e2   ; sonido de la pared
	jp suena		;87e5   ; hl, el efecto; solo si importa mas que el que suena
mueve_la_manzana:
	ld a,(0e93ah)		;87e8   ; la manzana en el aire: 1, lanzada; 2, cayendo
	or a			;87eb   ; no hay manzana en el aire
	ret z			;87ec   ; no hay ninguna en el aire
	dec a			;87ed
	ld a,(0e93bh)		;87ee   ; lo que se mueve la manzana, o por donde va su caida
	ld c,a			;87f1
	ld de,(0e93dh)		;87f2   ; la columna de la manzana
	jp nz,cae_la_manzana		;87f6   ; cae
	add a,e			;87f9
	cp 0f8h		;87fa   ; se ha salido
	jp nc,quita_la_manzana		;87fc
	ld e,a			;87ff
mira_donde_da:
	ld (0e93dh),de		;8800   ; la columna de la manzana
	call casilla_hacia		;8804   ; c
	ld a,(iy+000h)		;8807   ; esa casilla
	and 00fh		;880a
	cp 001h		;880c   ; una pared
	jp z,rompe_la_pared		;880e
	ld hl,00b08h		;8811
	ld a,005h		;8814
	call sprite_entero		;8816   ; a, cual; d y e, linea y columna; h, dibujo; l, color
	ld a,(0e917h)		;8819   ; cuantos enemigos hay
	or a			;881c   ; no hay enemigos
	ret z			;881d
	ld b,a			;881e   ; los enemigos
	ld ix,0e952h		;881f   ; las fichas de los enemigos
mira_a_un_enemigo:
	push bc			;8823
	ld a,(ix+00ch)		;8824   ; si le han dado
	or (ix+000h)		;8827   ; como esta: 0, vivo; desde 1, escondido
	call z,le_da		;882a   ; si no esta ya dado ni escondido
	ld bc,00010h		;882d
	add ix,bc		;8830
	pop bc			;8832
	djnz mira_a_un_enemigo		;8833
	ret			;8835
le_da:
	ld hl,00808h		;8836
	ld c,(ix+002h)		;8839   ; su columna
	ld b,(ix+003h)		;883c   ; su linea
	call se_tocan		;883f   ; de contra bc; h y l, el alcance; con acarreo, si
	ret nc			;8842   ; no le ha dado
	ld l,(ix+008h)		;8843   ; su casilla, byte bajo
	ld h,(ix+009h)		;8846   ; su casilla, byte alto
	res 7,(hl)		;8849   ; deja su casilla
	ld bc,(0e93bh)		;884b   ; lo que se mueve la manzana, o por donde va su caida
	ld a,(ix+001h)		;884f   ; la clase: 0, azul; 1, morado; 2, rojo
	cp 002h		;8852   ; el rojo da un premio mas
	ld a,b			;8854
	jr nz,cuenta_los_puntos		;8855
	inc a			;8857
cuenta_los_puntos:
	ld (ix+00dh),a		;8858   ; los puntos que ha dado
	ld (ix+00ch),001h		;885b   ; dado
	add a,a			;885f   ; por 2
	ld hl,098cch		;8860   ; cada uno vale mas que el anterior
	call suma_a_hl		;8863
	inc b			;8866
	ld a,(0e93ah)		;8867   ; la manzana en el aire: 1, lanzada; 2, cayendo
	dec a			;886a
	jr z,apunta_los_puntos		;886b
	ld c,000h		;886d
apunta_los_puntos:
	ld (0e93bh),bc		;886f   ; lo que se mueve la manzana, o por donde va su caida
	ld c,(hl)			;8873
	inc hl			;8874
	ld b,(hl)			;8875
	jp suma_puntos		;8876   ; bc, de diez en diez
cae_la_manzana:
	ld hl,09909h		;8879   ; cada vez mas deprisa
	call suma_a_hl		;887c
	ld a,(hl)			;887f
	ld hl,0e93bh		;8880   ; lo que se mueve la manzana, o por donde va su caida
	inc (hl)			;8883   ; lo que se mueve la manzana, o por donde va su caida
	cp 080h		;8884   ; a tope
	jr nz,baja_la_manzana		;8886
	ld a,004h		;8888
	dec (hl)			;888a   ; lo que se mueve la manzana, o por donde va su caida
baja_la_manzana:
	add a,d			;888b
	cp 0b8h		;888c   ; el suelo
	jr nc,quita_la_manzana		;888e
	ld d,a			;8890
	jp mira_donde_da		;8891
rompe_la_pared:
	ld (iy+000h),003h		;8894   ; queda una escalera
	ld a,035h		;8898
	call 0eb00h		;889a   ; la rutina que escribe en el video, copiada en la RAM
	ld hl,0983ch		;889d   ; sonido de la pared
	call suena		;88a0   ; hl, el efecto; solo si importa mas que el que suena
quita_la_manzana:
	xor a			;88a3
	ld (0e93ah),a		;88a4   ; la manzana en el aire: 1, lanzada; 2, cayendo
	ld de,0c800h		;88a7
	ld a,005h		;88aa
	jp linea_y_columna		;88ac

; ----------------------------------------------------------------------
; ===== EL JUGADOR =====
; ----------------------------------------------------------------------
mueve_al_jugador:
	ld de,(0e91ah)		;88af   ; la columna del jugador
	ld a,(0e927h)		;88b3   ; si esta en el aire: 1, saltando; 2, cayendo
	or a			;88b6   ; no esta en el aire
	jp nz,en_el_aire		;88b7   ; en el aire
	ld a,(0e928h)		;88ba   ; si esta subiendo o bajando una escalera
	or a			;88bd   ; no esta en una escalera
	jp nz,en_la_escalera		;88be   ; en una escalera
	ld a,(0e925h)		;88c1   ; con que se juega: 0, flechas; 1, palanca
	call mira_las_flechas		;88c4   ; las flechas
	ld b,a			;88c7
	ld a,(0e929h)		;88c8   ; si sigue apretado el boton
	or a			;88cb   ; el boton esta suelto
	jr nz,anda		;88cc   ; el boton no se ha soltado
	push bc			;88ce
	ld a,(0e925h)		;88cf   ; con que se juega: 0, flechas; 1, palanca
	call 000d8h		;88d2   ; BIOS GTTRIG - Returns current trigger status
	pop bc			;88d5
	or a			;88d6
	jp nz,pulsa_el_boton		;88d7   ; salta, o tira la manzana
anda:
	ld a,e			;88da
	and 007h		;88db   ; en medio de una casilla no se sube
	jr nz,a_un_lado		;88dd
	ld a,001h		;88df
	bit 6,b		;88e1   ; abajo
	jp z,por_la_escalera		;88e3
	neg		;88e6   ; cambia de signo
	bit 5,b		;88e8   ; arriba
	jp z,por_la_escalera		;88ea
a_un_lado:
	ld a,001h		;88ed
	bit 7,b		;88ef   ; a la derecha
	jr z,un_paso_de_lado		;88f1
	neg		;88f3   ; cambia de signo
	bit 4,b		;88f5   ; a la izquierda
	jr z,un_paso_de_lado		;88f7
	ld a,e			;88f9
	and 007h		;88fa
	ret z			;88fc   ; quieto
	ld a,(0e92eh)		;88fd   ; acaba el paso que tenia a medias
un_paso_de_lado:
	ld (0e92eh),a		;8900   ; hacia donde mira: 1, a la derecha; FFh, a la izquierda
	ld (0e92dh),a		;8903   ; lo que se mueve de lado
	add a,e			;8906
	ld e,a			;8907
	and 007h		;8908
	jp z,hay_suelo_debajo		;890a   ; en una casilla justa: que hay debajo
	call si_choca		;890d   ; si choca
coloca_al_jugador:
	ld (0e91ah),de		;8910   ; la columna del jugador
	call sube_ocho_lineas		;8914
	xor a			;8917
	call linea_y_columna		;8918
	ld a,(0e928h)		;891b   ; si esta subiendo o bajando una escalera
	or a			;891e   ; no esta en una escalera
	ld a,(0e92ah)		;891f   ; la cuenta de los pasos
	jr nz,dibujo_de_la_escalera		;8922
	rra			;8924   ; entre 4
	rra			;8925
	and 003h		;8926
	ld b,a			;8928
	ld a,(0e92dh)		;8929   ; lo que se mueve de lado
	or a			;892c   ; no va de lado
	jr z,mira_lo_que_pisa		;892d
	ld a,(0e92eh)		;892f   ; hacia donde mira: 1, a la derecha; FFh, a la izquierda
	or a			;8932
	jp m,pon_su_dibujo		;8933
	ld a,b			;8936
	add a,010h		;8937   ; los dibujos del otro lado
	ld b,a			;8939
pon_su_dibujo:
	xor a			;893a
	call dibujo_del_sprite		;893b
mira_lo_que_pisa:
	ld a,(0e92ah)		;893e   ; la cuenta de los pasos
	inc a			;8941
	ld (0e92ah),a		;8942   ; la cuenta de los pasos
	and 03fh		;8945   ; cada 64 pasos
	call z,gasta_la_barra		;8947   ; gasta
	ld de,(0e91ah)		;894a   ; la columna del jugador
	ld bc,0fdfdh		;894e   ; el centro del cuerpo
	call resta_de_de_bc		;8951
	call busca_la_casilla		;8954   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld a,(iy+000h)		;8957   ; esa casilla
	and 00fh		;895a
	cp 002h		;895c   ; un puntito
	jp z,pisa_un_puntito		;895e
	cp 005h		;8961   ; la calavera
	jr z,le_mata		;8963
	cp 004h		;8965   ; una manzana
	jr z,coge_la_manzana		;8967
	ret c			;8969   ; nada, pared o escalera
	cp 00ah		;896a   ; la salida
	ret z			;896c
	ex af,af'			;896d   ; lo guarda en los de repuesto
	call quita_la_cosa		;896e
	ex af,af'			;8971   ; y lo recupera
	cp 00ch		;8972   ; una estrella
	jr nc,coge_una_estrella		;8974
	cp 009h		;8976
	ret nc			;8978
	cp 006h		;8979   ; la F blanca
	jp z,come		;897b
	cp 007h		;897e   ; la F roja
	jp z,alarga_la_barra		;8980
	ld a,001h		;8983   ; la P: desde ahora, salta mas
	ld (0e926h),a		;8985   ; si salta mas alto
	ret			;8988
dibujo_de_la_escalera:
	bit 2,a		;8989
	ld b,004h		;898b
	jr z,pon_su_dibujo		;898d
	ld b,014h		;898f
	jr pon_su_dibujo		;8991
sube_ocho_lineas:
	ld a,d			;8993
	sub 008h		;8994
	ld d,a			;8996
	ld a,e			;8997
	or a			;8998
	ret z			;8999
	dec e			;899a   ; los sprites salen un punto corridos
	ret			;899b
le_mata:
	ld a,001h		;899c
	ld (0e91dh),a		;899e   ; si ha perdido
	ret			;89a1
coge_la_manzana:
	ld a,(0e904h)		;89a2   ; si lleva una manzana
	or a			;89a5   ; no lleva manzana
	ret nz			;89a6   ; ya lleva una
	ld a,001h		;89a7
	ld (0e904h),a		;89a9   ; si lleva una manzana
	push hl			;89ac
	ld hl,01b03h		;89ad
	ld a,009h		;89b0   ; se pone rojo
	call 0eb00h		;89b2   ; la rutina que escribe en el video, copiada en la RAM
	pop hl			;89b5
quita_la_cosa:
	ld (iy+000h),000h		;89b6   ; esa casilla
	ld a,02fh		;89ba   ; hueco
	call 0eb00h		;89bc   ; la rutina que escribe en el video, copiada en la RAM
	ld hl,0981ah		;89bf   ; sonido de coger
	jp suena		;89c2   ; hl, el efecto; solo si importa mas que el que suena
coge_una_estrella:
	ex af,af'			;89c5   ; lo guarda en los de repuesto
	ld a,(0e930h)		;89c6   ; cuantas estrellas lleva
	inc a			;89c9
	cp 004h		;89ca   ; la cuarta
	jr z,abre_la_salida		;89cc
	ret nc			;89ce
apunta_el_color:
	ld (0e930h),a		;89cf   ; cuantas estrellas lleva
	ex af,af'			;89d2   ; y lo recupera
	and 003h		;89d3
	ld hl,098deh		;89d5   ; de que color es
	call suma_a_hl		;89d8
	ld b,(hl)			;89db
	ex af,af'			;89dc   ; y lo recupera
	dec a			;89dd
	push af			;89de
	ld hl,0e932h		;89df   ; las cuatro ranuras: arriba, el color pedido; abajo, el cogido
	call suma_a_hl		;89e2
	ld a,(hl)			;89e5
	or b			;89e6   ; junto al que pedia esa ranura
	ld (hl),a			;89e7
	inc hl			;89e8
	inc hl			;89e9
	inc hl			;89ea
	inc hl			;89eb
	ld d,(hl)			;89ec
	ld c,d			;89ed
	ld b,000h		;89ee
	sla c		;89f0   ; por 2
	rl b		;89f2
	sla c		;89f4   ; por 2
	rl b		;89f6
	sla c		;89f8   ; por 2
	rl b		;89fa
	ld hl,02000h		;89fc   ; y la ranura cambia de color
	add hl,bc			;89ff
	ld bc,00008h		;8a00
	call 00056h		;8a03   ; BIOS FILVRM - Fills VRAM with value
	pop af			;8a06
	ld hl,0186fh		;8a07
	call suma_a_hl		;8a0a
	ld a,d			;8a0d
	jp 0eb00h		;8a0e   ; la rutina que escribe en el video, copiada en la RAM
abre_la_salida:
	call apunta_el_color		;8a11
	ld hl,(0e918h)		;8a14   ; donde esta la salida
	ld a,l			;8a17
	or h			;8a18
	ret z			;8a19   ; este piso no tiene
	ld (hl),00ah		;8a1a   ; un agujero
	ld bc,02b80h		;8a1c   ; su sitio en la pantalla
	add hl,bc			;8a1f
	ld (0e918h),hl		;8a20   ; donde esta la salida
	ld hl,097fbh		;8a23   ; sonido de la salida
	jp suena		;8a26   ; hl, el efecto; solo si importa mas que el que suena
pisa_un_puntito:
	ld a,e			;8a29
	and 0f8h		;8a2a
	ld e,a			;8a2c
	ld a,d			;8a2d
	and 0f8h		;8a2e
	ld d,a			;8a30
	ld ix,0e942h		;8a31   ; los puntitos pisados, cuatro sitios
	ld b,004h		;8a35   ; cuatro sitios
mira_si_ya_esta:
	ld l,(ix+000h)		;8a37   ; su columna
	ld a,(ix+001h)		;8a3a   ; su linea
	or a			;8a3d
	jr z,apunta_el_puntito		;8a3e
	ld h,a			;8a40
	sbc hl,de		;8a41
	ret z			;8a43   ; este ya estaba
	inc ix		;8a44
	inc ix		;8a46
	djnz mira_si_ya_esta		;8a48
	ret			;8a4a
apunta_el_puntito:
	ld (ix+000h),e		;8a4b   ; su columna
	ld (ix+001h),d		;8a4e   ; su linea
	ld hl,0e931h		;8a51   ; cuantos puntitos estan pisados
	inc (hl)			;8a54   ; cuantos puntitos estan pisados
	ret			;8a55
mira_las_flechas:		; sale en b
	exx			;8a56
	call 000d5h		;8a57   ; BIOS GTSTCK - Returns the joystick status
	ld hl,098f7h		;8a5a   ; flechas
	call suma_a_hl		;8a5d
	ld a,(hl)			;8a60
	exx			;8a61
	ret			;8a62
casilla_de_delante:
	ld a,(0e92eh)		;8a63   ; hacia donde mira: 1, a la derecha; FFh, a la izquierda
	ld c,a			;8a66
casilla_hacia:		; c
	push de			;8a67
	ld a,c			;8a68
	or a			;8a69   ; segun hacia donde vaya
	jp m,busca_esa_casilla		;8a6a
	ld a,e			;8a6d
	add a,007h		;8a6e   ; por el lado derecho
	ld e,a			;8a70
busca_esa_casilla:
	call busca_la_casilla		;8a71   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	pop de			;8a74
	ret			;8a75
si_choca:
	call choca_de_lado		;8a76
	ret nz			;8a79
	ld a,(0e91ah)		;8a7a   ; la columna del jugador
	ld e,a			;8a7d
	ret			;8a7e
hay_suelo_debajo:
	call busca_la_casilla		;8a7f   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld a,(iy+000h)		;8a82   ; esa casilla
	and 00fh		;8a85
	cp 003h		;8a87   ; en una escalera
	jp z,coloca_al_jugador		;8a89
	ld a,(iy+020h)		;8a8c   ; la casilla de debajo
	and 00fh		;8a8f
	cp 001h		;8a91   ; pared
	jp z,coloca_al_jugador		;8a93
	cp 003h		;8a96
	jp z,coloca_al_jugador		;8a98
	call empieza_a_caer		;8a9b
	jp coloca_al_jugador		;8a9e
empieza_a_caer:
	xor a			;8aa1
	ld (0e92dh),a		;8aa2   ; lo que se mueve de lado
	ld a,002h		;8aa5   ; cae
	ld (0e927h),a		;8aa7   ; si esta en el aire: 1, saltando; 2, cayendo
	ld hl,0990bh		;8aaa
	ld (0e92bh),hl		;8aad   ; por donde va el salto
	ret			;8ab0
por_la_escalera:
	ex af,af'			;8ab1   ; lo guarda en los de repuesto
	call hay_escalera		;8ab2   ; si la hay
	jp nz,a_un_lado		;8ab5
	bit 5,b		;8ab8
	ld a,(iy-020h)		;8aba   ; la casilla de encima
	jr z,sube_o_baja		;8abd
	ld a,(iy+020h)		;8abf   ; la casilla de debajo
sube_o_baja:
	and 00fh		;8ac2
	cp 001h		;8ac4
	jp z,a_un_lado		;8ac6
	ex af,af'			;8ac9   ; y lo recupera
	ld (0e928h),a		;8aca   ; si esta subiendo o bajando una escalera
	add a,d			;8acd
	ld d,a			;8ace
	jp coloca_al_jugador		;8acf
hay_escalera:
	call casilla_hacia		;8ad2   ; c
	ld a,(iy-020h)		;8ad5   ; la casilla de encima
	and 00fh		;8ad8
	cp 003h		;8ada   ; arriba
	ret z			;8adc   ; aqui
	ld a,(iy+000h)		;8add   ; esa casilla
	and 00fh		;8ae0
	cp 003h		;8ae2
	ret z			;8ae4
	bit 6,b		;8ae5
	ret nz			;8ae7   ; hacia abajo
	ld a,(iy+020h)		;8ae8   ; la casilla de debajo
	and 00fh		;8aeb
	cp 003h		;8aed
	ret			;8aef
en_la_escalera:
	ld a,(0e904h)		;8af0   ; si lleva una manzana
	or a			;8af3   ; no lleva manzana
	jr z,un_punto_de_escalera		;8af4
	ld hl,0e929h		;8af6   ; si sigue apretado el boton
	ld a,(0e93ah)		;8af9   ; la manzana en el aire: 1, lanzada; 2, cayendo
	or (hl)			;8afc   ; con la manzana, tambien se puede tirar
	jr nz,un_punto_de_escalera		;8afd
	ld a,(0e925h)		;8aff   ; con que se juega: 0, flechas; 1, palanca
	call 000d8h		;8b02   ; BIOS GTTRIG - Returns current trigger status
	or a			;8b05
	jr nz,tira_la_manzana		;8b06
un_punto_de_escalera:
	ld a,(0e928h)		;8b08   ; si esta subiendo o bajando una escalera
	ld b,a			;8b0b
	add a,d			;8b0c
	ld d,a			;8b0d
	and 007h		;8b0e   ; hasta la casilla siguiente
	jp nz,coloca_al_jugador		;8b10
	xor a			;8b13
	ld (0e928h),a		;8b14   ; si esta subiendo o bajando una escalera
	ld (0e92dh),a		;8b17   ; lo que se mueve de lado
	ld a,b			;8b1a
	or a			;8b1b
	jp p,hay_suelo_debajo		;8b1c
	jp coloca_al_jugador		;8b1f
pulsa_el_boton:
	ld a,001h		;8b22
	bit 7,b		;8b24   ; a la derecha
	jr z,mira_a_ese_lado		;8b26
	neg		;8b28   ; cambia de signo
	bit 4,b		;8b2a   ; a la izquierda
	jr z,mira_a_ese_lado		;8b2c
	xor a			;8b2e
	jr salta_o_tira		;8b2f
mira_a_ese_lado:
	ld (0e92eh),a		;8b31   ; hacia donde mira: 1, a la derecha; FFh, a la izquierda
salta_o_tira:
	ld (0e92dh),a		;8b34   ; lo que se mueve de lado
	ld a,(0e904h)		;8b37   ; si lleva una manzana
	or a			;8b3a   ; no lleva manzana
	jr z,mira_los_dos_pies		;8b3b
	ld a,(0e93ah)		;8b3d   ; la manzana en el aire: 1, lanzada; 2, cayendo
	or a			;8b40   ; no hay manzana en el aire
	jp nz,anda		;8b41
tira_la_manzana:
	xor a			;8b44
	ld (0e904h),a		;8b45   ; si lleva una manzana
	inc a			;8b48
	ld (0e929h),a		;8b49   ; si sigue apretado el boton
	ld hl,01b03h		;8b4c
	ld a,00bh		;8b4f   ; vuelve a ser amarillo
	call 0eb00h		;8b51   ; la rutina que escribe en el video, copiada en la RAM
	dec hl			;8b54
	call 0004ah		;8b55   ; BIOS RDVRM - Reads the content of VRAM | segun como este dibujado
	cp 010h		;8b58   ; de espaldas, en la escalera
	ld bc,00002h		;8b5a   ; la deja caer
	jr z,lanza		;8b5d
	cp 050h		;8b5f
	jr z,lanza		;8b61
	ld a,(0e92eh)		;8b63   ; hacia donde mira: 1, a la derecha; FFh, a la izquierda
	or a			;8b66
	ld bc,00301h		;8b67   ; tres puntos por vuelta
	jp p,lanza		;8b6a
	ld b,0fdh		;8b6d   ; o al otro lado
lanza:
	xor a			;8b6f
manzana_en_el_aire:
	ld (0e93ah),bc		;8b70   ; la manzana en el aire: 1, lanzada; 2, cayendo
	ld (0e93ch),a		;8b74   ; a cuantos lleva dados
	ld (0e93dh),de		;8b77   ; la columna de la manzana
	ret			;8b7b
puede_saltar:
	call busca_la_casilla		;8b7c   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld a,(iy+020h)		;8b7f   ; la casilla de debajo
	and 00fh		;8b82
	cp 001h		;8b84   ; con suelo
	jr nz,no_puede		;8b86
	ld a,(iy+000h)		;8b88   ; esa casilla
	and 00fh		;8b8b
	cp 003h		;8b8d   ; en una escalera, no
	ret nz			;8b8f
no_puede:
	xor a			;8b90
	ret			;8b91
mira_los_dos_pies:
	call puede_saltar		;8b92
	jr nz,salta		;8b95   ; hay suelo debajo
	push de			;8b97
	ld a,e			;8b98
	add a,007h		;8b99   ; el otro pie
	ld e,a			;8b9b
	call puede_saltar		;8b9c
	pop de			;8b9f
	jp z,anda		;8ba0
salta:
	ld a,001h		;8ba3
	ld (0e927h),a		;8ba5   ; si esta en el aire: 1, saltando; 2, cayendo
	ld (0e929h),a		;8ba8   ; si sigue apretado el boton
	ld a,(0e926h)		;8bab   ; si salta mas alto
	or a			;8bae   ; salta lo normal
	ld hl,09900h		;8baf   ; 24 puntos
	jr z,empieza_el_salto		;8bb2
	ld hl,09914h		;8bb4   ; 40, con la P
empieza_el_salto:
	ld (0e92bh),hl		;8bb7   ; por donde va el salto
en_el_aire:
	ld hl,(0e92bh)		;8bba   ; por donde va el salto
	ld a,(hl)			;8bbd
	inc hl			;8bbe
	cp 080h		;8bbf   ; sigue bajando igual
	jr nz,un_paso_del_salto		;8bc1
	ld a,004h		;8bc3
	dec hl			;8bc5
un_paso_del_salto:
	ld (0e92bh),hl		;8bc6   ; por donde va el salto
	ld b,a			;8bc9
	add a,d			;8bca
	ld d,a			;8bcb
	ld a,(0e92dh)		;8bcc   ; lo que se mueve de lado
	add a,e			;8bcf
	ld e,a			;8bd0
	ld a,b			;8bd1
	or a			;8bd2
	call m,mira_el_techo		;8bd3   ; subiendo: el techo
	ld a,(0e92dh)		;8bd6   ; lo que se mueve de lado
	or a			;8bd9   ; no va de lado
	call nz,rebota_en_la_pared		;8bda   ; de lado: una pared
	call mira_el_suelo		;8bdd   ; bajando: el suelo
	jp coloca_al_jugador		;8be0
mira_el_techo:
	call hay_techo		;8be3
	ret nz			;8be6   ; no hay
	ld a,(0e91ah)		;8be7   ; la columna del jugador
	and 007h		;8bea
	jr nz,da_en_el_techo		;8bec
	push de			;8bee
	ld a,(0e91ah)		;8bef   ; la columna del jugador
	ld e,a			;8bf2
	call hay_techo		;8bf3
	pop de			;8bf6
	ret nz			;8bf7
da_en_el_techo:
	ld a,(0e91bh)		;8bf8   ; la linea del jugador
	ld d,a			;8bfb
	ld hl,09909h		;8bfc   ; a caer
	ld (0e92bh),hl		;8bff   ; por donde va el salto
	jr suena_el_choque		;8c02
rebota_en_la_pared:
	call choca_de_lado		;8c04
	ret nz			;8c07
	ld a,(0e91ah)		;8c08   ; la columna del jugador
	ld e,a			;8c0b
	ld a,(0e92dh)		;8c0c   ; lo que se mueve de lado
	neg		;8c0f   ; hacia el otro lado
	ld (0e92dh),a		;8c11   ; lo que se mueve de lado
	ld (0e92eh),a		;8c14   ; hacia donde mira: 1, a la derecha; FFh, a la izquierda
suena_el_choque:
	ld hl,0984ch		;8c17   ; sonido del choque
	jp suena		;8c1a   ; hl, el efecto; solo si importa mas que el que suena
mira_el_suelo:
	ld a,(0e927h)		;8c1d   ; si esta en el aire: 1, saltando; 2, cayendo
	cp 002h		;8c20   ; cayendo desde el principio
	jr z,cae_hasta_algo		;8c22
	call hay_suelo		;8c24
	ret nz			;8c27
llega_al_suelo:
	ld a,d			;8c28
	and 0f8h		;8c29
	ld d,a			;8c2b
	xor a			;8c2c
	ld (0e927h),a		;8c2d   ; si esta en el aire: 1, saltando; 2, cayendo
	ld a,(0e92eh)		;8c30   ; hacia donde mira: 1, a la derecha; FFh, a la izquierda
	ld (0e92dh),a		;8c33   ; lo que se mueve de lado
	ld a,(0e93ah)		;8c36   ; la manzana en el aire: 1, lanzada; 2, cayendo
	or a			;8c39   ; no hay manzana en el aire
	ret nz			;8c3a
	inc e			;8c3b
	inc e			;8c3c
	inc e			;8c3d
	call busca_la_casilla		;8c3e   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	dec e			;8c41
	dec e			;8c42
	dec e			;8c43
	ld a,(iy+020h)		;8c44   ; la casilla de debajo
	cp 001h		;8c47   ; si pisa una pared
	ret nz			;8c49
	ld a,(iy+040h)		;8c4a   ; la de dos mas abajo
	cp 004h		;8c4d   ; y debajo hay una manzana
	ret nz			;8c4f
	ld bc,00040h		;8c50   ; la manzana
	add iy,bc		;8c53   ; la siguiente
	add hl,bc			;8c55
	ld (iy+000h),000h		;8c56   ; se suelta
	ld a,02fh		;8c5a
	call 0eb00h		;8c5c   ; la rutina que escribe en el video, copiada en la RAM
	push iy		;8c5f
	pop hl			;8c61
	push de			;8c62
	call sitio_de_la_casilla		;8c63   ; hl, la casilla; sale en de
	ld bc,00002h		;8c66   ; y cae
	ld a,001h		;8c69
	call manzana_en_el_aire		;8c6b
	pop de			;8c6e
	ret			;8c6f
cae_hasta_algo:
	call busca_la_casilla		;8c70   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld a,(iy+020h)		;8c73   ; la casilla de debajo
	and 00fh		;8c76
	cp 001h		;8c78
	jr z,llega_al_suelo		;8c7a
	cp 003h		;8c7c
	jr z,llega_al_suelo		;8c7e
	ret			;8c80
choca_de_lado:
	call casilla_de_delante		;8c81
	ld a,(iy+000h)		;8c84   ; esa casilla
	and 00fh		;8c87
	cp 001h		;8c89
	ret z			;8c8b
	ld a,d			;8c8c
	and 007h		;8c8d
	jr z,mira_la_de_debajo		;8c8f
	ld a,(iy+020h)		;8c91   ; la casilla de debajo
mira_la_de_debajo:
	and 00fh		;8c94
	cp 001h		;8c96
	ret			;8c98
hay_suelo:
	push de			;8c99
	ld a,d			;8c9a
	add a,008h		;8c9b   ; una casilla mas abajo
	ld d,a			;8c9d
	call hay_techo		;8c9e
	pop de			;8ca1
	ret			;8ca2
hay_techo:
	call busca_la_casilla		;8ca3   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld a,(iy+000h)		;8ca6   ; esa casilla
	and 00fh		;8ca9
	cp 001h		;8cab
	ret z			;8cad
	ld a,e			;8cae
	and 007h		;8caf
	jr z,mira_si_es_pared		;8cb1
	ld a,l			;8cb3
	inc a			;8cb4   ; en el borde, la primera de la fila
	and 01fh		;8cb5
	ld a,(iy+001h)		;8cb7   ; la casilla de al lado
	jr nz,mira_si_es_pared		;8cba
	ld a,(iy-01fh)		;8cbc   ; la primera de la fila
mira_si_es_pared:
	and 00fh		;8cbf
	cp 001h		;8cc1
	ret			;8cc3

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS =====
; ----------------------------------------------------------------------
mueve_a_los_enemigos:
	ld a,(0e917h)		;8cc4   ; cuantos enemigos hay
	or a			;8cc7   ; no hay enemigos
	ret z			;8cc8   ; este piso no tiene
	ld b,a			;8cc9
	ld a,001h		;8cca
	ld (0e92fh),a		;8ccc   ; a que enemigo le toca
	ld ix,0e952h		;8ccf   ; las fichas de los enemigos
uno_detras_de_otro:
	push bc			;8cd3
	call mueve_a_un_enemigo		;8cd4
	ld hl,0e92fh		;8cd7   ; a que enemigo le toca
	inc (hl)			;8cda   ; a que enemigo le toca
	ld bc,00010h		;8cdb
	add ix,bc		;8cde
	pop bc			;8ce0
	djnz uno_detras_de_otro		;8ce1
	ret			;8ce3
mueve_a_un_enemigo:
	dec (ix+00ah)		;8ce4   ; lo que falta para que se mueva
	ret nz			;8ce7   ; no le toca
	ld e,(ix+002h)		;8ce8   ; su columna
	ld d,(ix+003h)		;8ceb   ; su linea
	ld c,(ix+004h)		;8cee   ; hacia que lado va
	ld b,(ix+005h)		;8cf1   ; hacia arriba o abajo
	ld a,(ix+001h)		;8cf4   ; la clase: 0, azul; 1, morado; 2, rojo
	or a			;8cf7
	ld h,002h		;8cf8   ; el morado y el rojo, cada dos
	jr nz,mira_como_esta		;8cfa
	inc h			;8cfc   ; el azul, cada tres
mira_como_esta:
	ld (ix+00ah),h		;8cfd   ; lo que falta para que se mueva
	ld h,a			;8d00
	ld a,(ix+00ch)		;8d01   ; si le han dado
	or a			;8d04
	jp nz,ensena_los_puntos		;8d05   ; le han dado
	ld a,h			;8d08
	cp 002h		;8d09   ; ¿2?
	ld a,(ix+000h)		;8d0b   ; como esta: 0, vivo; desde 1, escondido
	jp z,el_rojo_rebota		;8d0e   ; el rojo va por libre
	or a			;8d11
	jp nz,escondido		;8d12   ; escondido
	ld l,(ix+008h)		;8d15   ; su casilla, byte bajo
	ld h,(ix+009h)		;8d18   ; su casilla, byte alto
	ld a,(ix+006h)		;8d1b   ; 0, anda; 1, cae; 2, sube o baja
	sub 001h		;8d1e
	jp z,cae		;8d20
	jp p,por_la_escalera_2		;8d23
	ld a,e			;8d26
	and 007h		;8d27
	jp z,elige_camino		;8d29
	ld a,e			;8d2c
	add a,c			;8d2d
	ld e,a			;8d2e
pon_su_dibujo_2:
	ld (ix+002h),e		;8d2f   ; su columna
	ld (ix+003h),d		;8d32   ; su linea
	ld a,(ix+004h)		;8d35   ; hacia que lado va
	or a			;8d38
	ld hl,00601h		;8d39
	jp m,de_espaldas		;8d3c
	ld h,016h		;8d3f
de_espaldas:
	ld a,(ix+006h)		;8d41   ; 0, anda; 1, cae; 2, sube o baja
	cp 002h		;8d44   ; en una escalera
	jr nz,mueve_las_patas		;8d46
	ld hl,00810h		;8d48
mueve_las_patas:
	ld a,(0e915h)		;8d4b   ; la cuenta de las vueltas
	bit 4,a		;8d4e   ; cada dieciseis
	jr nz,su_color		;8d50
	ld a,h			;8d52
	add a,l			;8d53
	ld h,a			;8d54
su_color:
	ld a,(ix+001h)		;8d55   ; la clase: 0, azul; 1, morado; 2, rojo
	or a			;8d58
	ld l,007h		;8d59   ; azul
	jr z,mira_si_le_toca		;8d5b
	ld l,005h		;8d5d   ; morado
mira_si_le_toca:
	call pinta_al_enemigo		;8d5f
	inc d			;8d62
	inc e			;8d63
	ld hl,00505h		;8d64
	ld bc,(0e91ah)		;8d67   ; la columna del jugador
	call se_tocan		;8d6b   ; de contra bc; h y l, el alcance; con acarreo, si
	ret nc			;8d6e   ; no
	ld a,001h		;8d6f   ; lo mata
	ld (0e91dh),a		;8d71   ; si ha perdido
	ret			;8d74
pinta_al_enemigo:
	push de			;8d75
	call sube_ocho_lineas		;8d76
	ld a,(0e92fh)		;8d79   ; a que enemigo le toca
	call sprite_entero		;8d7c   ; a, cual; d y e, linea y columna; h, dibujo; l, color
	pop de			;8d7f
	ret			;8d80
ocupa_su_casilla:
	push iy		;8d81
	pop hl			;8d83
marca_la_casilla:
	set 7,(hl)		;8d84   ; para que no se junten dos
	ld (ix+008h),l		;8d86   ; su casilla, byte bajo
	ld (ix+009h),h		;8d89   ; su casilla, byte alto
	jr pon_su_dibujo_2		;8d8c
la_de_antes:
	ld l,(ix+008h)		;8d8e   ; su casilla, byte bajo
	ld h,(ix+009h)		;8d91   ; su casilla, byte alto
	set 7,(hl)		;8d94
	jr pon_su_dibujo_2		;8d96
cae:
	res 7,(hl)		;8d98
	ld hl,09909h		;8d9a   ; como el jugador
	ld a,(ix+007h)		;8d9d   ; por donde va la caida
	call suma_a_hl		;8da0
	ld a,(hl)			;8da3
	inc (ix+007h)		;8da4   ; por donde va la caida
	cp 080h		;8da7   ; ¿negativo?
	jr nz,baja		;8da9
	ld a,002h		;8dab
	dec (ix+007h)		;8dad   ; por donde va la caida
baja:
	add a,d			;8db0
	ld d,a			;8db1
	call busca_la_casilla		;8db2   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld a,(iy+020h)		;8db5   ; la casilla de debajo
	cp 000h		;8db8   ; aire
	jr z,ocupa_su_casilla		;8dba
	cp 002h		;8dbc   ; los puntitos no lo sujetan
	jr z,ocupa_su_casilla		;8dbe
	ld a,d			;8dc0
	and 0f8h		;8dc1
	ld d,a			;8dc3
	ld (ix+006h),000h		;8dc4   ; 0, anda; 1, cae; 2, sube o baja
	jr ocupa_su_casilla		;8dc8
por_la_escalera_2:
	ld a,d			;8dca
	and 007h		;8dcb   ; hasta la casilla siguiente
	jr z,elige_camino		;8dcd
	ld a,d			;8dcf
	add a,b			;8dd0   ; arriba o abajo
	ld d,a			;8dd1
	jp pon_su_dibujo_2		;8dd2
elige_camino:
	res 7,(hl)		;8dd5
	inc (ix+00bh)		;8dd7   ; cuando da la vuelta
	jp z,se_esconde		;8dda   ; el morado se esconde
	call busca_la_casilla		;8ddd   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld a,(iy+000h)		;8de0   ; esa casilla
	cp 003h		;8de3
	jr z,busca_al_jugador		;8de5
	ld a,(iy+020h)		;8de7   ; la casilla de debajo
	cp 000h		;8dea
	jr z,a_caer		;8dec
	cp 002h		;8dee
	jr z,a_caer		;8df0
busca_al_jugador:
	ld hl,(0e91ah)		;8df2   ; la columna del jugador
	ld a,h			;8df5
	cp d			;8df6   ; a la misma altura
	jr z,hacia_el_jugador		;8df7
	ld b,001h		;8df9   ; esta mas abajo
	ld a,(iy+020h)		;8dfb   ; la casilla de debajo
	jr nc,mira_si_puede		;8dfe
	ld b,0ffh		;8e00   ; o mas arriba
	ld a,(iy-020h)		;8e02   ; la casilla de encima
mira_si_puede:
	cp 003h		;8e05   ; por una escalera
	jr z,si_quiere_subir		;8e07
	cp 000h		;8e09
	jr z,si_quiere_subir		;8e0b
	cp 002h		;8e0d
	jr nz,anda_2		;8e0f
si_quiere_subir:
	ld a,b			;8e11
	or a			;8e12
	jp p,no_lo_sigas_al_saltar		;8e13
	ld a,(iy+000h)		;8e16   ; esa casilla
	cp 003h		;8e19
	jr nz,hacia_el_jugador		;8e1b
no_lo_sigas_al_saltar:
	ld a,(ix+006h)		;8e1d   ; 0, anda; 1, cae; 2, sube o baja
	or a			;8e20
	jr nz,toma_la_escalera		;8e21
	ld a,(0e927h)		;8e23   ; si esta en el aire: 1, saltando; 2, cayendo
	or a			;8e26   ; no esta en el aire
	jr z,toma_la_escalera		;8e27
	ld a,l			;8e29
	sub e			;8e2a
	jp p,esta_cerca		;8e2b
	neg		;8e2e   ; cambia de signo
esta_cerca:
	cp 020h		;8e30   ; si salta a menos de 32 puntos
	jr c,anda_2		;8e32
toma_la_escalera:
	ld (ix+005h),b		;8e34   ; hacia arriba o abajo
	ld (ix+006h),002h		;8e37   ; 0, anda; 1, cae; 2, sube o baja
	push iy		;8e3b
	pop hl			;8e3d
	ld a,b			;8e3e
	or a			;8e3f
	ld bc,00020h		;8e40   ; un renglon de la pantalla
	jp m,a_la_de_arriba		;8e43
	add hl,bc			;8e46
un_paso_de_escalera:
	add a,d			;8e47
	ld d,a			;8e48
	jp marca_la_casilla		;8e49
a_la_de_arriba:
	sbc hl,bc		;8e4c
	jr un_paso_de_escalera		;8e4e
a_caer:
	ld (ix+006h),001h		;8e50   ; 0, anda; 1, cae; 2, sube o baja
	ld (ix+007h),000h		;8e54   ; por donde va la caida
	jp la_de_antes		;8e58
hacia_el_jugador:
	ld a,(ix+006h)		;8e5b   ; 0, anda; 1, cae; 2, sube o baja
	cp 002h		;8e5e
	jr nz,anda_2		;8e60
	ld a,(0e91ah)		;8e62   ; la columna del jugador
	cp e			;8e65
	ld c,001h		;8e66   ; a la derecha
	jr nc,fija_el_lado		;8e68
	ld c,0ffh		;8e6a   ; o a la izquierda
fija_el_lado:
	ld (ix+004h),c		;8e6c   ; hacia que lado va
anda_2:
	ld (ix+006h),000h		;8e6f   ; 0, anda; 1, cae; 2, sube o baja
	ld a,e			;8e73
	add a,c			;8e74
	ld e,a			;8e75
	call casilla_hacia		;8e76   ; c
	ld a,(iy+000h)		;8e79   ; esa casilla
	cp 000h		;8e7c
	jp z,ocupa_su_casilla		;8e7e
	cp 002h		;8e81
	jp z,ocupa_su_casilla		;8e83
	cp 003h		;8e86
	jp z,ocupa_su_casilla		;8e88
	ld a,c			;8e8b
	neg		;8e8c   ; una pared: media vuelta
	ld (ix+004h),a		;8e8e   ; hacia que lado va
	ld e,(ix+002h)		;8e91   ; su columna
	ld a,(ix+00bh)		;8e94   ; lo que falta para que se esconda
	add a,020h		;8e97   ; y se acerca el momento de esconderse
	ld (ix+00bh),a		;8e99   ; lo que falta para que se esconda
	jp nc,la_de_antes		;8e9c
se_esconde:
	ld a,(ix+001h)		;8e9f   ; la clase: 0, azul; 1, morado; 2, rojo
	or a			;8ea2   ; el azul, no
	jp z,la_de_antes		;8ea3
	ld a,(0e91bh)		;8ea6   ; la linea del jugador
	cp d			;8ea9   ; ni si esta a la altura del jugador
	jp z,la_de_antes		;8eaa
	ld (ix+000h),001h		;8ead   ; como esta: 0, vivo; desde 1, escondido
	jp pon_su_dibujo_2		;8eb1
ensena_los_puntos:
	cp 040h		;8eb4   ; 64 vueltas
	jr nc,deja_algo		;8eb6
	inc (ix+00ch)		;8eb8   ; si le han dado
	ld a,(ix+00dh)		;8ebb   ; los puntos que ha dado
	add a,019h		;8ebe   ; el cartel de cuanto ha dado
	ld h,a			;8ec0
	ld l,00fh		;8ec1
	jp pinta_al_enemigo		;8ec3
deja_algo:
	ld (ix+00ch),000h		;8ec6   ; si le han dado
	ld (ix+000h),080h		;8eca   ; volvera a salir por otro lado
	ld a,d			;8ece
	cp 020h		;8ecf   ; ¿32?
	ret c			;8ed1
	call busca_la_casilla		;8ed2   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld a,(iy+000h)		;8ed5   ; esa casilla
	cp 000h		;8ed8
	ret nz			;8eda
	call al_azar		;8edb   ; sale en a
	and 007h		;8ede   ; una de cada ocho veces
	ret nz			;8ee0
	ld a,006h		;8ee1   ; una F blanca
	ld (iy+000h),a		;8ee3   ; esa casilla
	add a,032h		;8ee6
	jp 0eb00h		;8ee8   ; la rutina que escribe en el video, copiada en la RAM
escondido:
	inc (ix+000h)		;8eeb   ; como esta: 0, vivo; desde 1, escondido
	cp 080h		;8eee   ; ya toca
	jr z,sale_por_otro_lado		;8ef0
	srl a		;8ef2   ; entre 8
	srl a		;8ef4
	srl a		;8ef6
	add a,020h		;8ef8   ; se hunde, o sale
	ld h,a			;8efa
	ld l,00fh		;8efb
	jp pinta_al_enemigo		;8efd
sale_por_otro_lado:
	call al_azar		;8f00   ; sale en a
	cp 050h		;8f03   ; una linea al azar
	jr nc,sale_por_otro_lado		;8f05
	and 0f8h		;8f07
	add a,010h		;8f09
	ld d,a			;8f0b
	ld a,(0e91bh)		;8f0c   ; la linea del jugador
	cp 060h		;8f0f   ; lejos del jugador
	jr c,busca_un_hueco		;8f11
	ld a,d			;8f13
	add a,050h		;8f14
	ld d,a			;8f16
busca_un_hueco:
	call al_azar		;8f17   ; sale en a
	and 0f8h		;8f1a
	ld e,a			;8f1c
	call busca_la_casilla		;8f1d   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	push iy		;8f20
	pop hl			;8f22
	call primer_hueco_libre		;8f23
	ld (ix+008h),l		;8f26   ; su casilla, byte bajo
	ld (ix+009h),h		;8f29   ; su casilla, byte alto
	call sitio_de_la_casilla		;8f2c   ; hl, la casilla; sale en de
	ld (ix+002h),e		;8f2f   ; su columna
	ld (ix+003h),d		;8f32   ; su linea
	ld (ix+00bh),000h		;8f35   ; lo que falta para que se esconda
	ld a,(0e91ah)		;8f39   ; la columna del jugador
	cp e			;8f3c
	ld a,001h		;8f3d
	jr nc,hacia_donde_sale		;8f3f
	ld a,0ffh		;8f41   ; FFh: si
hacia_donde_sale:
	ld (ix+004h),a		;8f43   ; hacia que lado va
	ret			;8f46
primer_hueco_libre:
	ld bc,00010h		;8f47
	ld a,000h		;8f4a
	cpir		;8f4c   ; una casilla vacia
	dec hl			;8f4e
	ret z			;8f4f
	ld hl,0ecc0h		;8f50   ; o ninguna
	call al_azar		;8f53   ; sale en a
	and 01fh		;8f56
	call suma_a_hl		;8f58
	ret			;8f5b
el_rojo_rebota:
	or a			;8f5c
	jr nz,el_rojo_escondido		;8f5d
	call rebota_de_arriba_abajo		;8f5f
	call rebota_de_lado		;8f62
pinta_el_rojo:
	ld (ix+002h),e		;8f65   ; su columna
	ld (ix+003h),d		;8f68   ; su linea
	ld hl,00908h		;8f6b
	ld a,(0e915h)		;8f6e   ; la cuenta de las vueltas
	bit 2,a		;8f71   ; parpadea
	jr z,mira_si_lo_toca		;8f73
	inc h			;8f75
	ld l,00eh		;8f76
mira_si_lo_toca:
	ld bc,00101h		;8f78
	push de			;8f7b
	call resta_de_de_bc		;8f7c
	ld a,(0e92fh)		;8f7f   ; a que enemigo le toca
	call sprite_entero		;8f82   ; a, cual; d y e, linea y columna; h, dibujo; l, color
	pop de			;8f85
	ld a,(ix+000h)		;8f86   ; como esta: 0, vivo; desde 1, escondido
	or a			;8f89
	ret nz			;8f8a
	ld hl,00606h		;8f8b
	ld bc,(0e91ah)		;8f8e   ; la columna del jugador
	call se_tocan		;8f92   ; de contra bc; h y l, el alcance; con acarreo, si
	ret nc			;8f95
	call gasta_la_barra		;8f96   ; gasta la barra, pero no mata
	ld hl,0982bh		;8f99   ; sonido del rojo
	jp suena		;8f9c   ; hl, el efecto; solo si importa mas que el que suena
el_rojo_escondido:
	inc (ix+000h)		;8f9f   ; como esta: 0, vivo; desde 1, escondido
	jr pinta_el_rojo		;8fa2
rebota_de_arriba_abajo:
	ld a,d			;8fa4
	add a,b			;8fa5
	ld d,a			;8fa6
	sub 020h		;8fa7
	cp 093h		;8fa9   ; los bordes
	jr nc,cambia_de_sentido		;8fab
	push de			;8fad
	ld a,b			;8fae
	or a			;8faf
	jp m,mira_arriba_o_abajo		;8fb0
	ld a,d			;8fb3
	add a,005h		;8fb4   ; bajando, por el borde de abajo
	ld d,a			;8fb6
mira_arriba_o_abajo:
	call busca_la_casilla		;8fb7   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	pop de			;8fba
	ld a,(iy+000h)		;8fbb   ; esa casilla
	cp 001h		;8fbe   ; una pared
	jr z,cambia_de_sentido		;8fc0
	ld a,e			;8fc2
	and 007h		;8fc3
	cp 003h		;8fc5
	ret c			;8fc7
	ld a,l			;8fc8
	inc a			;8fc9
	and 01fh		;8fca
	ld a,(iy+001h)		;8fcc   ; la casilla de al lado
	jr nz,mira_la_otra		;8fcf
	ld a,(iy-01fh)		;8fd1   ; la primera de la fila
mira_la_otra:
	cp 001h		;8fd4
	ret nz			;8fd6   ; no hay pared
cambia_de_sentido:
	ld a,b			;8fd7
	neg		;8fd8   ; cambia de signo
	ld (ix+005h),a		;8fda   ; hacia arriba o abajo
	ld d,(ix+003h)		;8fdd   ; su linea
	ret			;8fe0
rebota_de_lado:
	ld a,e			;8fe1
	add a,c			;8fe2   ; un punto
	ld e,a			;8fe3
	push de			;8fe4
	ld a,c			;8fe5
	or a			;8fe6
	jp m,mira_a_ese_lado_2		;8fe7
	ld a,e			;8fea
	add a,005h		;8feb
	ld e,a			;8fed
mira_a_ese_lado_2:
	call busca_la_casilla		;8fee   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	pop de			;8ff1
	ld a,(iy+000h)		;8ff2   ; esa casilla
	cp 001h		;8ff5
	jr z,cambia_de_lado		;8ff7
	ld a,d			;8ff9
	and 007h		;8ffa
	cp 003h		;8ffc
	ret c			;8ffe
	ld a,(iy+020h)		;8fff   ; la casilla de debajo
	cp 001h		;9002
	ret nz			;9004   ; no hay pared
cambia_de_lado:
	ld a,c			;9005
	neg		;9006   ; cambia de signo
	ld (ix+004h),a		;9008   ; hacia que lado va
	ld e,(ix+002h)		;900b   ; su columna
	ret			;900e

; ----------------------------------------------------------------------
; ===== MONTAR EL PISO =====
; ----------------------------------------------------------------------
monta_el_piso:
	call esconde_los_sprites		;900f
	ld hl,01b00h		;9012
	ld a,0d0h		;9015
	call 0eb00h		;9017   ; la rutina que escribe en el video, copiada en la RAM
	xor a			;901a
	ld (0e917h),a		;901b   ; cuantos enemigos hay
	ld hl,0ed00h		;901e   ; el piso, una casilla por byte
	ld bc,00260h		;9021
	ld a,00ah		;9024   ; el jugador
	cpir		;9026   ; mira si esta en la lista
	ret nz			;9028   ; no hay
	dec hl			;9029
	ld (hl),000h		;902a
	call sitio_de_la_casilla		;902c   ; hl, la casilla; sale en de
	ld (0e91ah),de		;902f   ; la columna del jugador
	ld ix,0e952h		;9033   ; las fichas de los enemigos
	ld a,00bh		;9037   ; los enemigos: 0Bh, 0Ch y 0Dh
busca_enemigos:
	ld hl,0ed00h		;9039   ; el piso, una casilla por byte
	ld bc,00260h		;903c
busca_otro:
	cpir		;903f   ; mira si esta en la lista
	jp z,apunta_un_enemigo		;9041
	inc a			;9044
	cp 00eh		;9045   ; ya no hay mas clases
	jr c,busca_enemigos		;9047
busca_la_salida:
	ld hl,0ef60h		;9049   ; la fila de abajo: 0Fh, donde saldra la salida
	ld bc,00020h		;904c   ; 32 bytes
	ld a,00fh		;904f   ; en la fila de abajo
	cpir		;9051   ; mira si esta en la lista
	jr nz,saca_las_filas		;9053
	dec hl			;9055
	ld (hl),001h		;9056   ; de momento, suelo
	ld (0e918h),hl		;9058   ; donde esta la salida
saca_las_filas:
	ld h,000h		;905b
	ld de,0ed00h		;905d   ; el piso, una casilla por byte
	ld c,013h		;9060   ; diecinueve, y la pantalla baja con cada una
	call baja_la_pantalla		;9062
una_fila:
	push hl			;9065
	ld hl,01ae0h		;9066
	call 00053h		;9069   ; BIOS SETWRT - Enables VDP to write
	pop hl			;906c
	ld b,020h		;906d
una_cosa:
	ld a,(de)			;906f
	cp 009h		;9070   ; una estrella
	jr z,una_estrella		;9072
	jr c,su_caracter		;9074
la_cosa_rara:
	xor a			;9076
su_caracter:
	ld (de),a			;9077
	cp 001h		;9078
	jr z,un_ladrillo		;907a
	push hl			;907c
	ld hl,09bc7h		;907d   ; uno por cosa
	call suma_a_hl		;9080
	ld a,(hl)			;9083
	pop hl			;9084
escribela:
	call 0eb05h		;9085   ; la rutina que escribe en el video, copiada en la RAM
	inc de			;9088
	djnz una_cosa		;9089
	call baja_la_pantalla		;908b
	dec c			;908e
	jr nz,una_fila		;908f
	call pinta_el_suelo		;9091
	call borra_el_marcador		;9094
	xor a			;9097
	ret			;9098
un_ladrillo:
	call ladrillo_de_este_piso		;9099
	jr escribela		;909c
una_estrella:
	ld a,h			;909e
	cp 004h		;909f   ; cuatro como mucho
	jr nc,la_cosa_rara		;90a1
	add a,00ch		;90a3   ; cada una, de un color
	ld (de),a			;90a5
	ld a,h			;90a6
	rrca			;90a7
	rrca			;90a8
	and 0c0h		;90a9
	add a,034h		;90ab
	inc h			;90ad
	jr escribela		;90ae
baja_la_pantalla:
	exx			;90b0
	ld a,004h		;90b1
	call espera_cuadros		;90b3   ; a, cuantos
	ld hl,01880h		;90b6
	ld b,013h		;90b9   ; las diecinueve filas
baja_una_fila:
	push bc			;90bb
	ld bc,00020h		;90bc   ; un renglon de la pantalla
	add hl,bc			;90bf
	push hl			;90c0
	ld de,0ea00h		;90c1   ; un hueco para apuntar filas de la pantalla
	call 00059h		;90c4   ; BIOS LDIRMV - Block transfers to memory from VRAM
	ld bc,00020h		;90c7   ; 32 bytes
	or a			;90ca   ; sin acarreo, para restar
	sbc hl,bc		;90cb
	ex de,hl			;90cd
	ld hl,0ea00h		;90ce   ; un hueco para apuntar filas de la pantalla
	call 0005ch		;90d1   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;90d4
	pop bc			;90d5
	djnz baja_una_fila		;90d6
	exx			;90d8
	ret			;90d9
sitio_de_la_casilla:		; hl, la casilla; sale en de
	push hl			;90da
	ld de,0ed00h		;90db   ; el piso, una casilla por byte
	or a			;90de   ; sin acarreo, para restar
	sbc hl,de		;90df
	ld a,l			;90e1
	ld e,l			;90e2
	sla e		;90e3
	sla e		;90e5
	sla e		;90e7
	srl h		;90e9   ; entre 2
	rra			;90eb   ; entre 2
	srl h		;90ec   ; entre 2
	rra			;90ee   ; entre 2
	and 0f8h		;90ef
	add a,020h		;90f1
	ld d,a			;90f3
	pop hl			;90f4
	ret			;90f5
apunta_un_enemigo:
	inc bc			;90f6
	dec hl			;90f7
	ld (hl),000h		;90f8
	push af			;90fa
	sub 00bh		;90fb   ; su clase
	push af			;90fd
	ld (ix+001h),a		;90fe   ; la clase: 0, azul; 1, morado; 2, rojo
	call sitio_de_la_casilla		;9101   ; hl, la casilla; sale en de
	ld (ix+002h),e		;9104   ; su columna
	ld (ix+003h),d		;9107   ; su linea
	ld (ix+005h),001h		;910a   ; hacia arriba o abajo
	ld (ix+008h),l		;910e   ; su casilla, byte bajo
	ld (ix+009h),h		;9111   ; su casilla, byte alto
	ld (ix+00ah),002h		;9114   ; lo que falta para que se mueva
	pop af			;9118
	push hl			;9119
	push bc			;911a
	ld hl,00607h		;911b
	jr z,hacia_el_jugador_2		;911e
	ld l,005h		;9120
	dec a			;9122
	jr nz,pon_al_rojo		;9123   ; el rojo
hacia_el_jugador_2:
	ld a,(0e91ah)		;9125   ; la columna del jugador
	cp e			;9128
	ld a,0ffh		;9129
	jr c,pon_al_enemigo		;912b
	ld a,h			;912d
	add a,010h		;912e
	ld h,a			;9130
	ld a,001h		;9131
pon_al_enemigo:
	ld (ix+004h),a		;9133   ; hacia que lado va
	call sube_ocho_lineas		;9136
otro_enemigo:
	ld a,(0e917h)		;9139   ; cuantos enemigos hay
	inc a			;913c
	ld (0e917h),a		;913d   ; cuantos enemigos hay
	call sprite_entero		;9140   ; a, cual; d y e, linea y columna; h, dibujo; l, color
	ld bc,00010h		;9143
	add ix,bc		;9146
	pop bc			;9148
	pop hl			;9149
	pop de			;914a
	ld a,(0e917h)		;914b   ; cuantos enemigos hay
	cp 004h		;914e   ; cuatro como mucho
	ld a,d			;9150
	jp c,busca_otro		;9151
	jp busca_la_salida		;9154
pon_al_rojo:
	ld hl,00908h		;9157
	dec d			;915a
	call al_azar		;915b   ; sale en a
	and 001h		;915e   ; a un lado o a otro
	jr nz,apunta_su_lado		;9160
	ld a,0ffh		;9162   ; FFh: si
apunta_su_lado:
	ld (ix+004h),a		;9164   ; hacia que lado va
	jr otro_enemigo		;9167
ladrillo_de_este_piso:
	ld a,(0e900h)		;9169   ; el piso, de 0 a 31
	and 003h		;916c   ; cuatro dibujos
	add a,030h		;916e
	ret			;9170

; ----------------------------------------------------------------------
; ===== LA PAUSA Y EL EDITOR =====
; ----------------------------------------------------------------------
pausa:		; ESCAPE MODE
	call calla		;9171
	ld a,00ch		;9174
	call espera_cuadros		;9176   ; a, cuantos
	ld hl,01800h		;9179   ; guarda el marcador
	ld de,0ea00h		;917c   ; un hueco para apuntar filas de la pantalla
	ld bc,00080h		;917f
	call 00059h		;9182   ; BIOS LDIRMV - Block transfers to memory from VRAM
	call borra_el_marcador		;9185
	ld hl,09b5eh		;9188   ; texto ESCAPE MODE
	ld de,01808h		;918b
	ld bc,0000ch		;918e
	call 0005ch		;9191   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09b6ah		;9194   ; texto RET PLAY
	ld de,01822h		;9197
	ld bc,00016h		;919a
	call 0005ch		;919d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09b80h		;91a0   ; texto STOP COMMAND MODE
	ld de,01842h		;91a3
	ld bc,00011h		;91a6
	ld a,(0e900h)		;91a9   ; el piso, de 0 a 31
	cp 010h		;91ac   ; solo en los dieciseis primeros pisos
	call c,0005ch		;91ae   ; BIOS LDIRVM - Block transfers to VRAM from memory | se ofrece el editor
espera_en_la_pausa:
	ld a,004h		;91b1   ; la fila 4 del teclado
	call 00141h		;91b3   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 7,a		;91b6   ; R
	jr z,vuelve_a_empezar		;91b8   ; a empezar el piso, con uno menos
	ld a,007h		;91ba   ; la fila 7 del teclado
	call 00141h		;91bc   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 4,a		;91bf   ; STOP
	jr nz,mira_RETURN		;91c1
	ld b,a			;91c3
	ld a,(0e900h)		;91c4   ; el piso, de 0 a 31
	cp 010h		;91c7
	jr c,mandos		;91c9   ; COMMAND MODE
	ld a,b			;91cb
mira_RETURN:
	bit 7,a		;91cc
	jr nz,espera_en_la_pausa		;91ce
	ld hl,0ea00h		;91d0   ; el marcador, como estaba
	ld de,01800h		;91d3
	ld bc,00080h		;91d6
	call 0005ch		;91d9   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,(0e915h)		;91dc   ; la cuenta de las vueltas
	ld (0fc9eh),hl		;91df
	jp espera_el_cuadro		;91e2
vuelve_a_empezar:
	ld hl,0e901h		;91e5   ; los monigotes que quedan, contando este
	dec (hl)			;91e8   ; los monigotes que quedan, contando este
	jp z,fin_de_la_partida		;91e9
	call borra_la_pantalla		;91ec
	jp empieza_el_piso		;91ef
borra_el_marcador:
	ld hl,01800h		;91f2
	ld bc,00080h		;91f5
	ld a,02fh		;91f8
	jp 00056h		;91fa   ; BIOS FILVRM - Fills VRAM with value
mandos:		; COMMAND MODE
	call borra_la_pantalla		;91fd
	call esconde_los_sprites		;9200
	call colorea_las_estrellas		;9203
	ld a,001h		;9206   ; desde ahora, del editor
	ld (0e903h),a		;9208   ; si se viene del editor
	ld hl,09bd7h		;920b   ; textos de COMMAND MODE
	ld de,01808h		;920e
	ld bc,00058h		;9211
	call 0005ch		;9214   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,018h		;9217
	call espera_cuadros		;9219   ; a, cuantos
	call 00156h		;921c   ; BIOS KILBUF - Clears keyboard buffer
ensena_un_piso:
	ld hl,0181dh		;921f
	ld a,(0e900h)		;9222   ; el piso, de 0 a 31
	call escribe_el_piso		;9225   ; a, el numero
	call despliega_el_piso		;9228
	call pinta_el_piso		;922b
espera_una_orden:
	call 0009fh		;922e   ; BIOS CHGET - One character input (waiting)
	cp 012h		;9231   ; INS: el siguiente
	jp z,piso_siguiente		;9233
	cp 07fh		;9236   ; DEL: el anterior
	jp z,piso_anterior		;9238
	ld a,006h		;923b   ; la fila 6 del teclado
	call 00141h		;923d   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 5,a		;9240   ; F1: cambiarlo
	jp z,editor		;9242   ; EDITOR MODE
	bit 7,a		;9245   ; F3: cambiar dos de sitio
	jp z,cambia_dos_pisos		;9247
	ld a,007h		;924a   ; la fila 7 del teclado
	call 00141h		;924c   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;924f   ; F4: a la cinta
	jp z,guarda_en_la_cinta		;9251
	bit 1,a		;9254   ; F5: de la cinta
	jp z,lee_de_la_cinta		;9256
	bit 7,a		;9259
	jr nz,espera_una_orden		;925b
	call borra_la_pantalla		;925d
	jp partida_nueva		;9260
pinta_el_piso:
	ld hl,01880h		;9263
	call 00053h		;9266   ; BIOS SETWRT - Enables VDP to write
	ld de,0ed00h		;9269   ; el piso, una casilla por byte
	ld bc,00260h		;926c
una_cosa_2:
	ld a,(de)			;926f
	cp 001h		;9270
	jp z,un_ladrillo_2		;9272
	cp 010h		;9275   ; nada raro
	jr c,su_caracter_2		;9277
	xor a			;9279
	ld (de),a			;927a
su_caracter_2:
	ld hl,09bc7h		;927b   ; caracter de cada cosa
	call suma_a_hl		;927e
	ld a,(hl)			;9281
escribela_2:
	call 0eb05h		;9282   ; la rutina que escribe en el video, copiada en la RAM
	inc de			;9285
	dec bc			;9286
	ld a,c			;9287
	or b			;9288
	jr nz,una_cosa_2		;9289
pinta_el_suelo:
	ld b,020h		;928b   ; 32 veces
una_del_suelo:
	ld a,(de)			;928d
	cp 00fh		;928e   ; la salida
	ld a,0edh		;9290
	jr z,pinta_esa		;9292
	ld a,(0e900h)		;9294   ; el piso, de 0 a 31
	inc a			;9297
	and 003h		;9298
	add a,030h		;929a
pinta_esa:
	call 0eb05h		;929c   ; la rutina que escribe en el video, copiada en la RAM
	inc de			;929f
	djnz una_del_suelo		;92a0
	ret			;92a2
un_ladrillo_2:
	call ladrillo_de_este_piso		;92a3
	jr escribela_2		;92a6
piso_anterior:
	ld a,(0e900h)		;92a8   ; el piso, de 0 a 31
	dec a			;92ab
	jr cambia_de_piso		;92ac
piso_siguiente:
	ld a,(0e900h)		;92ae   ; el piso, de 0 a 31
	inc a			;92b1
cambia_de_piso:
	and 00fh		;92b2   ; solo los dieciseis primeros
	ld (0e900h),a		;92b4   ; el piso, de 0 a 31
	jp ensena_un_piso		;92b7
despliega_el_piso:
	call donde_esta_el_piso		;92ba
dos_casillas:
	ld a,(hl)			;92bd
	rrca			;92be   ; la casilla de la izquierda
	rrca			;92bf
	rrca			;92c0
	rrca			;92c1
	and 00fh		;92c2   ; cuatro bits
	ld (de),a			;92c4
	inc de			;92c5
	ld a,(hl)			;92c6
	and 00fh		;92c7   ; y la de la derecha
	ld (de),a			;92c9
	inc de			;92ca
	inc hl			;92cb
	dec bc			;92cc
	ld a,c			;92cd
	or b			;92ce
	jr nz,dos_casillas		;92cf
	ret			;92d1
donde_esta_el_piso:
	ld de,0ed00h		;92d2   ; el piso, una casilla por byte
	ld a,(0e900h)		;92d5   ; el piso, de 0 a 31
busca_el_piso:		; a, el numero
	ld hl,0c000h		;92d8   ; el mapa, 72 por 78
	ld bc,00140h		;92db   ; 320 bytes cada uno
	and 01fh		;92de
	ret z			;92e0
otro_mas:
	add hl,bc			;92e1
	dec a			;92e2
	jr nz,otro_mas		;92e3
	ret			;92e5
cambia_dos_pisos:
	call borra_el_marcador		;92e6
	ld hl,09bb1h		;92e9   ; texto CHANGE FLOOR
	ld de,01806h		;92ec
	ld bc,00016h		;92ef
	call 0005ch		;92f2   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0184dh		;92f5
	ld a,(0e900h)		;92f8   ; el piso, de 0 a 31
	call escribe_el_piso		;92fb   ; a, el numero
	ld hl,01850h		;92fe
	ld a,0e7h		;9301
	call 0eb00h		;9303   ; la rutina que escribe en el video, copiada en la RAM
	inc hl			;9306
	inc hl			;9307
	ld a,(0e900h)		;9308   ; el piso, de 0 a 31
	ld b,a			;930b
elige_el_otro:
	push hl			;930c
	push bc			;930d
	ld a,b			;930e
	call escribe_el_piso		;930f   ; a, el numero
	call 0009fh		;9312   ; BIOS CHGET - One character input (waiting)
	pop bc			;9315
	pop hl			;9316
	cp 00dh		;9317   ; RETURN
	jr z,cambialos		;9319
	cp 012h		;931b   ; INS
	jr z,sube_uno		;931d
	cp 07fh		;931f   ; DEL
	jr z,baja_uno		;9321
	call 000b7h		;9323   ; BIOS BREAKX - Tests status of CTRL-STOP | STOP
	jp c,mandos		;9326   ; COMMAND MODE
	jr elige_el_otro		;9329
sube_uno:
	inc b			;932b
	jr vuelta_al_primero		;932c
baja_uno:
	dec b			;932e
vuelta_al_primero:
	ld a,b			;932f
	and 00fh		;9330
	ld b,a			;9332
	jr elige_el_otro		;9333
cambialos:
	ld a,(0e900h)		;9335   ; el piso, de 0 a 31
	cp b			;9338
	jp z,mandos		;9339   ; era el mismo
	push bc			;933c
	call busca_el_piso		;933d   ; a, el numero
	ex de,hl			;9340
	pop bc			;9341
	ld a,b			;9342
	call busca_el_piso		;9343   ; a, el numero
cambia_un_byte:
	ld a,(de)			;9346
	ex af,af'			;9347   ; lo guarda en los de repuesto
	ld a,(hl)			;9348
	ld (de),a			;9349
	ex af,af'			;934a   ; y lo recupera
	ld (hl),a			;934b
	inc hl			;934c
	inc de			;934d
	dec bc			;934e
	ld a,c			;934f
	or b			;9350
	jr nz,cambia_un_byte		;9351
	jp mandos		;9353   ; COMMAND MODE
guarda_en_la_cinta:
	ld de,09b91h		;9356   ; textos de la cinta
	ld b,0c0h		;9359   ; 192 veces
	call pide_RETURN		;935b   ; de, el rotulo
	jp c,mandos		;935e   ; COMMAND MODE
	ld a,001h		;9361
	call 000eah		;9363   ; BIOS TAPOON - Turns on the cassette motor and writes the header | el motor y el tono
	jr c,acaba_de_guardar		;9366
	ld c,0d4h		;9368   ; diez marcas
	ld b,00ah		;936a   ; 10 veces
una_marca:
	push bc			;936c
	ld a,c			;936d
	call 000edh		;936e   ; BIOS TAPOUT - Writes data on the tape
	pop bc			;9371
	djnz una_marca		;9372
	ld hl,0c000h		;9374   ; el mapa, 72 por 78
	ld bc,01400h		;9377   ; los dieciseis pisos
un_byte:
	push hl			;937a
	push bc			;937b
	ld a,(hl)			;937c   ; los dieciseis pisos que se pueden cambiar
	call 000edh		;937d   ; BIOS TAPOUT - Writes data on the tape
	pop bc			;9380
	pop hl			;9381
	jr c,acaba_de_guardar		;9382
	inc hl			;9384
	dec bc			;9385
	ld a,c			;9386
	or b			;9387
	jr nz,un_byte		;9388
acaba_de_guardar:
	call 000f0h		;938a   ; BIOS TAPOOF - Stops writing on the tape
	ei			;938d
	jp mandos		;938e   ; COMMAND MODE
lee_de_la_cinta:
	ld de,09b96h		;9391
	ld b,040h		;9394
	call pide_RETURN		;9396   ; de, el rotulo
	jp c,mandos		;9399   ; COMMAND MODE
	call 000e1h		;939c   ; BIOS TAPION - Reads the header block after turning the cassette motor on | busca el tono
	jr c,acaba_de_leer		;939f
	call busca_las_marcas		;93a1   ; y las marcas
	jr c,acaba_de_leer		;93a4
	ld hl,0c000h		;93a6   ; el mapa, 72 por 78
	ld bc,01400h		;93a9   ; los dieciseis pisos
un_byte_2:
	push hl			;93ac
	push bc			;93ad
	call 000e4h		;93ae   ; BIOS TAPIN - Reads data from the tape
	pop bc			;93b1
	pop hl			;93b2
	jr c,acaba_de_leer		;93b3
	ld (hl),a			;93b5   ; a su sitio en la RAM
	inc hl			;93b6
	dec bc			;93b7
	ld a,c			;93b8
	or b			;93b9
	jr nz,un_byte_2		;93ba
acaba_de_leer:
	call 000e7h		;93bc   ; BIOS TAPIOF - Stops reading from the tape
	ei			;93bf
	jp mandos		;93c0   ; COMMAND MODE
busca_las_marcas:
	ld b,00ah		;93c3   ; diez seguidas
mira_una:
	push bc			;93c5
	call 000e4h		;93c6   ; BIOS TAPIN - Reads data from the tape
	pop bc			;93c9
	ret c			;93ca
	cp 0d4h		;93cb   ; es una
	jr nz,busca_las_marcas		;93cd
	djnz mira_una		;93cf
	xor a			;93d1
	ret			;93d2
pide_RETURN:		; de, el rotulo
	exx			;93d3
	call borra_la_pantalla		;93d4
	call esconde_los_sprites		;93d7
	exx			;93da
	ld hl,0190bh		;93db
	call escribe		;93de   ; b, el color; de, el texto
	ld hl,01911h		;93e1
	ld de,09b9bh		;93e4
	call escribe		;93e7   ; b, el color; de, el texto
	ld hl,019e9h		;93ea
	ld de,09ba1h		;93ed
	ld b,000h		;93f0
	call escribe		;93f2   ; b, el color; de, el texto
espera_RETURN:
	call 000b7h		;93f5   ; BIOS BREAKX - Tests status of CTRL-STOP
	ret c			;93f8   ; STOP
	ld a,007h		;93f9   ; la fila 7 del teclado
	call 00141h		;93fb   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 7,a		;93fe
	jr nz,espera_RETURN		;9400
	ld hl,019e9h		;9402
	ld bc,00010h		;9405
	ld a,02fh		;9408
	call 00056h		;940a   ; BIOS FILVRM - Fills VRAM with value
	xor a			;940d
	ret			;940e
editor:		; EDITOR MODE
	ld a,018h		;940f
	call espera_cuadros		;9411   ; a, cuantos
	ld hl,09c2fh		;9414   ; texto EDITOR MODE
	ld de,01808h		;9417
	ld bc,0000dh		;941a
	call 0005ch		;941d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09c3ch		;9420   ; ayuda del editor
	ld de,01820h		;9423
	ld bc,00060h		;9426
	call 0005ch		;9429   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call ladrillo_de_este_piso		;942c
	ld hl,01823h		;942f
	call 0eb00h		;9432   ; la rutina que escribe en el video, copiada en la RAM
	call 00156h		;9435   ; BIOS KILBUF - Clears keyboard buffer
	ld hl,06880h		;9438
	ld (0e905h),hl		;943b   ; el cursor del editor: columna y linea
sigue_el_cursor:
	ld de,(0e905h)		;943e   ; el cursor del editor: columna y linea
	call espera_con_el_cursor		;9442
	ld b,a			;9445
	cp 020h		;9446   ; espacio: borrar
	jp z,borra_una_cosa		;9448
	sub 030h		;944b   ; el 0: la salida
	jp z,pon_la_salida		;944d   ; solo se mueve por la fila de abajo
	cp 001h		;9450   ; el 1: pared
	jp z,pon_una_pared		;9452
	cp 00ah		;9455   ; del 2 al 9
	jp c,pon_una_cosa		;9457
	sub 011h		;945a   ; de la A a la D
	cp 004h		;945c
	jp c,una_letra_2		;945e
	ld a,b			;9461
	cp 01ch		;9462   ; derecha
	jr z,cursor_a_la_derecha		;9464
	cp 01dh		;9466   ; izquierda
	jr z,cursor_a_la_izquierda		;9468
	cp 01eh		;946a   ; arriba
	jr z,cursor_arriba		;946c
	cp 01fh		;946e   ; abajo
	jr z,cursor_abajo		;9470
	cp 00ch		;9472   ; CLS: todo fuera
	jp z,borralo_todo		;9474
	ld a,007h		;9477   ; la fila 7 del teclado
	call 00141h		;9479   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 5,a		;947c   ; BS: salir sin guardar
	jp z,mandos		;947e   ; COMMAND MODE
	bit 2,a		;9481   ; ESC: salir y guardar
	jr nz,sigue_el_cursor		;9483
	call guarda_el_piso		;9485   ; lo guarda
	jp mandos		;9488   ; COMMAND MODE
espera_con_el_cursor:
	ld hl,000ffh		;948b   ; en mayusculas
	ld (0fcabh),hl		;948e
	ld hl,00c0fh		;9491
	push de			;9494
	ld a,(0fc9eh)		;9495
	and 03fh		;9498
	cp 028h		;949a   ; parpadea
	jr c,pinta_el_cursor		;949c
	ld d,0d0h		;949e
pinta_el_cursor:
	dec d			;94a0
	xor a			;94a1
	call sprite_entero		;94a2   ; a, cual; d y e, linea y columna; h, dibujo; l, color
	pop de			;94a5
	call 0009ch		;94a6   ; BIOS CHSNS - Tests the status of the keyboard buffer
	jr z,espera_con_el_cursor		;94a9
	jp 0009fh		;94ab   ; BIOS CHGET - One character input (waiting)
cursor_a_la_derecha:
	ld a,e			;94ae
	add a,008h		;94af
	ld e,a			;94b1
apunta_el_cursor:
	ld (0e905h),de		;94b2   ; el cursor del editor: columna y linea
	jp sigue_el_cursor		;94b6
cursor_a_la_izquierda:
	ld a,e			;94b9
	sub 008h		;94ba
	ld e,a			;94bc
	jr apunta_el_cursor		;94bd
cursor_abajo:
	ld a,d			;94bf
	add a,008h		;94c0
	cp 0b8h		;94c2   ; no baja de ahi
	jp nc,sigue_el_cursor		;94c4
	ld d,a			;94c7
	jr apunta_el_cursor		;94c8
cursor_arriba:
	ld a,d			;94ca
	sub 008h		;94cb
	cp 020h		;94cd   ; ni sube mas
	jp c,sigue_el_cursor		;94cf
	ld d,a			;94d2
	jr apunta_el_cursor		;94d3
borra_una_cosa:
	ld a,0f6h		;94d5
una_letra_2:
	add a,00ah		;94d7
pon_una_cosa:
	push af			;94d9
	call busca_la_casilla		;94da   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	pop af			;94dd
	ld (iy+000h),a		;94de   ; esa casilla
	exx			;94e1
	ld hl,09bc7h		;94e2   ; caracter de cada cosa
	call suma_a_hl		;94e5
	ld a,(hl)			;94e8
	exx			;94e9
pinta_la_cosa:
	call 0eb00h		;94ea   ; la rutina que escribe en el video, copiada en la RAM
	jp sigue_el_cursor		;94ed
pon_una_pared:
	call busca_la_casilla		;94f0   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld (iy+000h),001h		;94f3   ; esa casilla
	call ladrillo_de_este_piso		;94f7
	jr pinta_la_cosa		;94fa
borralo_todo:
	ld hl,0ed00h		;94fc   ; el piso, una casilla por byte
	ld de,0ed01h		;94ff   ; el piso, una casilla por byte
	ld bc,00260h		;9502
	ld (hl),000h		;9505   ; el piso, una casilla por byte
	ldir		;9507   ; 608 bytes
	ld bc,00020h		;9509   ; 32 bytes
	ld (hl),001h		;950c   ; menos el suelo
	ldir		;950e   ; 32 bytes
	call pinta_el_piso		;9510
	jp sigue_el_cursor		;9513
guarda_el_piso:
	call donde_esta_el_piso		;9516
	ex de,hl			;9519
dos_casillas_2:
	ld a,(hl)			;951a
	rlca			;951b   ; a cuatro bits cada una
	rlca			;951c
	rlca			;951d
	rlca			;951e
	inc hl			;951f   ; la casilla de al lado
	or (hl)			;9520   ; las dos en un byte
	ld (de),a			;9521
	inc hl			;9522
	inc de			;9523
	dec bc			;9524
	ld a,c			;9525
	or b			;9526
	jr nz,dos_casillas_2		;9527
	ret			;9529
pon_la_salida:		; solo se mueve por la fila de abajo
	ld de,0b880h		;952a
cursor_de_la_salida:
	call espera_con_el_cursor		;952d
	cp 01ch		;9530   ; derecha
	jr z,salida_a_la_derecha		;9532
	cp 01dh		;9534   ; izquierda
	jr z,salida_a_la_izquierda		;9536
	cp 020h		;9538   ; espacio: ahi
	jr nz,cursor_de_la_salida		;953a
	call busca_la_casilla		;953c   ; de, columna y linea; salen iy, en el piso, y hl, en la pantalla
	ld hl,0ef60h		;953f   ; la fila de abajo: 0Fh, donde saldra la salida
	ld de,0ef61h		;9542   ; la fila de abajo: 0Fh, donde saldra la salida
	ld bc,00020h		;9545   ; 32 bytes
	ld (hl),001h		;9548   ; fuera la de antes
	ldir		;954a   ; 32 bytes
	ld (iy+000h),00fh		;954c   ; y esta
	call pinta_el_piso		;9550
	jp sigue_el_cursor		;9553
salida_a_la_derecha:
	ld a,e			;9556
	add a,008h		;9557
	ld e,a			;9559
	jr cursor_de_la_salida		;955a
salida_a_la_izquierda:
	ld a,e			;955c
	sub 008h		;955d
	ld e,a			;955f
	jr cursor_de_la_salida		;9560

; ----------------------------------------------------------------------
; ===== LOS DIBUJOS Y LA MUSICA =====
; ----------------------------------------------------------------------
dibujos:
	ld ix,09aach		;9562   ; un color por juego de letras
	ld de,00000h		;9566
	ld b,00ch		;9569   ; doce: cuatro colores en cada tercio
un_juego_de_letras:
	push bc			;956b
	push de			;956c
	ld hl,09c9ch		;956d   ; letras
	ld bc,00200h		;9570
	call 0005ch		;9573   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;9576
	ld a,d			;9577
	add a,020h		;9578
	ld h,a			;957a
	ld l,000h		;957b
	ld bc,00200h		;957d
	ld a,(ix+000h)		;9580
	call 00056h		;9583   ; BIOS FILVRM - Fills VRAM with value
	inc d			;9586
	inc d			;9587
	inc ix		;9588
	pop bc			;958a
	djnz un_juego_de_letras		;958b
dibujos_del_piso:
	ld hl,02180h		;958d
	ld c,003h		;9590
en_un_tercio:
	push hl			;9592
	exx			;9593
	pop de			;9594
	ld hl,09ab8h		;9595   ; dibujos del piso
	ld bc,00050h		;9598   ; diez caracteres
	call 0005ch		;959b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	exx			;959e
	ld de,00050h		;959f
	add hl,de			;95a2
	ld de,09b08h		;95a3   ; colores de las estrellas
	ld b,006h		;95a6   ; 6 veces
color_de_una_estrella:
	push bc			;95a8
	ld bc,00008h		;95a9
	ld a,(de)			;95ac
	call 00056h		;95ad   ; BIOS FILVRM - Fills VRAM with value
	ld bc,00008h		;95b0
	add hl,bc			;95b3
	inc de			;95b4
	pop bc			;95b5
	djnz color_de_una_estrella		;95b6
	ld de,00780h		;95b8
	add hl,de			;95bb
	dec c			;95bc
	jr nz,en_un_tercio		;95bd
	ld hl,007b0h		;95bf   ; los trozos de la barra
	ld d,009h		;95c2
	xor a			;95c4
un_trozo_de_barra:
	ld bc,00008h		;95c5
	add hl,bc			;95c8
	call 00056h		;95c9   ; BIOS FILVRM - Fills VRAM with value
	scf			;95cc   ; un punto mas cada vez
	rra			;95cd   ; entre 2
	dec d			;95ce
	jr nz,un_trozo_de_barra		;95cf
	ld hl,027b8h		;95d1
	ld bc,00048h		;95d4
	ld a,08bh		;95d7
	call 00056h		;95d9   ; BIOS FILVRM - Fills VRAM with value
	ld hl,09e9ch		;95dc   ; los sprites
	ld de,03800h		;95df
	ld bc,00120h		;95e2
	call 0005ch		;95e5   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,03920h		;95e8
	ld de,09fbch		;95eb   ; sprites 2
	ld c,004h		;95ee
ojos:
	ld b,008h		;95f0   ; 8 veces
media_figura:
	ld a,(de)			;95f2
	call 0eb00h		;95f3   ; la rutina que escribe en el video, copiada en la RAM
	inc hl			;95f6
	inc de			;95f7
	djnz media_figura		;95f8
	ld a,018h		;95fa
	call suma_a_hl		;95fc
	dec c			;95ff
	jr nz,ojos		;9600
	ld ix,09e9ch		;9602   ; y ahora, vueltos
	ld hl,03a00h		;9606
	ld c,009h		;9609
vuelve_un_sprite:
	ld b,010h		;960b
vuelve_una_linea:
	push bc			;960d
	ld b,(ix+000h)		;960e
	ld c,(ix+010h)		;9611
	ld a,010h		;9614
vuelve_un_punto:
	rr b		;9616   ; sale por la derecha
	rr c		;9618
	rl e		;961a   ; y entra por la izquierda
	rl d		;961c
	dec a			;961e
	jr nz,vuelve_un_punto		;961f
	pop bc			;9621
	push bc			;9622
	ld a,c			;9623
	cp 003h		;9624   ; los de ojos anchos, un punto menos
	ld a,006h		;9626
	jr nz,recoloca_la_linea		;9628
	dec a			;962a
recoloca_la_linea:
	sla e		;962b   ; lo arrima al borde
	rl d		;962d
	dec a			;962f
	jr nz,recoloca_la_linea		;9630
	ld a,d			;9632
	call 0eb00h		;9633   ; la rutina que escribe en el video, copiada en la RAM
	push hl			;9636
	ld a,010h		;9637
	call suma_a_hl		;9639
	ld a,e			;963c
	call 0eb00h		;963d   ; la rutina que escribe en el video, copiada en la RAM
	pop hl			;9640
	inc hl			;9641
	inc ix		;9642
	pop bc			;9644
	djnz vuelve_una_linea		;9645
	ld de,00010h		;9647
	add hl,de			;964a
	add ix,de		;964b   ; la siguiente
	dec c			;964d
	jr nz,vuelve_un_sprite		;964e
	ld hl,09f5ch		;9650   ; el enemigo, hundiendose
	ld de,03c00h		;9653
	ld bc,00010h		;9656
se_hunde:
	call las_dos_mitades		;9659
	dec c			;965c
	jr nz,se_hunde		;965d
sale:
	inc c			;965f
	call las_dos_mitades		;9660
	ld a,c			;9663
	cp 010h		;9664
	jr nz,sale		;9666
	ld de,03b20h		;9668   ; los carteles de los puntos
	ld bc,00600h		;966b
un_cartel:
	push bc			;966e
	ld hl,09b2eh		;966f
	ld a,c			;9672
	sla a		;9673   ; por ocho: de caracteres a puntos
	sla a		;9675
	sla a		;9677
	call suma_a_hl		;9679
	call media_cifra		;967c
	ld hl,09b26h		;967f   ; cifras pequenas
	call media_cifra		;9682
	pop bc			;9685
	inc c			;9686
	djnz un_cartel		;9687
	ld hl,09fdch		;9689   ; cursor
	ld de,03b00h		;968c
	ld bc,00020h		;968f   ; 32 bytes
	jp 0005ch		;9692   ; BIOS LDIRVM - Block transfers to VRAM from memory
media_cifra:
	push de			;9695
	ld bc,00008h		;9696
	call 0005ch		;9699   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;969c
	ld bc,00010h		;969d
	add hl,bc			;96a0
	ex de,hl			;96a1
	ret			;96a2
las_dos_mitades:
	call una_mitad		;96a3
	push hl			;96a6
	ld a,010h		;96a7   ; la otra mitad del sprite
	call suma_a_hl		;96a9
	call una_mitad		;96ac
	pop hl			;96af
	ret			;96b0
una_mitad:
	push hl			;96b1
	push bc			;96b2
	push de			;96b3
	call 0005ch		;96b4   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;96b7
	ld bc,00010h		;96b8
	ex de,hl			;96bb
	add hl,bc			;96bc   ; dos caracteres mas alla
	ex de,hl			;96bd
	pop bc			;96be
	pop hl			;96bf
	ret			;96c0
musica:
	ld hl,0e922h		;96c1   ; lo que falta para la nota siguiente
	dec (hl)			;96c4   ; lo que falta para la nota siguiente
	ret nz			;96c5   ; aun no toca
	ld (hl),007h		;96c6   ; siete vueltas
	ld a,(0e923h)		;96c8   ; por que nota va la musica
	ld b,a			;96cb
	inc a			;96cc
	and 03fh		;96cd   ; 64 notas
	ld (0e923h),a		;96cf   ; por que nota va la musica
	ld a,b			;96d2
	ld hl,0970eh		;96d3   ; musica voz B
	call suma_a_hl		;96d6
	push hl			;96d9
	ld bc,00209h		;96da   ; la voz B
	call toca_una_nota		;96dd
	pop hl			;96e0
	ld a,040h		;96e1
	call suma_a_hl		;96e3
	ld bc,0040ah		;96e6   ; y la C
toca_una_nota:
	ld a,(hl)			;96e9
	or a			;96ea
	jp m,silencio		;96eb   ; silencio
	ld hl,0978eh		;96ee   ; el periodo
	sla a		;96f1
	call suma_a_hl		;96f3
	ld e,(hl)			;96f6
	ld a,b			;96f7
	call 00093h		;96f8   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;96fb
	ld e,(hl)			;96fc
	ld a,b			;96fd
	inc a			;96fe
	call 00093h		;96ff   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,c			;9702
	ld e,009h		;9703   ; a medio volumen
	jp 00093h		;9705   ; BIOS WRTPSG - Writes data to PSG-register
silencio:
	ld a,c			;9708
	ld e,000h		;9709
	jp 00093h		;970b   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; DATOS musica_voz_B: 64 notas; 80h es silencio
;   0x970e..0x974e  (64 bytes)
DATA_musica_voz_B:
	defb 007h,080h,007h,080h,00bh,080h,00bh,080h,007h,080h,007h,080h,00bh,080h,00bh,080h	; 970e  ................
	defb 009h,009h,009h,009h,00ah,080h,009h,080h,008h,008h,008h,008h,080h,080h,080h,080h	; 971e  ................
	defb 008h,080h,008h,080h,00ch,080h,00ch,080h,008h,080h,008h,080h,00ch,080h,00ch,080h	; 972e  ................
	defb 00bh,00ch,00bh,00ah,009h,080h,008h,080h,007h,007h,007h,007h,080h,080h,080h,080h	; 973e  ................

; ----------------------------------------------------------------------
; DATOS musica_voz_C: Lo mismo, el bajo
;   0x974e..0x978e  (64 bytes)
DATA_musica_voz_C:
	defb 002h,080h,004h,080h,007h,080h,004h,080h,002h,080h,004h,080h,007h,080h,004h,080h	; 974e  ................
	defb 001h,080h,000h,080h,001h,001h,002h,002h,004h,004h,004h,080h,000h,080h,000h,080h	; 975e  ................
	defb 003h,080h,005h,080h,008h,080h,005h,080h,003h,080h,005h,080h,008h,080h,005h,080h	; 976e  ................
	defb 006h,080h,006h,006h,005h,080h,006h,080h,007h,007h,007h,007h,080h,080h,080h,080h	; 977e  ................

; ----------------------------------------------------------------------
; DATOS notas: El periodo de catorce notas
;   0x978e..0x97aa  (28 bytes)
DATA_notas:
	defb 03bh,002h,0ach,001h,053h,001h,040h,001h,01dh,001h,0feh,000h,0e3h,000h,0d6h,000h	; 978e  ;...S.@.........
	defb 0beh,000h,0aah,000h,0a0h,000h,08fh,000h,07fh,000h,071h,000h	; 979e  ..........q.

; ----------------------------------------------------------------------
; DATOS rutina_para_la_RAM: Escribe un byte en el video
;   0x97aa..0x97b4  (10 bytes)
DATA_rutina_para_la_RAM:
	defb 0f5h,0cdh,053h,000h,0f1h,000h,0d3h,000h,000h,0c9h	; 97aa  ..S.......

; ----------------------------------------------------------------------
; DATOS calla_todo: Parejas: registro del sonido y valor
;   0x97b4..0x97bf  (11 bytes)
DATA_calla_todo:
	defb 006h,000h,007h,0b8h,008h,000h,009h,000h,00ah,000h,0ffh	; 97b4  ...........

; ----------------------------------------------------------------------
; DATOS sonido_del_recuento: Parejas de registro y valor
;   0x97bf..0x97cc  (13 bytes)
DATA_sonido_del_recuento:
	defb 000h,050h,001h,000h,008h,010h,00bh,000h,00ch,005h,00dh,000h,0ffh	; 97bf  .P...........

; ----------------------------------------------------------------------
; DATOS sonido_de_las_ranuras: Parejas de registro y valor
;   0x97cc..0x97d3  (7 bytes)
DATA_sonido_de_las_ranuras:
	defb 000h,01eh,001h,000h,008h,00bh,0ffh	; 97cc

; ----------------------------------------------------------------------
; DATOS sonido_del_bonus: Parejas de registro y valor
;   0x97d3..0x97d9  (6 bytes)
DATA_sonido_del_bonus:
	defb 000h,000h,001h,000h,008h,00dh	; 97d3

; ----------------------------------------------------------------------
; DATOS notas_del_bonus: Cinco tonos
;   0x97d9..0x97de  (5 bytes)
DATA_notas_del_bonus:
	defb 0ffh,041h,057h,067h,07bh	; 97d9

; ----------------------------------------------------------------------
; DATOS sonido_de_cada_letra: Los del mensaje final
;   0x97de..0x97fb  (29 bytes)
DATA_sonido_de_cada_letra:
	defb 000h,032h,001h,000h,002h,096h,003h,000h,004h,000h,005h,001h,006h,00ah,007h,0a0h	; 97de  .2..............
	defb 008h,010h,009h,010h,00ah,010h,00bh,000h,00ch,005h,00dh,000h,0ffh	; 97ee  .............

; ----------------------------------------------------------------------
; DATOS sonido_de_la_salida: Lo primero, lo que importa; 20h, espera
;   0x97fb..0x981a  (31 bytes)
DATA_sonido_de_la_salida:
	defb 000h,000h,078h,001h,000h,008h,010h,00bh,000h,00ch,019h,00dh,000h,020h,020h,020h	; 97fb  ..x..........   
	defb 00dh,000h,020h,020h,020h,00dh,000h,020h,020h,020h,00dh,000h,020h,020h,0ffh	; 980b  ..   ..   ..  .

; ----------------------------------------------------------------------
; DATOS sonido_de_coger: Lo mismo
;   0x981a..0x982b  (17 bytes)
DATA_sonido_de_coger:
	defb 005h,000h,096h,001h,000h,008h,00bh,020h,000h,0c8h,020h,000h,0aah,020h,008h,000h	; 981a  ....... .. .. ..
	defb 0ffh	; 982a

; ----------------------------------------------------------------------
; DATOS sonido_del_rojo: Lo mismo
;   0x982b..0x983c  (17 bytes)
DATA_sonido_del_rojo:
	defb 006h,000h,064h,001h,000h,008h,010h,00bh,046h,00ch,000h,00dh,008h,020h,008h,000h	; 982b  ..d.....F.... ..
	defb 0ffh	; 983b

; ----------------------------------------------------------------------
; DATOS sonido_de_la_pared: Lo mismo
;   0x983c..0x984c  (16 bytes)
DATA_sonido_de_la_pared:
	defb 007h,000h,000h,001h,003h,008h,010h,00bh,000h,00ch,003h,00dh,004h,020h,020h,0ffh	; 983c  .............  .

; ----------------------------------------------------------------------
; DATOS sonido_del_choque: Lo mismo
;   0x984c..0x985a  (14 bytes)
DATA_sonido_del_choque:
	defb 008h,000h,0c8h,001h,002h,008h,010h,00bh,000h,00ch,00ch,00dh,000h,0ffh	; 984c  ..............

; ----------------------------------------------------------------------
; DATOS musica_de_perder: Dieciseis veces tres voces
;   0x985a..0x988a  (48 bytes)
DATA_musica_de_perder:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,035h,0ffh,06bh,035h	; 985a  ............5.k5
	defb 0ffh,06bh,039h,000h,071h,03ch,000h,078h,040h,0ffh,07fh,043h,0ffh,087h,047h,000h	; 986a  .k9.q<.x@..C..G.
	defb 08fh,04ch,000h,097h,050h,0ffh,0a0h,050h,0ffh,0a0h,050h,0ffh,0a0h,050h,0ffh,0a0h	; 987a  .L..P..P..P..P..

; ----------------------------------------------------------------------
; DATOS musica_de_acabar: Dieciseis veces tres voces
;   0x988a..0x98ba  (48 bytes)
DATA_musica_de_acabar:
	defb 08fh,0aah,0d6h,000h,000h,000h,000h,000h,000h,08fh,0aah,0d6h,06bh,08fh,0aah,06bh	; 988a  ............k..k
	defb 08fh,0aah,06bh,08fh,0aah,06bh,08fh,0aah,05fh,071h,0beh,000h,000h,000h,000h,000h	; 989a  ..k..k.._q......
	defb 000h,05fh,071h,0beh,055h,06bh,08fh,055h,06bh,08fh,055h,06bh,08fh,055h,06bh,08fh	; 98aa  ._q.Uk.Uk.Uk.Uk.

; ----------------------------------------------------------------------
; DATOS texto_NO_BONUS: Se usa entero, o solo BONUS
;   0x98ba..0x98c3  (9 bytes)
DATA_texto_NO_BONUS:
	defb 017h,018h,02fh,00bh,018h,017h,01eh,01ch,080h	; 98ba  ../......

; ----------------------------------------------------------------------
; DATOS texto_5000_PTS
;   0x98c3..0x98cc  (9 bytes)
DATA_texto_5000_PTS:
	defb 005h,000h,000h,000h,02fh,019h,01dh,01ch,080h	; 98c3  ..../....

; ----------------------------------------------------------------------
; DATOS puntos_por_enemigo: 100, 200, 500, 1000, 2000, 4000 y 8000
;   0x98cc..0x98da  (14 bytes)
DATA_puntos_por_enemigo:
	defb 00ah,000h,014h,000h,032h,000h,064h,000h,0c8h,000h,090h,001h,020h,003h	; 98cc  ....2.d..... .

; ----------------------------------------------------------------------
; DATOS colores_pedidos: Azul, verde, amarillo y rojo
;   0x98da..0x98de  (4 bytes)
DATA_colores_pedidos:
	defb 050h,020h,0a0h,080h	; 98da

; ----------------------------------------------------------------------
; DATOS colores_cogidos: Los mismos, en la otra mitad
;   0x98de..0x98e2  (4 bytes)
DATA_colores_cogidos:
	defb 005h,002h,00ah,008h	; 98de

; ----------------------------------------------------------------------
; DATOS caracteres_de_las_ranuras: Los extremos y las cuatro
;   0x98e2..0x98e8  (6 bytes)
DATA_caracteres_de_las_ranuras:
	defb 0e9h,02ch,06ch,0ach,0ech,0eah	; 98e2

; ----------------------------------------------------------------------
; DATOS texto_GAME_OVER
;   0x98e8..0x98f7  (15 bytes)
DATA_texto_GAME_OVER:
	defb 02fh,02fh,010h,00ah,016h,00eh,02fh,02fh,018h,01fh,00eh,01bh,02fh,02fh,080h	; 98e8  //....//....//.

; ----------------------------------------------------------------------
; DATOS flechas: De los nueve valores de la palanca a cuatro bits
;   0x98f7..0x9900  (9 bytes)
DATA_flechas:
	defb 0ffh,0d0h,050h,070h,030h,0b0h,0a0h,0e0h,0c0h	; 98f7  ..Pp0....

; ----------------------------------------------------------------------
; DATOS salto: Lo que sube en cada vuelta: 24 puntos
;   0x9900..0x9909  (9 bytes)
DATA_salto:
	defb 0f8h,0fch,0fch,0feh,0feh,0ffh,0ffh,0ffh,0ffh	; 9900  .........

; ----------------------------------------------------------------------
; DATOS caida: Y lo que baja. 80h, sigue igual
;   0x9909..0x9914  (11 bytes)
DATA_caida:
	defb 000h,000h,000h,000h,001h,001h,001h,001h,002h,002h,080h	; 9909  ...........

; ----------------------------------------------------------------------
; DATOS salto_alto: 40 puntos
;   0x9914..0x992b  (23 bytes)
DATA_salto_alto:
	defb 0f8h,0fch,0fch,0fch,0fch,0fch,0fch,0feh,0feh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h	; 9914  ................
	defb 000h,001h,001h,002h,002h,002h,080h	; 9924

; ----------------------------------------------------------------------
; DATOS texto_PUSH_ANY_KEY
;   0x992b..0x9938  (13 bytes)
DATA_texto_PUSH_ANY_KEY:
	defb 026h,02fh,001h,009h,008h,005h,02fh,012h,01ch,018h,00ch,018h,0ffh	; 992b  &/..../......

; ----------------------------------------------------------------------
; DATOS textos_de_la_portada: "(C) 1985 ISOCO"
;   0x9938..0x9951  (25 bytes)
DATA_textos_de_la_portada:
	defb 019h,01bh,00eh,01ch,00eh,017h,01dh,00eh,00dh,02fh,024h,025h,02fh,00ah,01ch,00ch	; 9938  ........./$%/...
	defb 012h,012h,02fh,00ch,018h,01bh,019h,02bh,0ffh	; 9948  ../....+.

; ----------------------------------------------------------------------
; DATOS texto_PUSH_ANY_KEY_2
;   0x9951..0x995e  (13 bytes)
DATA_texto_PUSH_ANY_KEY_2:
	defb 019h,01eh,01ch,011h,02fh,00ah,017h,022h,02fh,014h,00eh,022h,0ffh	; 9951  ..../.."/..".

; ----------------------------------------------------------------------
; DATOS texto_STEPPER
;   0x995e..0x9966  (8 bytes)
DATA_texto_STEPPER:
	defb 01ch,01dh,00eh,019h,019h,00eh,01bh,0ffh	; 995e  ........

; ----------------------------------------------------------------------
; DATOS texto_FLOOR
;   0x9966..0x9975  (15 bytes)
DATA_texto_FLOOR:
	defb 04fh,055h,058h,058h,05bh,02fh,02fh,02fh,02fh,02fh,05ch,04ch,058h,05bh,04eh	; 9966  OUXX[/////\LX[N

; ----------------------------------------------------------------------
; DATOS texto_CONGRATULATION
;   0x9975..0x9984  (15 bytes)
DATA_texto_CONGRATULATION:
	defb 00ch,018h,017h,010h,01bh,00ah,01dh,01eh,015h,00ah,01dh,012h,018h,017h,0ffh	; 9975  ...............

; ----------------------------------------------------------------------
; DATOS texto_SCORE_PTS
;   0x9984..0x999a  (22 bytes)
DATA_texto_SCORE_PTS:
	defb 01ch,00ch,018h,01bh,00eh,02fh,02fh,02fh,028h,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 9984  .....///(///////
	defb 02fh,019h,01dh,01ch,02bh,0ffh	; 9994

; ----------------------------------------------------------------------
; DATOS texto_STEPPER_2
;   0x999a..0x99a4  (10 bytes)
DATA_texto_STEPPER_2:
	defb 01ch,01dh,00eh,019h,019h,00eh,01bh,02fh,028h,0ffh	; 999a  ......./(.

; ----------------------------------------------------------------------
; DATOS mensaje_final: En japones, con letras latinas
;   0x99a4..0x9aac  (264 bytes)
DATA_mensaje_final:
	defb 02fh,003h,002h,016h,00eh,017h,02fh,014h,01eh,01bh,012h,00ah,02fh,018h,016h,00eh	; 99a4  /...../...../...
	defb 00dh,00eh,01dh,018h,01eh,02bh,080h,02fh,016h,018h,01ch,011h,012h,02fh,014h,018h	; 99b4  .....+./...../..
	defb 017h,018h,02fh,028h,010h,00ah,016h,00eh,028h,017h,012h,02fh,01dh,080h,01ch,01eh	; 99c4  ../(....(../....
	defb 012h,01dh,00eh,02fh,010h,018h,012h,014h,00eh,017h,022h,00ah,02fh,00ah,017h,00ah	; 99d4  .../......"./...
	defb 01dh,00ah,010h,00ah,080h,02fh,01ch,00ah,014h,01eh,01ch,00eh,012h,01ch,011h,012h	; 99e4  ...../..........
	defb 01dh,00ah,02fh,028h,00fh,015h,018h,018h,01bh,028h,010h,080h,00ah,02fh,00ah,01bh	; 99f4  ../(.....(.../..
	defb 00eh,00bh,00ah,02fh,00dh,00eh,017h,020h,00ah,02fh,016h,00ah,01dh,00ah,020h,00ah	; 9a04  .../... ./.... .
	defb 02fh,01dh,080h,00eh,010h,00ah,016h,012h,018h,02fh,018h,022h,018h,01ch,00eh,014h	; 9a14  /......../."....
	defb 01eh,00dh,00ah,01ch,00ah,012h,02bh,080h,080h,02fh,00dh,00eh,020h,00ah,02fh,014h	; 9a24  ......+../.. ./.
	defb 018h,01dh,018h,01ch,011h,012h,017h,018h,02fh,017h,00ah,01dh,01ch,01eh,02fh,080h	; 9a34  ......../...../.
	defb 010h,018h,01bh,018h,017h,012h,02fh,01dh,01ch,01eh,010h,012h,017h,018h,02fh,028h	; 9a44  ....../......./(
	defb 010h,00ah,016h,00eh,028h,00dh,080h,00eh,02fh,018h,00ah,012h,01ch,011h,012h,016h	; 9a54  ....(.../.......
	defb 00ah,01ch,011h,018h,01eh,02bh,080h,080h,01ch,00eh,00eh,02fh,022h,018h,01eh,02fh	; 9a64  .....+...../"../
	defb 00ah,010h,00ah,012h,017h,02bh,080h,010h,018h,018h,00dh,02fh,015h,01eh,00ch,014h	; 9a74  .....+...../....
	defb 02bh,080h,080h,001h,009h,008h,005h,02bh,003h,02bh,008h,02fh,02fh,024h,025h,02fh	; 9a84  +......+.+.//$%/
	defb 012h,01ch,018h,00ch,018h,080h,080h,01dh,00eh,015h,02bh,02fh,000h,006h,02eh,002h	; 9a94  ..........+/....
	defb 001h,002h,02eh,005h,001h,004h,000h,0ffh	; 9aa4  ........

; ----------------------------------------------------------------------
; DATOS colores_de_las_letras: Doce juegos
;   0x9aac..0x9ab8  (12 bytes)
DATA_colores_de_las_letras:
	defb 050h,020h,0a0h,080h,050h,020h,0a0h,080h,050h,020h,0a0h,080h	; 9aac  P ..P ..P ..

; ----------------------------------------------------------------------
; DATOS dibujos_del_piso: Diez caracteres
;   0x9ab8..0x9b08  (80 bytes)
DATA_dibujos_del_piso:
	defb 000h,0feh,0feh,0feh,07eh,05eh,04eh,0eeh,000h,098h,098h,098h,098h,068h,068h,068h	; 9ab8  ....~^N......hhh
	defb 000h,0f0h,0fah,0eah,0eah,02ah,0cah,0c0h,000h,0a0h,0a0h,06eh,06eh,06eh,0a0h,0a0h	; 9ac8  .....*.....nnn..
	defb 050h,050h,050h,050h,050h,050h,050h,050h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9ad8  PPPPPPPP........
	defb 020h,030h,090h,09fh,09fh,080h,080h,090h,0d0h,0d0h,0d0h,0d0h,0d0h,0e0h,0e0h,0e0h	; 9ae8   0..............
	defb 0f0h,0f0h,0e0h,0e0h,0a0h,080h,060h,060h,020h,080h,080h,080h,080h,080h,080h,020h	; 9af8  ......`` ...... 

; ----------------------------------------------------------------------
; DATOS colores_de_las_estrellas
;   0x9b08..0x9b0e  (6 bytes)
DATA_colores_de_las_estrellas:
	defb 0a0h,050h,0b0h,070h,050h,080h	; 9b08

; ----------------------------------------------------------------------
; DATOS colores_que_cambian: Los de los puntitos y los brillos
;   0x9b0e..0x9b26  (24 bytes)
DATA_colores_que_cambian:
	defb 0e0h,090h,080h,090h,0e0h,0e0h,0e0h,0e0h,050h,050h,050h,070h,050h,050h,050h,050h	; 9b0e  ........PPPpPPPP
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0deh,0dfh,0deh	; 9b1e  ........

; ----------------------------------------------------------------------
; DATOS cifras_pequenas: Las de los puntos
;   0x9b26..0x9b5e  (56 bytes)
DATA_cifras_pequenas:
	defb 000h,022h,055h,055h,055h,055h,022h,000h,000h,002h,006h,002h,002h,002h,007h,000h	; 9b26  ."UUUU".........
	defb 000h,002h,005h,001h,002h,004h,007h,000h,000h,007h,004h,006h,001h,005h,002h,000h	; 9b36  ................
	defb 000h,022h,065h,025h,025h,025h,072h,000h,000h,022h,055h,015h,025h,045h,072h,000h	; 9b46  ."e%%%r.."U.%Er.
	defb 000h,012h,035h,055h,055h,075h,012h,000h	; 9b56  ..5UUu..

; ----------------------------------------------------------------------
; DATOS texto_ESCAPE_MODE
;   0x9b5e..0x9b6a  (12 bytes)
DATA_texto_ESCAPE_MODE:
	defb 00eh,01ch,00ch,00ah,019h,00eh,02fh,02fh,016h,018h,00dh,00eh	; 9b5e  ......//....

; ----------------------------------------------------------------------
; DATOS texto_RET_PLAY
;   0x9b6a..0x9b80  (22 bytes)
DATA_texto_RET_PLAY:
	defb 01bh,00eh,01dh,0e8h,099h,095h,08ah,0a2h,02fh,02fh,02fh,02fh,02fh,01bh,0e8h,09bh	; 9b6a  ......../////...
	defb 08eh,09ch,09dh,08ah,09bh,09dh	; 9b7a

; ----------------------------------------------------------------------
; DATOS texto_STOP_COMMAND_MODE
;   0x9b80..0x9b91  (17 bytes)
DATA_texto_STOP_COMMAND_MODE:
	defb 01ch,01dh,018h,019h,0e8h,08ch,098h,096h,096h,08ah,097h,08dh,02fh,096h,098h,08dh	; 9b80  ............/...
	defb 08eh	; 9b90

; ----------------------------------------------------------------------
; DATOS textos_de_la_cinta: SAVE, LOAD, FLOOR y PUSH RETURN KEY
;   0x9b91..0x9bb1  (32 bytes)
DATA_textos_de_la_cinta:
	defb 01ch,00ah,01fh,00eh,080h,015h,018h,00ah,00dh,080h,00fh,015h,018h,018h,01bh,080h	; 9b91  ................
	defb 019h,01eh,01ch,011h,02fh,01bh,00eh,01dh,01eh,01bh,017h,02fh,014h,00eh,022h,080h	; 9ba1  ..../....../..".

; ----------------------------------------------------------------------
; DATOS texto_CHANGE_FLOOR
;   0x9bb1..0x9bc7  (22 bytes)
DATA_texto_CHANGE_FLOOR:
	defb 00ch,011h,00ah,017h,010h,00eh,02fh,00fh,015h,018h,018h,01bh,02fh,02fh,02fh,00dh	; 9bb1  ....../.....///.
	defb 00eh,015h,0e7h,012h,017h,01ch	; 9bc1

; ----------------------------------------------------------------------
; DATOS caracter_de_cada_cosa: El de las dieciseis cosas que puede haber en
;   una casilla
;   0x9bc7..0x9bd7  (16 bytes)
DATA_caracter_de_cada_cosa:
	defb 02fh,030h,02eh,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh,03eh,03fh,02fh,0edh	; 9bc7  /0.56789:;<=>?/.

; ----------------------------------------------------------------------
; DATOS textos_de_COMMAND_MODE
;   0x9bd7..0x9c2f  (88 bytes)
DATA_textos_de_COMMAND_MODE:
	defb 04ch,058h,056h,056h,04ah,057h,04dh,02fh,02fh,056h,058h,04dh,04eh,02fh,02fh,02fh	; 9bd7  LXVVJWM//VXMN///
	defb 04fh,055h,058h,058h,05bh,02fh,02fh,02fh,02fh,02fh,02fh,00dh,00eh,015h,0e7h,012h	; 9be7  OUXX[//////.....
	defb 017h,01ch,02fh,02fh,02fh,01bh,00eh,01dh,0e8h,099h,095h,08ah,0a2h,02fh,02fh,02fh	; 9bf7  ..///........///
	defb 00fh,001h,0e8h,08eh,08dh,092h,09dh,02fh,02fh,02fh,00fh,003h,0e8h,08ch,091h,08ah	; 9c07  .......///......
	defb 097h,090h,08eh,02fh,02fh,02fh,00fh,004h,0e8h,09ch,08ah,09fh,08eh,02fh,02fh,02fh	; 9c17  ...///.......///
	defb 00fh,005h,0e8h,095h,098h,08ah,08dh,02fh	; 9c27  ......./

; ----------------------------------------------------------------------
; DATOS texto_EDITOR_MODE
;   0x9c2f..0x9c3c  (13 bytes)
DATA_texto_EDITOR_MODE:
	defb 0ceh,0cdh,0d2h,0ddh,0d8h,0dbh,02fh,02fh,0d6h,0d8h,0cdh,0ceh,02fh	; 9c2f  ......//..../

; ----------------------------------------------------------------------
; DATOS ayuda_del_editor
;   0x9c3c..0x9c9c  (96 bytes)
DATA_ayuda_del_editor:
	defb 02fh,02fh,001h,030h,02fh,002h,02eh,02fh,003h,035h,02fh,004h,036h,02fh,005h,037h	; 9c3c  //.0/../.5/.6/.7
	defb 02fh,006h,038h,02fh,007h,039h,02fh,008h,03ah,02fh,009h,03bh,02fh,000h,0edh,02fh	; 9c4c  /.8/.9/.:/.;/../
	defb 02fh,02fh,00ah,03ch,02fh,00bh,03dh,02fh,00ch,03eh,02fh,00dh,03fh,02fh,02fh,02fh	; 9c5c  //.</.=/.>/.?///
	defb 02fh,02fh,02fh,01ch,019h,00ah,00ch,00eh,0e8h,08eh,09bh,08ah,09ch,08eh,02fh,02fh	; 9c6c  ///...........//
	defb 02fh,02fh,00ch,015h,01ch,0e8h,08ch,095h,08eh,08ah,09bh,02fh,02fh,00eh,01ch,00ch	; 9c7c  //.........//...
	defb 0e8h,08eh,097h,08dh,02fh,02fh,00bh,01ch,0e8h,08ch,08ah,097h,08ch,08eh,095h,02fh	; 9c8c  ....//........./

; ----------------------------------------------------------------------
; DATOS letras: 64 caracteres
;   0x9c9c..0x9e9c  (512 bytes)
DATA_letras:
	defb 038h,044h,0c6h,0c6h,0c6h,044h,038h,000h,018h,038h,018h,018h,018h,018h,03ch,000h	; 9c9c  8D...D8..8....<.
	defb 07ch,0c6h,006h,01ch,070h,0c0h,0feh,000h,07ch,0c6h,006h,03ch,006h,0c6h,07ch,000h	; 9cac  |...p...|..<..|.
	defb 01ch,034h,064h,0c4h,0c4h,0feh,004h,000h,0feh,0c0h,0fch,006h,006h,0c6h,07ch,000h	; 9cbc  .4d...........|.
	defb 07ch,0c6h,0c0h,0fch,0c6h,0c6h,07ch,000h,0feh,0c6h,00ch,018h,038h,038h,038h,000h	; 9ccc  |.....|.....888.
	defb 07ch,0c6h,0c6h,07ch,0c6h,0c6h,07ch,000h,07ch,0c6h,0c6h,07eh,006h,0c6h,07ch,000h	; 9cdc  |..|..|.|..~..|.
	defb 010h,028h,044h,0c6h,0c6h,0feh,0c6h,000h,0fch,0c6h,0c6h,0fch,0c6h,0c6h,0fch,000h	; 9cec  .(D.............
	defb 07ch,0c6h,0c0h,0c0h,0c0h,0c6h,07ch,000h,0f8h,0c4h,0c6h,0c6h,0c6h,0c4h,0f8h,000h	; 9cfc  |.....|.........
	defb 0feh,0c0h,0c0h,0feh,0c0h,0c0h,0feh,000h,0feh,0c0h,0c0h,0feh,0c0h,0c0h,0c0h,000h	; 9d0c  ................
	defb 03ch,062h,0c0h,0ceh,0c2h,066h,03ah,000h,0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,000h	; 9d1c  <b...f:.........
	defb 03ch,018h,018h,018h,018h,018h,03ch,000h,03eh,00ch,00ch,00ch,00ch,0cch,078h,000h	; 9d2c  <.....<.>.....x.
	defb 0c6h,0cch,0f8h,0f0h,0f8h,0cch,0c6h,000h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0feh,000h	; 9d3c  ................
	defb 0c6h,0eeh,0d6h,0d6h,0c6h,0c6h,0c6h,000h,0c6h,0e6h,0f6h,0deh,0ceh,0c6h,0c6h,000h	; 9d4c  ................
	defb 038h,044h,0c6h,0c6h,0c6h,044h,038h,000h,0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; 9d5c  8D...D8.........
	defb 038h,044h,0c6h,0c6h,0deh,044h,03ah,000h,0fch,0c6h,0c6h,0c6h,0fch,0c8h,0c6h,000h	; 9d6c  8D...D:.........
	defb 07ch,0c6h,0c0h,07ch,006h,0c6h,07ch,000h,07eh,018h,018h,018h,018h,018h,018h,000h	; 9d7c  |..|..|.~.......
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h,0c6h,0c6h,0c6h,0c6h,06ch,038h,010h,000h	; 9d8c  ......|.....l8..
	defb 0c6h,0c6h,0c6h,0d6h,0feh,0feh,044h,000h,0c6h,044h,028h,010h,028h,044h,0c6h,000h	; 9d9c  ......D..D(.(D..
	defb 066h,066h,024h,03ch,018h,018h,018h,000h,0feh,004h,008h,010h,020h,040h,0feh,000h	; 9dac  ff$<........ @..
	defb 010h,010h,010h,01ch,012h,012h,01ch,000h,000h,000h,000h,044h,028h,010h,020h,040h	; 9dbc  ...........D(. @
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,000h,024h,066h,0ffh,0ffh,066h,024h,000h	; 9dcc  <B....B<.$f..f$.
	defb 000h,038h,038h,000h,000h,038h,038h,000h,007h,00fh,01fh,01fh,01fh,01fh,00fh,007h	; 9ddc  .88..88.........
	defb 0e0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f0h,0e0h,000h,000h,000h,000h,000h,018h,018h,000h	; 9dec  ................
	defb 0e7h,0e7h,000h,081h,0c3h,0c3h,099h,0bdh,000h,018h,018h,018h,07eh,07eh,03ch,018h	; 9dfc  ............~~<.
	defb 000h,000h,000h,018h,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9e0c  ................
	defb 000h,03ch,03ch,03ch,03ch,03ch,03ch,03ch,000h,0ffh,07eh,03ch,018h,018h,03ch,07eh	; 9e1c  .<<<<<<<..~<..<~
	defb 000h,0ffh,07eh,07eh,07eh,07eh,07eh,0ffh,000h,0ffh,0ffh,055h,0aah,055h,0ffh,07fh	; 9e2c  ..~~~~~....U.U..
	defb 018h,018h,0ffh,07eh,03ch,03ch,066h,042h,000h,081h,07eh,000h,000h,081h,07eh,000h	; 9e3c  ...~<<fB..~...~.
	defb 00eh,01ch,06eh,0e7h,0cfh,0ffh,07eh,03ch,07eh,0bdh,099h,0dbh,07eh,03ch,066h,03ch	; 9e4c  ..n...~<~...~<f<
	defb 0fch,08eh,0bdh,08dh,0bdh,0beh,0fch,078h,07eh,0ffh,0c3h,0dfh,0c3h,0dfh,0dfh,07eh	; 9e5c  .......x~......~
	defb 03ch,042h,0b9h,0adh,0b9h,0a1h,062h,03ch,0e7h,0e7h,000h,081h,0c3h,0c3h,099h,0bdh	; 9e6c  <B....b<........
	defb 01bh,07ch,0f6h,0f6h,0f7h,07eh,0dch,06eh,018h,03ch,046h,0b7h,08fh,0ffh,0ffh,07eh	; 9e7c  .|...~.n.<F....~
	defb 018h,03ch,046h,0b7h,08fh,0ffh,0ffh,07eh,024h,066h,0e7h,018h,018h,0e7h,066h,024h	; 9e8c  .<F....~$f....f$

; ----------------------------------------------------------------------
; DATOS sprites: Nueve; los otros nueve se hacen volviendolos
;   0x9e9c..0x9fbc  (288 bytes)
DATA_sprites:
	defb 000h,000h,000h,000h,006h,0c8h,01eh,03fh,06fh,06fh,0efh,0ffh,03fh,0efh,073h,037h	; 9e9c  .......?oo..?.s7
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0c0h,080h,000h,080h,080h	; 9eac  ................
	defb 000h,000h,000h,000h,0c4h,028h,01eh,03fh,06fh,06fh,0efh,0ffh,07fh,035h,03bh,07bh	; 9ebc  .....(.?oo...5;{
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0c0h,000h,0c0h,080h,000h	; 9ecc  ................
	defb 000h,000h,000h,000h,028h,030h,01eh,03fh,06fh,06fh,0efh,0ffh,07dh,03bh,01bh,03ch	; 9edc  ....(0.?oo..};.<
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0c0h,080h,080h,080h,000h	; 9eec  ................
	defb 000h,000h,000h,000h,0c4h,028h,01eh,03fh,06fh,06fh,0efh,0ffh,07fh,036h,07fh,00fh	; 9efc  .....(.?oo...6..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0c0h,080h,000h,000h,000h	; 9f0c  ................
	defb 000h,000h,000h,000h,019h,013h,01eh,03fh,07fh,0ffh,0ffh,0ffh,07fh,03bh,007h,007h	; 9f1c  .......?.....;..
	defb 000h,000h,000h,000h,080h,000h,000h,000h,080h,0c0h,0c0h,0c0h,000h,080h,080h,000h	; 9f2c  ................
	defb 000h,000h,000h,000h,092h,040h,01eh,03fh,075h,0edh,0ebh,0ffh,061h,0ffh,073h,03bh	; 9f3c  .....@.?u...a.s;
	defb 000h,000h,000h,000h,040h,080h,000h,000h,080h,0c0h,0c0h,0c0h,080h,0c0h,080h,000h	; 9f4c  ....@...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,01fh,023h,05bh,0dbh,0e7h,0ffh,07fh	; 9f5c  ..........#[....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0e0h,0e0h,0e0h,0c0h	; 9f6c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,01eh,03fh,07fh,063h,0dfh,0ffh,0ffh,0ffh,07fh	; 9f7c  ........?.c.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,0c0h,0c0h,0c0h,0c0h,080h	; 9f8c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,00eh,01fh,03fh,024h,040h,052h,064h,07fh,03fh	; 9f9c  .........?$@Rd.?
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,040h,040h,0c0h,0c0h,080h	; 9fac  ...........@@...

; ----------------------------------------------------------------------
; DATOS sprites_2: Las bolas y los ojos
;   0x9fbc..0x9fdc  (32 bytes)
DATA_sprites_2:
	defb 024h,066h,0e7h,018h,018h,0e7h,066h,024h,03ch,018h,081h,0dbh,0dbh,081h,018h,03ch	; 9fbc  $f....f$<......<
	defb 00eh,01ch,06eh,0e7h,0cfh,0ffh,07eh,03ch,0ffh,081h,081h,081h,081h,081h,081h,0ffh	; 9fcc  ..n...~<........

; ----------------------------------------------------------------------
; DATOS cursor
;   0x9fdc..0x9ffc  (32 bytes)
DATA_cursor:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,00eh,03fh,072h,0e4h,0e0h,0f2h,07fh	; 9fdc  ..........?r....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,0a0h,020h,060h,0c0h	; 9fec  ...........@. `.

; ----------------------------------------------------------------------
; DATOS relleno: FFh
;   0x9ffc..0xa000  (4 bytes)
DATA_relleno:
	defb 0ffh,0ffh,0ffh,0ffh	; 9ffc

; ----------------------------------------------------------------------
; DATOS piso_1: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xa000..0xa100  (256 bytes)
DATA_piso_1:
	defb 040h,035h,055h,040h,000h,000h,000h,001h,040h,030h,000h,000h,000h,000h,000h,001h	; a000  @5U@....@0......
	defb 040h,030h,000h,035h,055h,057h,000h,001h,040h,030h,00ch,030h,000h,003h,000h,001h	; a010  @0.5UW..@0.0....
	defb 040h,030h,00ch,030h,000h,003h,000h,001h,07fh,0ffh,0fch,030h,000h,003h,000h,001h	; a020  @0.0.......0....
	defb 040h,000h,00ch,030h,000h,003h,000h,001h,040h,000h,00ch,030h,000h,003h,000h,001h	; a030  @..0....@..0....
	defb 040h,000h,00dh,055h,055h,057h,054h,015h,040h,000h,00ch,000h,000h,003h,000h,001h	; a040  @..UUWT.@.......
	defb 055h,0d5h,05ch,000h,000h,003h,000h,001h,040h,0c0h,01ch,000h,000h,003h,000h,001h	; a050  U.\.....@.......
	defb 040h,0c0h,01ch,000h,000h,003h,000h,001h,040h,0c0h,01ch,000h,000h,003h,000h,001h	; a060  @.......@.......
	defb 075h,055h,0d5h,075h,055h,055h,055h,071h,070h,000h,0c0h,070h,000h,000h,000h,031h	; a070  uU.uUUUqp..p...1
	defb 070h,000h,0c0h,070h,000h,000h,000h,031h,070h,000h,0c0h,070h,000h,000h,000h,031h	; a080  p..p...1p..p...1
	defb 070h,000h,0c0h,070h,000h,000h,000h,031h,055h,055h,055h,055h,055h,015h,055h,055h	; a090  p..p...1UUUUU.UU
	defb 004h,000h,02ah,009h,000h,032h,00bh,000h,087h,009h,000h,0bdh,004h,001h,03dh,00bh	; a0a0  ..*..2........=.
	defb 001h,09dh,009h,002h,019h,004h,002h,02ah,009h,002h,044h,004h,002h,051h,00ah,002h	; a0b0  .......*..D..Q..
	defb 055h,00fh,002h,074h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0c0  U..t............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0f0  ................

; ----------------------------------------------------------------------
; DATOS piso_2: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xa100..0xa200  (256 bytes)
DATA_piso_2:
	defb 055h,055h,075h,055h,05dh,055h,054h,055h,055h,000h,035h,055h,05dh,055h,055h,055h	; a100  UUuU]UTUU.5U]UUU
	defb 055h,000h,035h,000h,00ch,000h,001h,055h,055h,000h,035h,0d5h,055h,055h,05dh,055h	; a110  U.5....UU.5.UU]U
	defb 055h,000h,035h,0c0h,000h,000h,01dh,055h,055h,055h,055h,0c0h,000h,000h,01dh,055h	; a120  U.5....UUUU....U
	defb 000h,001h,000h,0c0h,000h,000h,01ch,000h,055h,05dh,0d5h,055h,055h,055h,055h,055h	; a130  ........U].UUUUU
	defb 055h,05dh,0d5h,055h,055h,055h,055h,055h,040h,000h,0c0h,000h,000h,000h,055h,055h	; a140  U].UUUUU@.....UU
	defb 040h,000h,0c0h,000h,000h,000h,040h,005h,040h,000h,0c0h,000h,000h,000h,040h,005h	; a150  @.....@.@.....@.
	defb 040h,000h,0d4h,001h,055h,057h,040h,005h,040h,000h,0d5h,000h,000h,057h,040h,005h	; a160  @...UW@.@....W@.
	defb 055h,055h,0d5h,040h,000h,057h,075h,055h,000h,001h,0c0h,000h,000h,003h,070h,000h	; a170  UU.@.WuU......p.
	defb 000h,001h,0c0h,000h,003h,055h,070h,000h,000h,001h,0c0h,000h,003h,000h,030h,000h	; a180  .....Up.......0.
	defb 000h,001h,0c0h,000h,003h,000h,030h,000h,055h,045h,055h,055h,055h,055h,055h,055h	; a190  ......0.UEUUUUUU
	defb 009h,000h,01bh,009h,000h,065h,00bh,000h,0afh,004h,000h,0b4h,009h,001h,04fh,00bh	; a1a0  .....e........O.
	defb 001h,055h,006h,001h,06ah,006h,001h,08bh,004h,001h,0a7h,006h,001h,0ach,009h,001h	; a1b0  .U..j...........
	defb 0bch,004h,001h,0f2h,00ah,002h,04eh,00fh,002h,065h,000h,000h,000h,000h,000h,000h	; a1c0  ......N..e......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1f0  ................

; ----------------------------------------------------------------------
; DATOS piso_3: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xa200..0xa300  (256 bytes)
DATA_piso_3:
	defb 050h,000h,000h,000h,001h,055h,000h,005h,050h,000h,010h,000h,000h,000h,000h,005h	; a200  P....U..P.......
	defb 050h,000h,000h,000h,000h,000h,000h,005h,050h,035h,055h,0d5h,054h,044h,055h,0c5h	; a210  P.......P5U.TDU.
	defb 050h,030h,000h,0c0h,005h,045h,040h,0c5h,050h,030h,000h,0c0h,000h,000h,000h,0c5h	; a220  P0...E@.P0......
	defb 000h,030h,000h,0c0h,000h,000h,000h,0c0h,000h,030h,003h,0f0h,000h,000h,000h,0c0h	; a230  .0.......0......
	defb 055h,070h,00dh,05ch,000h,000h,000h,0d5h,050h,030h,035h,057h,000h,000h,000h,0c5h	; a240  Up.\....P05W....
	defb 050h,030h,0d5h,055h,0c0h,000h,000h,0c5h,050h,033h,055h,055h,070h,000h,000h,0c5h	; a250  P0.U....P3UUp...
	defb 050h,03dh,055h,055h,05ch,000h,000h,0c5h,053h,075h,055h,055h,055h,057h,055h,055h	; a260  P=UU\...SuUUUWUU
	defb 053h,040h,000h,000h,000h,007h,040h,005h,053h,040h,000h,000h,000h,007h,040h,005h	; a270  S@....@.S@....@.
	defb 053h,040h,000h,000h,000h,007h,040h,005h,053h,040h,000h,000h,000h,007h,040h,005h	; a280  S@....@.S@....@.
	defb 053h,040h,000h,000h,000h,007h,040h,005h,051h,055h,055h,055h,055h,055h,055h,055h	; a290  S@....@.QUUUUUUU
	defb 009h,000h,009h,00ch,000h,027h,009h,000h,075h,006h,000h,077h,004h,000h,08bh,004h	; a2a0  .....'..u..w....
	defb 000h,08dh,004h,000h,0dbh,009h,001h,008h,00bh,001h,0f3h,004h,002h,015h,009h,002h	; a2b0  ................
	defb 01ch,00bh,002h,034h,004h,002h,035h,004h,002h,045h,00ah,002h,049h,00fh,002h,062h	; a2c0  ...4..5..E..I..b
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2f0  ................

; ----------------------------------------------------------------------
; DATOS piso_4: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xa300..0xa400  (256 bytes)
DATA_piso_4:
	defb 041h,05dh,055h,07ch,0f5h,055h,075h,041h,041h,00dh,000h,000h,000h,000h,070h,041h	; a300  A]U|.UuAA.....pA
	defb 041h,00dh,000h,000h,000h,000h,070h,041h,041h,0d4h,000h,000h,000h,000h,017h,041h	; a310  A.....pAA......A
	defb 041h,0c0h,000h,000h,000h,000h,003h,041h,040h,0d5h,055h,057h,055h,055h,057h,001h	; a320  A......A@.UWUUW.
	defb 040h,0c0h,000h,003h,000h,000h,003h,001h,040h,0c0h,000h,003h,000h,000h,003h,001h	; a330  @.......@.......
	defb 040h,0c0h,000h,003h,09ah,0aah,09bh,069h,040h,0cfh,0ffh,0f3h,006h,0aah,043h,001h	; a340  @......i@.....C.
	defb 040h,0cch,000h,033h,001h,089h,003h,001h,040h,0cfh,0ffh,0f3h,000h,044h,003h,001h	; a350  @..3....@....D..
	defb 040h,0c0h,000h,003h,000h,010h,003h,001h,040h,0c0h,000h,003h,000h,000h,003h,001h	; a360  @.......@.......
	defb 040h,0eah,0aah,0abh,055h,055h,057h,001h,040h,0c0h,000h,003h,040h,000h,003h,001h	; a370  @...UUW.@...@...
	defb 040h,0eah,0aah,0abh,040h,000h,003h,001h,040h,0c0h,000h,003h,040h,000h,003h,001h	; a380  @...@...@...@...
	defb 040h,0c0h,000h,003h,080h,000h,003h,001h,055h,055h,055h,055h,055h,055h,015h,055h	; a390  @.......UUUUUU.U
	defb 009h,000h,00fh,004h,000h,024h,004h,000h,02bh,004h,000h,033h,004h,000h,03bh,009h	; a3a0  .....$..+..3..;.
	defb 000h,0beh,00ch,000h,0c6h,004h,001h,048h,004h,001h,04ch,00ch,001h,05ah,005h,001h	; a3b0  .......H..L..Z..
	defb 065h,005h,001h,06eh,009h,001h,075h,009h,001h,08ah,007h,001h,0a2h,00ah,002h,04bh	; a3c0  e..n..u........K
	defb 008h,002h,057h,00fh,002h,078h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3d0  ..W..x..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3f0  ................

; ----------------------------------------------------------------------
; DATOS piso_5: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xa400..0xa500  (256 bytes)
DATA_piso_5:
	defb 000h,000h,000h,030h,003h,000h,000h,000h,000h,000h,000h,0f0h,003h,0c0h,000h,000h	; a400  ...0............
	defb 000h,000h,003h,0f0h,003h,0f0h,000h,000h,000h,000h,007h,0f0h,003h,0f4h,000h,000h	; a410  ................
	defb 000h,000h,017h,0f0h,003h,0f5h,000h,000h,000h,000h,0ffh,0f0h,003h,0ffh,0c0h,000h	; a420  ................
	defb 000h,003h,0ffh,0fch,00fh,0ffh,0f0h,000h,000h,00fh,0ffh,0f7h,0f7h,0ffh,0fch,000h	; a430  ................
	defb 000h,000h,000h,00fh,0fch,000h,000h,000h,000h,000h,000h,00fh,03ch,000h,000h,000h	; a440  ............<...
	defb 000h,000h,000h,00fh,0fch,000h,000h,000h,000h,00fh,0ffh,0f7h,0f7h,0ffh,0fch,000h	; a450  ................
	defb 000h,003h,0ffh,0fch,00fh,0ffh,0f0h,000h,000h,000h,0ffh,0f0h,003h,0ffh,0c0h,000h	; a460  ................
	defb 000h,000h,017h,0f0h,003h,0f5h,000h,000h,000h,000h,007h,0f1h,013h,0f4h,000h,000h	; a470  ................
	defb 000h,000h,003h,0f1h,013h,0f0h,000h,000h,000h,000h,000h,0f1h,013h,0c0h,000h,000h	; a480  ................
	defb 000h,000h,000h,031h,013h,000h,000h,000h,055h,055h,055h,055h,015h,055h,055h,055h	; a490  ...1....UUUU.UUU
	defb 00dh,000h,050h,009h,000h,069h,009h,000h,077h,004h,000h,0aeh,004h,000h,0b2h,00bh	; a4a0  ..P..i..w.......
	defb 001h,027h,00ah,001h,030h,00bh,001h,039h,004h,001h,0aeh,004h,001h,0b2h,009h,001h	; a4b0  .'..0..9........
	defb 0e9h,009h,001h,0f7h,00ch,002h,010h,00fh,002h,070h,000h,000h,000h,000h,000h,000h	; a4c0  .........p......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4f0  ................

; ----------------------------------------------------------------------
; DATOS piso_6: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xa500..0xa600  (256 bytes)
DATA_piso_6:
	defb 055h,055h,055h,055h,00fh,0ffh,0ffh,0c1h,055h,050h,000h,015h,000h,003h,000h,001h	; a500  UUUU....UP......
	defb 001h,051h,055h,0d5h,00fh,0ffh,0ffh,0c0h,05dh,051h,050h,0c0h,00ch,000h,000h,0c1h	; a510  .QU.....]QP.....
	defb 05dh,051h,05dh,05dh,00fh,0ffh,0ffh,0c1h,05dh,051h,05dh,05dh,00ch,003h,000h,0c1h	; a520  ]Q]]....]Q]]....
	defb 05dh,051h,05dh,05dh,00ch,003h,000h,0c1h,05dh,051h,05dh,05dh,00fh,0ffh,0ffh,0c1h	; a530  ]Q]]....]Q]]....
	defb 05dh,051h,05dh,05dh,00fh,001h,003h,0c1h,05dh,051h,05ch,00ch,00fh,0c0h,00fh,0c1h	; a540  ]Q]]....]Q\.....
	defb 05dh,051h,055h,0d5h,03ch,0f0h,03ch,0f1h,05dh,051h,055h,0d5h,00ch,03ch,0f0h,0c1h	; a550  ]QU.<.<.]QU..<..
	defb 05dh,051h,041h,0d5h,00ch,00fh,0c0h,0c1h,05dh,051h,051h,0d5h,00ch,00fh,0c0h,0c1h	; a560  ]QA.....]QQ.....
	defb 05dh,051h,051h,0d5h,00ch,03dh,0f0h,0c1h,05ch,000h,001h,0d5h,00ch,0f0h,03ch,0c1h	; a570  ]QQ..=..\.....<.
	defb 055h,051h,055h,0d5h,00fh,0c0h,00fh,0c1h,055h,051h,055h,0d0h,00fh,000h,003h,0c1h	; a580  UQU.....UQU.....
	defb 055h,051h,055h,0c1h,0cch,000h,000h,0c1h,055h,051h,055h,055h,055h,055h,055h,055h	; a590  UQU.....UQUUUUUU
	defb 00dh,000h,026h,00ch,000h,031h,009h,000h,034h,009h,000h,06bh,00bh,000h,077h,004h	; a5a0  ..&..1..4..k..w.
	defb 000h,07dh,009h,000h,07eh,004h,001h,057h,009h,001h,089h,006h,002h,006h,00ah,002h	; a5b0  .}..~..W........
	defb 017h,006h,002h,026h,006h,002h,046h,004h,002h,057h,00fh,002h,066h,000h,000h,000h	; a5c0  ...&..F..W..f...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5f0  ................

; ----------------------------------------------------------------------
; DATOS piso_7: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xa600..0xa700  (256 bytes)
DATA_piso_7:
	defb 050h,000h,000h,001h,000h,000h,000h,001h,050h,000h,000h,001h,000h,000h,000h,001h	; a600  P.......P.......
	defb 050h,000h,000h,001h,0ffh,0ffh,0ffh,0fdh,050h,000h,000h,001h,0ffh,0ffh,0ffh,0fdh	; a610  P.......P.......
	defb 050h,000h,000h,001h,000h,00ch,000h,001h,05fh,0ffh,0ffh,0c4h,000h,00ch,000h,001h	; a620  P......._.......
	defb 050h,000h,000h,010h,0c0h,00ch,000h,001h,050h,000h,000h,040h,030h,00ch,015h,055h	; a630  P.......P..@0..U
	defb 050h,000h,001h,000h,00ch,00ch,010h,001h,050h,000h,004h,000h,003h,00ch,015h,055h	; a640  P.......P......U
	defb 051h,000h,010h,000h,000h,0cch,000h,001h,051h,000h,0c0h,000h,000h,03ch,000h,001h	; a650  Q.......Q....<..
	defb 051h,003h,000h,034h,055h,055h,070h,001h,051h,0fch,000h,034h,040h,000h,030h,001h	; a660  Q..4UUp.Q..4@.0.
	defb 051h,050h,00ch,034h,040h,000h,030h,001h,051h,050h,00ch,034h,040h,000h,030h,001h	; a670  QP.4@.0.QP.4@.0.
	defb 051h,050h,00ch,034h,040h,000h,030h,001h,051h,050h,00dh,055h,055h,055h,070h,001h	; a680  QP.4@.0.QP.UUUp.
	defb 051h,050h,00ch,000h,000h,000h,030h,001h,051h,055h,055h,055h,055h,055h,055h,055h	; a690  QP....0.QUUUUUUU
	defb 00ch,000h,02dh,004h,000h,032h,004h,000h,033h,007h,000h,03eh,004h,000h,084h,004h	; a6a0  ..-..2..3..>....
	defb 000h,0b5h,00bh,000h,0b8h,009h,000h,0efh,009h,001h,01ch,00bh,001h,04ch,009h,001h	; a6b0  .............L..
	defb 085h,009h,001h,0aah,004h,001h,0d5h,00ah,002h,03ch,004h,002h,051h,00fh,002h,062h	; a6c0  .........<..Q..b
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6f0  ................

; ----------------------------------------------------------------------
; DATOS piso_8: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xa700..0xa800  (256 bytes)
DATA_piso_8:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah	; a700  ............*...
	defb 0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah	; a710  ....*.......*...
	defb 0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah	; a720  ....*.......*...
	defb 0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah,000h,000h,000h,000h,000h,000h,000h,000h	; a730  ....*...........
	defb 0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah	; a740  ....*.......*...
	defb 0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah	; a750  ....*.......*...
	defb 0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah	; a760  ....*.......*...
	defb 0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah	; a770  ....*.......*...
	defb 0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah	; a780  ....*.......*...
	defb 0aah,0aah,0aah,0aah,02ah,0aah,0aah,0aah,055h,055h,055h,055h,015h,055h,055h,055h	; a790  ....*...UUUU.UUU
	defb 00dh,000h,007h,009h,000h,00ch,009h,000h,014h,00dh,000h,019h,009h,000h,0e5h,009h	; a7a0  ................
	defb 000h,0fbh,00ah,001h,0d0h,00fh,002h,070h,000h,000h,000h,000h,000h,000h,000h,000h	; a7b0  .......p........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7f0  ................

; ----------------------------------------------------------------------
; DATOS piso_9: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xa800..0xa900  (256 bytes)
DATA_piso_9:
	defb 040h,035h,055h,050h,055h,055h,050h,055h,040h,030h,004h,000h,010h,000h,000h,001h	; a800  @5UPUUPU@0......
	defb 040h,030h,004h,000h,010h,000h,000h,001h,040h,030h,005h,05ch,010h,057h,055h,055h	; a810  @0......@0.\.WUU
	defb 040h,030h,000h,01ch,010h,003h,000h,001h,040h,030h,000h,01ch,010h,003h,000h,001h	; a820  @0......@0......
	defb 043h,055h,070h,01ch,010h,003h,000h,001h,043h,040h,070h,015h,0d0h,003h,001h,075h	; a830  CUp.....C@p....u
	defb 043h,040h,070h,000h,0c0h,003h,000h,031h,043h,04ch,070h,000h,0c0h,003h,000h,031h	; a840  C@p....1CLp....1
	defb 043h,04ch,070h,000h,0c0h,005h,040h,031h,055h,04ch,057h,000h,0c0h,000h,003h,055h	; a850  CLp...@1ULW....U
	defb 000h,00ch,001h,0c0h,0c0h,000h,003h,000h,000h,00ch,000h,070h,0c0h,000h,003h,000h	; a860  ...........p....
	defb 000h,00ch,000h,01ch,0c0h,050h,057h,000h,055h,055h,057h,007h,0d0h,000h,003h,055h	; a870  .....PW.UUW....U
	defb 000h,000h,003h,001h,050h,000h,003h,000h,000h,000h,003h,000h,000h,000h,003h,000h	; a880  ....P...........
	defb 000h,000h,003h,000h,000h,000h,003h,000h,055h,045h,055h,055h,055h,055h,055h,055h	; a890  ........UEUUUUUU
	defb 008h,000h,035h,009h,000h,042h,009h,000h,04ch,00dh,000h,06fh,00bh,000h,0bch,009h	; a8a0  ..5..B..L..o....
	defb 001h,006h,009h,001h,074h,006h,001h,0d1h,00bh,002h,048h,00ah,002h,058h,00fh,002h	; a8b0  ....t.....H..X..
	defb 065h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8c0  e...............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8f0  ................

; ----------------------------------------------------------------------
; DATOS piso_10: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xa900..0xaa00  (256 bytes)
DATA_piso_10:
	defb 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,051h,055h,055h,055h,015h,055h	; a900  UUUUUUUUUUQUUU.U
	defb 054h,000h,000h,000h,000h,000h,000h,005h,054h,057h,055h,0d5h,055h,055h,055h,045h	; a910  T.......TWU.UUUE
	defb 040h,007h,055h,0d5h,055h,055h,055h,045h,045h,047h,015h,0c5h,000h,000h,001h,045h	; a920  @.U.UUUEEG.....E
	defb 045h,045h,0d5h,070h,0d5h,055h,05ch,005h,045h,045h,0c5h,055h,0c0h,000h,00dh,075h	; a930  EE.p.U\.EE.U...u
	defb 045h,045h,075h,055h,055h,055h,055h,075h,045h,045h,075h,055h,055h,055h,055h,075h	; a940  EEuUUUUuEEuUUUUu
	defb 001h,000h,070h,000h,000h,004h,000h,070h,055h,057h,055h,055h,041h,044h,000h,075h	; a950  ..p....pUWUUAD.u
	defb 055h,057h,055h,055h,041h,044h,000h,075h,055h,057h,000h,000h,041h,045h,0d4h,075h	; a960  UWUUAD.uUW..AE.u
	defb 050h,003h,035h,057h,045h,045h,0d4h,075h,051h,0d5h,070h,003h,044h,000h,0c5h,075h	; a970  P.5WEE.uQ.p.D..u
	defb 051h,0c0h,035h,057h,053h,055h,071h,075h,051h,055h,070h,003h,04dh,055h,05ch,075h	; a980  Q.5WSUquQUp.MU\u
	defb 050h,000h,055h,057h,074h,000h,007h,035h,055h,054h,055h,055h,055h,055h,055h,055h	; a990  P.UWt..5UTUUUUUU
	defb 00dh,000h,049h,007h,000h,055h,009h,000h,05dh,004h,000h,083h,009h,000h,0b4h,00dh	; a9a0  ..I..U..].......
	defb 000h,0f8h,00dh,001h,04eh,004h,001h,05ah,004h,001h,0a8h,009h,001h,0b2h,00dh,001h	; a9b0  ....N..Z........
	defb 0c5h,00ah,001h,0f5h,009h,002h,02bh,004h,002h,054h,004h,002h,055h,004h,002h,057h	; a9c0  ......+..T..U..W
	defb 004h,002h,058h,00fh,002h,067h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9d0  ..X..g..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9f0  ................

; ----------------------------------------------------------------------
; DATOS piso_11: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xaa00..0xab00  (256 bytes)
DATA_piso_11:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,040h	; aa00  ...............@
	defb 000h,03fh,0f4h,000h,000h,001h,0ffh,0c0h,000h,030h,00fh,000h,000h,00fh,000h,0c0h	; aa10  .?.......0......
	defb 000h,030h,003h,0c0h,000h,03ch,000h,0c0h,000h,030h,000h,0d0h,000h,070h,000h,0c0h	; aa20  .0...<...0...p..
	defb 000h,030h,000h,034h,001h,0c0h,000h,0c0h,000h,030h,000h,00dh,007h,000h,000h,0c0h	; aa30  .0.4.....0......
	defb 000h,0f0h,000h,003h,0fch,000h,000h,0f0h,000h,0f0h,000h,000h,000h,000h,000h,0f0h	; aa40  ................
	defb 000h,0f0h,000h,000h,000h,000h,000h,0f0h,000h,0f0h,000h,000h,000h,000h,000h,0f0h	; aa50  ................
	defb 000h,040h,000h,000h,000h,000h,000h,010h,000h,040h,0ffh,0ffh,0ffh,0ffh,0f0h,010h	; aa60  .@.......@......
	defb 000h,040h,000h,000h,0f0h,000h,000h,010h,000h,043h,0ffh,0ffh,0ffh,0ffh,0fch,010h	; aa70  .@.......C......
	defb 000h,0c0h,000h,000h,0f0h,000h,000h,030h,000h,0c0h,000h,000h,0f0h,000h,000h,030h	; aa80  .......0.......0
	defb 000h,0c0h,000h,000h,0f0h,000h,000h,030h,055h,055h,055h,055h,055h,055h,051h,055h	; aa90  .......0UUUUUUQU
	defb 009h,000h,005h,009h,000h,01ch,004h,000h,08eh,004h,000h,093h,004h,000h,0afh,004h	; aaa0  ................
	defb 000h,0b2h,004h,000h,0d0h,004h,000h,0d1h,009h,000h,0e4h,009h,000h,0fdh,00ah,001h	; aab0  ................
	defb 071h,004h,001h,090h,004h,001h,0a7h,004h,001h,0bah,004h,001h,0e6h,004h,001h,0fbh	; aac0  q...............
	defb 00bh,002h,00ah,00bh,002h,017h,00fh,002h,07ah,000h,000h,000h,000h,000h,000h,000h	; aad0  ........z.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aae0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aaf0  ................

; ----------------------------------------------------------------------
; DATOS piso_12: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xab00..0xac00  (256 bytes)
DATA_piso_12:
	defb 040h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,003h,030h,000h,000h,000h	; ab00  @.......@...0...
	defb 040h,000h,000h,00ch,00ch,000h,000h,000h,040h,000h,000h,030h,0c3h,000h,000h,000h	; ab10  @.......@..0....
	defb 040h,000h,000h,0cch,00ch,0c0h,000h,000h,040h,000h,000h,003h,030h,000h,000h,000h	; ab20  @.......@...0...
	defb 040h,000h,00ch,00ch,0cch,00ch,000h,000h,040h,000h,030h,030h,003h,003h,000h,000h	; ab30  @.......@.00....
	defb 040h,000h,0cch,0c0h,000h,0cch,0c0h,000h,040h,003h,003h,003h,030h,030h,030h,000h	; ab40  @.......@...000.
	defb 040h,00ch,00ch,0cch,00ch,0cch,00ch,000h,040h,030h,030h,030h,0c3h,003h,003h,000h	; ab50  @.......@000....
	defb 040h,0cch,0c0h,0cch,00ch,0c0h,0cch,0c0h,040h,003h,003h,003h,030h,030h,030h,000h	; ab60  @.......@...000.
	defb 04ch,00ch,0cch,00ch,0cch,00ch,0cch,00ch,070h,030h,030h,030h,003h,003h,003h,003h	; ab70  L.......p000....
	defb 070h,0c0h,0cch,0c0h,0c0h,0cch,0c0h,0c3h,073h,003h,003h,003h,030h,030h,030h,033h	; ab80  p.......s...0003
	defb 07ch,00ch,00ch,0cch,00ch,0cch,00ch,00fh,055h,055h,055h,055h,015h,055h,055h,055h	; ab90  |.......UUUU.UUU
	defb 009h,000h,010h,00bh,000h,050h,007h,000h,0abh,006h,000h,0b5h,009h,001h,010h,00bh	; aba0  .....P..........
	defb 001h,029h,00bh,001h,037h,009h,001h,0a3h,009h,001h,0bdh,00ah,002h,050h,00fh,002h	; abb0  .)..7........P..
	defb 070h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abc0  p...............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abe0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abf0  ................

; ----------------------------------------------------------------------
; DATOS piso_13: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xac00..0xad00  (256 bytes)
DATA_piso_13:
	defb 050h,000h,000h,000h,040h,001h,011h,011h,050h,050h,005h,000h,000h,001h,011h,011h	; ac00  P...@...PP......
	defb 050h,000h,034h,000h,000h,001h,011h,011h,050h,000h,0d0h,000h,005h,001h,000h,001h	; ac10  P.4.....P.......
	defb 050h,003h,040h,050h,000h,001h,044h,045h,050h,001h,000h,004h,000h,001h,044h,045h	; ac20  P.@P..DEP.....DE
	defb 055h,054h,000h,000h,000h,015h,044h,045h,050h,000h,000h,000h,000h,001h,044h,045h	; ac30  UT....DEP.....DE
	defb 050h,000h,000h,000h,000h,001h,044h,045h,050h,000h,000h,000h,000h,001h,064h,055h	; ac40  P.....DEP.....dU
	defb 055h,0d5h,075h,055h,055h,055h,054h,055h,07fh,0ffh,070h,000h,000h,000h,000h,001h	; ac50  U.uUUUTU..p.....
	defb 070h,003h,070h,00fh,0ffh,0f2h,0a8h,0a9h,070h,003h,073h,0fch,000h,032h,0aah,0a9h	; ac60  p.p.....p.s..2..
	defb 070h,003h,070h,00fh,0ffh,0f2h,0aah,0a9h,055h,055h,055h,00ch,000h,030h,0aah,0a9h	; ac70  p.p.....UUU..0..
	defb 06ah,0aah,0aah,00fh,0ffh,0f0h,02ah,0a1h,040h,000h,000h,00ch,000h,030h,00ah,081h	; ac80  j.....*.@....0..
	defb 040h,000h,000h,00fh,0ffh,0f0h,002h,001h,055h,055h,055h,055h,055h,055h,015h,055h	; ac90  @.......UUUUUU.U
	defb 009h,000h,00ah,009h,000h,00fh,006h,000h,0a4h,00bh,000h,0c9h,007h,000h,0dbh,009h	; aca0  ................
	defb 001h,019h,008h,001h,07bh,009h,001h,0a3h,00bh,001h,0a5h,00dh,002h,025h,00ah,002h	; acb0  ....{........%..
	defb 032h,00fh,002h,078h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acc0  2..x............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ace0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acf0  ................

; ----------------------------------------------------------------------
; DATOS piso_14: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xad00..0xae00  (256 bytes)
DATA_piso_14:
	defb 055h,055h,055h,055h,0d5h,055h,055h,055h,054h,000h,000h,000h,0c0h,000h,000h,005h	; ad00  UUUU.UUUT.......
	defb 057h,055h,057h,055h,055h,075h,055h,045h,057h,055h,003h,000h,000h,030h,015h,045h	; ad10  WUWUUuUEWU...0.E
	defb 057h,055h,0d5h,05dh,05dh,055h,0d5h,045h,057h,000h,0d4h,00ch,00ch,005h,0d5h,045h	; ad20  WU.]]U.EW......E
	defb 057h,055h,0d7h,055h,015h,075h,0c0h,005h,057h,055h,0c3h,050h,001h,070h,0d5h,055h	; ad30  WU.U.u..WU.P.p.U
	defb 057h,055h,0d7h,050h,001h,075h,0d5h,055h,003h,055h,0d7h,000h,000h,035h,0d5h,040h	; ad40  WU.P.u.U.U...5.@
	defb 055h,055h,0d7h,05ch,00dh,075h,0d5h,075h,055h,055h,0c3h,05ch,00dh,070h,0d5h,075h	; ad50  UU.\.u.uUU.\.p.u
	defb 054h,000h,0d7h,055h,0d5h,075h,0d5h,075h,054h,055h,0d7h,000h,0c0h,035h,0c0h,035h	; ad60  T..U.u.uTU...5.5
	defb 054h,055h,0d5h,05dh,05dh,055h,0d5h,075h,054h,055h,0c0h,00ch,00ch,000h,0d5h,075h	; ad70  TU.]]U.uTU.....u
	defb 054h,055h,057h,055h,055h,075h,055h,075h,054h,000h,003h,000h,000h,030h,000h,035h	; ad80  TUWUUuUuT....0.5
	defb 055h,055h,055h,055h,0d5h,055h,055h,055h,055h,055h,055h,055h,015h,055h,055h,055h	; ad90  UUUU.UUUUUUU.UUU
	defb 009h,000h,023h,00bh,000h,028h,00bh,000h,038h,009h,000h,03dh,006h,000h,0a5h,004h	; ada0  ..#..(..8..=....
	defb 000h,0b0h,004h,001h,02ch,004h,001h,034h,00ah,001h,06fh,004h,001h,070h,009h,001h	; adb0  ....,..4..o..p..
	defb 083h,006h,001h,0bbh,00bh,001h,0f4h,00ch,002h,024h,009h,002h,034h,00fh,002h,070h	; adc0  .........$..4..p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; add0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ade0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adf0  ................

; ----------------------------------------------------------------------
; DATOS piso_15: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xae00..0xaf00  (256 bytes)
DATA_piso_15:
	defb 040h,000h,000h,000h,000h,000h,000h,001h,070h,003h,040h,003h,040h,003h,040h,005h	; ae00  @.......p.@.@.@.
	defb 04ch,003h,010h,003h,010h,003h,010h,00dh,043h,003h,004h,003h,004h,003h,00ch,00dh	; ae10  L.......C.......
	defb 040h,0c3h,001h,003h,003h,003h,003h,00dh,040h,033h,000h,0c3h,000h,0c3h,000h,0cdh	; ae20  @.......@3......
	defb 040h,00fh,000h,03fh,000h,03fh,000h,03dh,040h,000h,000h,000h,000h,000h,000h,00dh	; ae30  @..?.?.=@.......
	defb 040h,000h,00ch,000h,003h,000h,000h,00dh,040h,000h,000h,000h,000h,000h,000h,00dh	; ae40  @.......@.......
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,075h,055h,055h,055h,055h,055h,055h,05dh	; ae50  ........uUUUUUU]
	defb 074h,000h,000h,000h,000h,000h,000h,001h,074h,000h,000h,000h,000h,000h,000h,005h	; ae60  t.......t.......
	defb 074h,000h,003h,055h,055h,040h,000h,005h,074h,000h,003h,050h,000h,055h,055h,075h	; ae70  t..UU@..t..P.UUu
	defb 077h,055h,057h,050h,000h,000h,000h,035h,077h,000h,003h,050h,000h,000h,000h,035h	; ae80  wUWP...5w..P...5
	defb 073h,064h,067h,050h,003h,047h,000h,035h,055h,055h,055h,055h,055h,045h,055h,055h	; ae90  sdgP.G.5UUUUUEUU
	defb 00ah,000h,001h,004h,000h,002h,004h,000h,009h,004h,000h,011h,004h,000h,019h,009h	; aea0  ................
	defb 000h,01eh,004h,000h,023h,004h,000h,02ah,004h,000h,032h,004h,000h,044h,004h,000h	; aeb0  ....#..*..2..D..
	defb 04bh,004h,000h,065h,00bh,000h,0b6h,00bh,000h,0bdh,009h,000h,0e7h,007h,000h,0eeh	; aec0  K..e............
	defb 009h,000h,0f6h,004h,001h,091h,005h,001h,0bdh,00bh,001h,0d6h,004h,002h,02fh,009h	; aed0  ............../.
	defb 002h,047h,00fh,002h,075h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aee0  .G..u...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aef0  ................

; ----------------------------------------------------------------------
; DATOS piso_16: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xaf00..0xb000  (256 bytes)
DATA_piso_16:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; af00  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; af10  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; af20  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; af30  ................
	defb 0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; af40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; af50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; af60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; af70  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0aah,0aah,0aah,0aah,0aah,0aah,0aah,0aah	; af80  ................
	defb 000h,000h,080h,000h,000h,000h,080h,000h,055h,055h,055h,055h,015h,055h,055h,055h	; af90  ........UUUU.UUU
	defb 009h,000h,004h,009h,000h,01ch,009h,000h,0cch,009h,000h,0d4h,00ch,002h,045h,00ah	; afa0  ..............E.
	defb 002h,05bh,00fh,002h,070h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afb0  .[..p...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afc0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afe0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aff0  ................

; ----------------------------------------------------------------------
; DATOS piso_17: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xb000..0xb100  (256 bytes)
DATA_piso_17:
	defb 000h,000h,000h,000h,051h,045h,000h,000h,000h,000h,000h,001h,055h,055h,040h,000h	; b000  ....QE......UU@.
	defb 000h,000h,000h,005h,055h,055h,050h,000h,000h,000h,000h,015h,055h,055h,054h,000h	; b010  ....UUP.....UUT.
	defb 000h,000h,000h,055h,005h,055h,055h,000h,003h,0c0h,00dh,055h,005h,055h,055h,040h	; b020  ...U.UU....U.UU@
	defb 00fh,0f0h,00dh,055h,075h,055h,055h,050h,00fh,0fch,00dh,055h,075h,055h,055h,050h	; b030  ...UuUUP...UuUUP
	defb 00ch,00fh,0fch,03ch,03ch,000h,055h,050h,00ch,00fh,0dfh,0c3h,0c0h,000h,055h,050h	; b040  ...<<.UP......UP
	defb 00fh,0fch,000h,055h,057h,055h,055h,040h,00fh,0f0h,000h,005h,057h,055h,057h,000h	; b050  ...UWUU@....WUW.
	defb 003h,0c0h,000h,003h,0ffh,0ffh,0ffh,000h,000h,000h,00ah,003h,0ffh,0ffh,0ffh,000h	; b060  ................
	defb 000h,000h,002h,0bfh,0f0h,003h,0fch,000h,000h,000h,000h,0afh,0c0h,000h,0f0h,000h	; b070  ................
	defb 000h,000h,000h,02bh,000h,000h,0f0h,000h,000h,000h,000h,00ah,000h,035h,055h,070h	; b080  ...+.........5Up
	defb 000h,000h,000h,002h,080h,035h,055h,070h,055h,055h,055h,055h,054h,055h,055h,055h	; b090  .....5UpUUUUTUUU
	defb 005h,000h,012h,005h,000h,015h,005h,000h,05ah,005h,000h,07bh,009h,000h,09dh,009h	; b0a0  ........Z..{....
	defb 000h,0b0h,00ch,000h,0b1h,009h,001h,004h,00bh,001h,024h,008h,001h,037h,009h,001h	; b0b0  ..........$..7..
	defb 089h,00ah,002h,04bh,00bh,002h,052h,00fh,002h,073h,000h,000h,000h,000h,000h,000h	; b0c0  ...K..R..s......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0f0  ................

; ----------------------------------------------------------------------
; DATOS piso_18: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xb100..0xb200  (256 bytes)
DATA_piso_18:
	defb 055h,055h,055h,055h,055h,055h,055h,055h,054h,000h,000h,000h,000h,000h,000h,005h	; b100  UUUUUUUUT.......
	defb 057h,057h,0d0h,000h,000h,001h,0f5h,075h,057h,054h,0c5h,054h,005h,054h,0c5h,075h	; b110  WW.....uWT.T.T.u
	defb 057h,055h,0c1h,055h,0d5h,050h,0d5h,075h,057h,055h,0dch,055h,0d5h,04dh,0d5h,075h	; b120  WU.U.P.uWU.U.M.u
	defb 057h,055h,0d7h,015h,0d5h,035h,0d5h,075h,057h,055h,0d5h,0c5h,0d4h,0d5h,0d5h,075h	; b130  WU...5.uWU.....u
	defb 057h,055h,0d5h,071h,0d3h,055h,0d5h,075h,057h,055h,0d5h,05ch,0cdh,055h,0d5h,075h	; b140  WU.q.U.uWU.\.U.u
	defb 057h,055h,0d5h,04dh,0dch,055h,0d5h,075h,057h,055h,0d5h,035h,0d7h,015h,0d5h,075h	; b150  WU.M.U.uWU.5...u
	defb 057h,055h,0d4h,0d5h,0d5h,0c5h,0d5h,075h,057h,055h,0d3h,055h,0d5h,071h,0d5h,075h	; b160  WU.....uWU.U.q.u
	defb 057h,055h,0cdh,050h,001h,05ch,0d5h,075h,057h,055h,0f5h,015h,055h,017h,0d5h,075h	; b170  WU.P.\.uWU..U..u
	defb 057h,055h,014h,000h,000h,005h,015h,075h,057h,055h,057h,055h,055h,075h,055h,075h	; b180  WU.....uWUWUUuUu
	defb 057h,000h,003h,000h,000h,030h,000h,035h,055h,055h,055h,055h,015h,055h,055h,055h	; b190  W....0.5UUUU.UUU
	defb 00dh,000h,028h,009h,000h,030h,00dh,000h,038h,00dh,000h,050h,006h,000h,089h,006h	; b1a0  ..(..0..8..P....
	defb 000h,097h,009h,001h,0d0h,009h,002h,008h,009h,002h,018h,00ah,002h,04dh,00dh,002h	; b1b0  .............M..
	defb 053h,00fh,002h,070h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1c0  S..p............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1f0  ................

; ----------------------------------------------------------------------
; DATOS piso_19: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xb200..0xb300  (256 bytes)
DATA_piso_19:
	defb 055h,055h,055h,055h,055h,055h,055h,055h,055h,055h,000h,015h,07ch,015h,058h,001h	; b200  UUUUUUUUUU..|.X.
	defb 055h,055h,0fdh,0d5h,07ch,015h,05dh,05dh,055h,055h,001h,0d5h,07ch,015h,05dh,05dh	; b210  UU..|.]]UU..|.]]
	defb 040h,026h,0fdh,0d5h,07ch,015h,05ch,05dh,040h,019h,001h,0d5h,07ch,015h,050h,05dh	; b220  @&..|.\]@...|.P]
	defb 040h,026h,0fdh,0e0h,035h,055h,055h,05dh,055h,055h,055h,051h,070h,000h,000h,00dh	; b230  @&..5UU]UUUQp...
	defb 055h,055h,055h,055h,075h,055h,055h,055h,055h,055h,055h,055h,075h,055h,055h,055h	; b240  UUUUuUUUUUUUuUUU
	defb 050h,000h,000h,000h,030h,000h,000h,001h,055h,055h,055h,0d5h,055h,075h,055h,055h	; b250  P...0...UUU.UuUU
	defb 055h,055h,055h,0d5h,055h,075h,055h,055h,050h,000h,00ch,0d5h,054h,020h,000h,001h	; b260  UUU.UuUUP...T ..
	defb 050h,000h,00ch,0d5h,054h,020h,00fh,0fdh,05fh,0ffh,0fch,0d5h,054h,020h,00ch,001h	; b270  P...T .._...T ..
	defb 055h,055h,05ch,015h,054h,030h,00dh,055h,055h,055h,05ch,015h,054h,030h,00ch,001h	; b280  UU\.T0.UUU\.T0..
	defb 055h,045h,05ch,015h,054h,030h,00ch,001h,055h,055h,055h,055h,055h,055h,055h,015h	; b290  UE\.T0..UUUUUUU.
	defb 004h,000h,028h,004h,000h,029h,004h,000h,02ah,004h,000h,053h,004h,000h,073h,004h	; b2a0  ..(..)..*..S..s.
	defb 000h,093h,004h,000h,0b3h,009h,000h,0bbh,009h,000h,0c2h,005h,000h,0f4h,004h,001h	; b2b0  ................
	defb 045h,004h,001h,046h,004h,001h,047h,004h,001h,0fbh,004h,001h,0fch,004h,001h,0fdh	; b2c0  E..F..G.........
	defb 009h,002h,045h,004h,002h,04bh,004h,002h,04ch,00ah,002h,058h,009h,002h,05dh,00fh	; b2d0  ..E..K..L..X..].
	defb 002h,07ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2e0  .|..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2f0  ................

; ----------------------------------------------------------------------
; DATOS piso_20: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xb300..0xb400  (256 bytes)
DATA_piso_20:
	defb 07fh,030h,033h,003h,030h,033h,003h,03fh,055h,01fh,0d1h,0fdh,01fh,0d1h,0fdh,015h	; b300  .03.03.?U.......
	defb 055h,015h,051h,055h,015h,051h,055h,015h,042h,020h,022h,002h,020h,022h,002h,020h	; b310  U.QU.QU.B ". ". 
	defb 045h,054h,055h,045h,054h,055h,045h,054h,045h,054h,055h,045h,054h,055h,045h,054h	; b320  ETUETUETETUETUET
	defb 040h,008h,080h,088h,008h,080h,088h,000h,055h,015h,051h,055h,015h,051h,055h,015h	; b330  @.......U.QU.QU.
	defb 055h,015h,051h,055h,015h,051h,055h,015h,042h,020h,022h,002h,020h,022h,002h,020h	; b340  U.QU.QU.B ". ". 
	defb 045h,054h,055h,045h,054h,055h,045h,054h,045h,054h,055h,045h,054h,055h,045h,054h	; b350  ETUETUETETUETUET
	defb 040h,008h,080h,088h,008h,080h,088h,000h,055h,015h,051h,055h,015h,051h,055h,015h	; b360  @.......U.QU.QU.
	defb 055h,015h,051h,055h,015h,051h,055h,015h,042h,020h,022h,002h,020h,022h,002h,020h	; b370  U.QU.QU.B ". ". 
	defb 045h,054h,055h,045h,054h,055h,045h,054h,045h,054h,055h,045h,054h,055h,045h,054h	; b380  ETUETUETETUETUET
	defb 040h,008h,080h,088h,008h,080h,088h,000h,055h,055h,055h,055h,015h,055h,055h,055h	; b390  @.......UUUU.UUU
	defb 004h,000h,007h,004h,000h,00dh,004h,000h,013h,004h,000h,019h,009h,000h,024h,007h	; b3a0  ..............$.
	defb 000h,03ch,00ah,000h,050h,00ch,000h,064h,00ch,000h,07ch,006h,000h,087h,006h,000h	; b3b0  .<..P..d..|.....
	defb 08dh,006h,000h,093h,006h,000h,099h,006h,000h,0e4h,006h,000h,0eah,006h,000h,0f0h	; b3c0  ................
	defb 006h,000h,0f6h,009h,000h,0fch,006h,001h,047h,009h,001h,04dh,006h,001h,053h,006h	; b3d0  ........G..M..S.
	defb 001h,059h,00ch,001h,0eeh,006h,002h,007h,006h,002h,00dh,006h,002h,013h,009h,002h	; b3e0  .Y..............
	defb 019h,00fh,002h,070h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3f0  ...p............

; ----------------------------------------------------------------------
; DATOS piso_21: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xb400..0xb500  (256 bytes)
DATA_piso_21:
	defb 055h,000h,000h,000h,000h,000h,000h,001h,055h,001h,056h,0a5h,099h,096h,059h,071h	; b400  U.......U.V...Yq
	defb 040h,000h,000h,000h,000h,000h,000h,031h,040h,000h,000h,000h,000h,000h,000h,031h	; b410  @......1@......1
	defb 040h,000h,000h,000h,000h,000h,000h,031h,043h,0f3h,0f0h,000h,000h,00fh,0cfh,0f1h	; b420  @......1C.......
	defb 04dh,059h,055h,055h,051h,055h,065h,071h,04ch,000h,000h,000h,000h,000h,000h,031h	; b430  MYUUQUeqL......1
	defb 04dh,055h,075h,055h,055h,057h,055h,071h,04ch,000h,000h,000h,000h,000h,000h,031h	; b440  MUuUUWUqL......1
	defb 04dh,055h,056h,051h,056h,055h,055h,071h,04ch,000h,000h,000h,000h,000h,000h,031h	; b450  MUVQVUUqL......1
	defb 04ch,000h,000h,000h,000h,000h,000h,031h,04ch,000h,030h,000h,000h,003h,000h,031h	; b460  L......1L.0....1
	defb 04ch,000h,030h,000h,000h,003h,000h,031h,04dh,055h,055h,055h,055h,055h,055h,071h	; b470  L.0....1MUUUUUUq
	defb 04ch,000h,000h,000h,000h,000h,000h,031h,04ch,000h,000h,000h,000h,000h,000h,031h	; b480  L......1L......1
	defb 04fh,0ffh,0ffh,000h,000h,003h,000h,031h,055h,055h,055h,015h,055h,055h,055h,055h	; b490  O......1UUU.UUUU
	defb 009h,000h,008h,009h,000h,0d2h,00ch,000h,0e7h,006h,001h,021h,006h,001h,03eh,009h	; b4a0  ...........!..>.
	defb 001h,04eh,00ch,001h,064h,00ch,001h,0a3h,00bh,001h,0bch,00ah,001h,0d4h,009h,002h	; b4b0  .N..d...........
	defb 027h,00fh,002h,06ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4c0  '..l............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4f0  ................

; ----------------------------------------------------------------------
; DATOS piso_22: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xb500..0xb600  (256 bytes)
DATA_piso_22:
	defb 03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh	; b500  ????????????????
	defb 03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh	; b510  ????????????????
	defb 03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh	; b520  ????????????????
	defb 033h,033h,033h,031h,013h,033h,033h,033h,0f3h,0f3h,0f3h,0f1h,0d3h,0f3h,0f3h,0f3h	; b530  3331.333........
	defb 0f3h,0f3h,0f3h,0f1h,0d3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f1h,0d3h,0f3h,0f3h,0f3h	; b540  ................
	defb 0f3h,0f3h,0f3h,0f1h,0d3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f3h,0f1h,0d3h,0f3h,0f3h,0f3h	; b550  ................
	defb 033h,011h,033h,033h,033h,033h,011h,033h,03fh,01dh,03fh,03fh,03fh,03fh,01dh,03fh	; b560  3.3333.3?.????.?
	defb 03fh,01dh,03fh,03fh,03fh,03fh,01dh,03fh,03fh,01dh,03fh,03fh,03fh,03fh,01dh,03fh	; b570  ?.????.??.????.?
	defb 03fh,01dh,03fh,03fh,03fh,03fh,01dh,03fh,03fh,01dh,03fh,03fh,03fh,03fh,01dh,03fh	; b580  ?.????.??.????.?
	defb 0ffh,0ffh,0f7h,0ffh,0ffh,0f7h,0ffh,0ffh,055h,055h,055h,055h,055h,055h,015h,055h	; b590  ........UUUUUU.U
	defb 009h,000h,010h,00bh,000h,090h,009h,000h,0c6h,009h,000h,0dah,00ah,001h,016h,00bh	; b5a0  ................
	defb 001h,046h,00bh,001h,05ah,009h,001h,08ch,00ch,002h,00ch,00fh,002h,078h,000h,000h	; b5b0  .F..Z........x..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5f0  ................

; ----------------------------------------------------------------------
; DATOS piso_23: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xb600..0xb700  (256 bytes)
DATA_piso_23:
	defb 05dh,055h,054h,015h,015h,005h,055h,05dh,05ch,000h,000h,000h,000h,000h,000h,00dh	; b600  ]UT...U]\.......
	defb 05dh,055h,040h,000h,000h,000h,055h,05dh,05eh,000h,040h,000h,000h,000h,040h,01dh	; b610  ]U@...U]^.@...@.
	defb 05dh,0d7h,040h,000h,000h,000h,075h,0ddh,05dh,0d7h,040h,000h,000h,000h,075h,0ddh	; b620  ].@...u.].@...u.
	defb 05dh,0d7h,045h,055h,055h,054h,075h,0ddh,05dh,0d7h,045h,055h,055h,054h,075h,0ddh	; b630  ].EUUTu.].EUUTu.
	defb 05dh,0d3h,040h,000h,000h,000h,071h,0ddh,05dh,0ddh,040h,000h,000h,000h,05dh,0ddh	; b640  ].@...q.].@...].
	defb 05dh,01dh,000h,000h,000h,000h,01dh,0ddh,05eh,01dh,000h,000h,000h,000h,01dh,0ddh	; b650  ].......^.......
	defb 05dh,05dh,000h,000h,000h,000h,01dh,0ddh,05eh,00dh,000h,005h,054h,000h,012h,0cdh	; b660  ]]......^...T...
	defb 05dh,055h,000h,055h,055h,040h,015h,05dh,05ch,000h,000h,05fh,0fdh,040h,000h,00dh	; b670  ]U.UU@.]\.._.@..
	defb 05ch,000h,000h,050h,001h,040h,000h,00dh,05ch,000h,000h,050h,001h,040h,000h,00dh	; b680  \..P.@..\..P.@..
	defb 05ch,000h,000h,05fh,0fdh,040h,000h,00dh,055h,055h,055h,055h,015h,055h,055h,055h	; b690  \.._.@..UUUU.UUU
	defb 009h,000h,030h,00bh,000h,070h,004h,001h,04eh,004h,001h,050h,004h,001h,052h,009h	; b6a0  ..0..p..N..P..R.
	defb 001h,064h,004h,001h,06fh,004h,001h,071h,004h,001h,08eh,00ah,001h,090h,004h,001h	; b6b0  .d..o..q........
	defb 092h,009h,001h,0bah,00bh,002h,027h,009h,002h,030h,00bh,002h,039h,00fh,002h,070h	; b6c0  ......'..0..9..p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6f0  ................

; ----------------------------------------------------------------------
; DATOS piso_24: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xb700..0xb800  (256 bytes)
DATA_piso_24:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,057h,055h,055h,055h,055h,057h,055h,055h	; b700  ........WUUUUWUU
	defb 003h,000h,000h,000h,000h,003h,000h,000h,055h,055h,057h,055h,0d5h,055h,075h,075h	; b710  ........UUWU.Uuu
	defb 054h,000h,003h,000h,0c0h,000h,030h,035h,055h,05dh,055h,055h,055h,0d5h,055h,055h	; b720  T.....05U]UUU.UU
	defb 000h,00ch,000h,000h,000h,0c0h,000h,000h,055h,055h,055h,075h,055h,0d5h,055h,055h	; b730  ........UUUuU.UU
	defb 054h,000h,000h,030h,000h,0c0h,000h,005h,057h,055h,075h,055h,0d5h,057h,055h,055h	; b740  T..0....WUuU.WUU
	defb 003h,000h,030h,000h,0c0h,003h,000h,000h,055h,055h,075h,055h,055h,055h,05dh,055h	; b750  ..0.....UUuUUU]U
	defb 054h,000h,030h,000h,000h,000h,00ch,005h,055h,055h,075h,055h,057h,055h,05dh,055h	; b760  T.0.....UUuUWU]U
	defb 000h,000h,030h,000h,003h,000h,00ch,000h,055h,055h,055h,05dh,055h,055h,055h,075h	; b770  ..0.....UUU]UUUu
	defb 054h,000h,000h,00ch,000h,000h,000h,035h,055h,05dh,055h,055h,055h,0d5h,055h,055h	; b780  T......5U]UUU.UU
	defb 000h,00ch,000h,000h,000h,0c0h,000h,000h,055h,055h,055h,055h,055h,055h,045h,055h	; b790  ........UUUUUUEU
	defb 00ah,000h,010h,00bh,000h,08eh,006h,000h,0c2h,009h,000h,0cfh,00dh,000h,0d8h,004h	; b7a0  ................
	defb 000h,0deh,009h,001h,01dh,009h,001h,083h,004h,001h,0c2h,006h,001h,0deh,00dh,002h	; b7b0  ................
	defb 00ch,009h,002h,04eh,00bh,002h,051h,00fh,002h,079h,000h,000h,000h,000h,000h,000h	; b7c0  ...N..Q..y......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7f0  ................

; ----------------------------------------------------------------------
; DATOS piso_25: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xb800..0xb900  (256 bytes)
DATA_piso_25:
	defb 054h,001h,040h,000h,000h,000h,050h,005h,054h,000h,040h,001h,010h,000h,054h,015h	; b800  T.@...P.T.@...T.
	defb 055h,054h,041h,055h,0d5h,050h,040h,005h,054h,000h,040h,000h,040h,000h,040h,005h	; b810  UTAU.P@.T.@.@.@.
	defb 054h,000h,040h,000h,040h,000h,040h,005h,054h,000h,040h,010h,041h,000h,040h,005h	; b820  T.@.@.@.T.@.A.@.
	defb 054h,000h,040h,010h,041h,000h,045h,045h,054h,015h,040h,010h,041h,000h,040h,005h	; b830  T.@.A.EET.@.A.@.
	defb 054h,000h,041h,054h,045h,050h,040h,005h,054h,000h,040h,000h,040h,000h,040h,005h	; b840  T.ATEP@.T.@.@.@.
	defb 054h,000h,040h,000h,040h,000h,040h,005h,054h,000h,040h,000h,040h,000h,055h,005h	; b850  T.@.@.@.T.@.@.U.
	defb 055h,050h,040h,000h,040h,000h,040h,005h,054h,000h,040h,000h,040h,000h,040h,005h	; b860  UP@.@.@.T.@.@.@.
	defb 054h,000h,040h,000h,040h,000h,040h,005h,054h,000h,041h,055h,055h,050h,055h,045h	; b870  T.@.@.@.T.AUUPUE
	defb 054h,055h,040h,000h,000h,000h,000h,045h,054h,000h,000h,000h,000h,000h,000h,045h	; b880  TU@....ET......E
	defb 054h,000h,000h,001h,010h,000h,000h,005h,055h,055h,055h,055h,015h,055h,055h,055h	; b890  T.......UUUU.UUU
	defb 00ch,000h,010h,009h,000h,03bh,009h,000h,063h,009h,001h,00fh,009h,001h,011h,005h	; b8a0  .....;..c.......
	defb 001h,072h,005h,001h,08ch,005h,001h,0ach,005h,001h,0b4h,005h,001h,0cch,005h,001h	; b8b0  .r..............
	defb 0d4h,005h,001h,0e4h,008h,002h,010h,00ah,002h,050h,00fh,002h,070h,000h,000h,000h	; b8c0  .........P..p...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8f0  ................

; ----------------------------------------------------------------------
; DATOS piso_26: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xb900..0xba00  (256 bytes)
DATA_piso_26:
	defb 055h,055h,055h,055h,015h,055h,055h,055h,055h,055h,000h,015h,0d5h,000h,015h,055h	; b900  UUUU.UUUUU.....U
	defb 055h,055h,000h,015h,0d5h,000h,015h,055h,050h,000h,000h,000h,000h,000h,000h,001h	; b910  UU.....UP.......
	defb 055h,055h,0c0h,0d5h,0d5h,0c0h,0d5h,055h,055h,055h,0e2h,0d5h,0d5h,0e2h,0d5h,055h	; b920  UU.....UUU.....U
	defb 055h,055h,05dh,055h,0d5h,05dh,055h,055h,055h,055h,05dh,05fh,0fdh,05dh,055h,055h	; b930  UU]U.]UUUU]_.]UU
	defb 055h,055h,05dh,05ch,00dh,05dh,055h,055h,055h,055h,050h,000h,000h,001h,055h,055h	; b940  UU]\.]UUUUP...UU
	defb 055h,055h,05dh,05ch,00dh,05dh,055h,055h,055h,055h,05dh,05ch,00dh,05dh,055h,055h	; b950  UU]\.]UUUU]\.]UU
	defb 055h,055h,05dh,055h,0d5h,05dh,055h,055h,055h,055h,000h,015h,0d5h,000h,015h,055h	; b960  UU]U.]UUUU.....U
	defb 055h,055h,000h,015h,0d5h,000h,015h,055h,050h,000h,000h,000h,000h,000h,000h,001h	; b970  UU.....UP.......
	defb 055h,055h,0c0h,0d5h,0d5h,0c0h,0d5h,055h,055h,055h,0e2h,0d5h,0d5h,0e2h,0d5h,055h	; b980  UU.....UUU.....U
	defb 055h,055h,055h,055h,0d5h,055h,055h,055h,055h,055h,055h,055h,015h,055h,055h,055h	; b990  UUUU.UUUUUUU.UUU
	defb 006h,000h,010h,009h,000h,063h,00dh,000h,06ah,00dh,000h,076h,009h,000h,07dh,00ah	; b9a0  .....c..j..v..}.
	defb 001h,030h,009h,001h,0e3h,00dh,001h,0eah,00dh,001h,0f6h,009h,001h,0fdh,00fh,002h	; b9b0  .0..............
	defb 070h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9c0  p...............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9f0  ................

; ----------------------------------------------------------------------
; DATOS piso_27: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xba00..0xbb00  (256 bytes)
DATA_piso_27:
	defb 051h,0dfh,0ddh,0fdh,0dfh,0ddh,0fdh,0d1h,051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h	; ba00  Q.......Q.......
	defb 051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h,051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h	; ba10  Q.......Q.......
	defb 051h,0c0h,00ch,000h,0c0h,00ch,000h,0d1h,051h,0dfh,0ddh,0fdh,0dfh,0ddh,0fdh,0d1h	; ba20  Q.......Q.......
	defb 051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h,051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h	; ba30  Q.......Q.......
	defb 051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h,051h,0c0h,00ch,000h,0c0h,00ch,000h,0d1h	; ba40  Q.......Q.......
	defb 051h,0dfh,0ddh,0fdh,0dfh,0ddh,0fdh,0d1h,051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h	; ba50  Q.......Q.......
	defb 051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h,051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h	; ba60  Q.......Q.......
	defb 051h,0c0h,00ch,000h,0c0h,00ch,000h,0d1h,051h,0dfh,0ddh,0fdh,0dfh,0ddh,0fdh,0d1h	; ba70  Q.......Q.......
	defb 051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h,051h,0d0h,01dh,001h,0d0h,01dh,001h,0d1h	; ba80  Q.......Q.......
	defb 052h,0c0h,00ch,000h,0c0h,00ch,000h,0e1h,055h,055h,055h,055h,055h,055h,055h,051h	; ba90  R.......UUUUUUUQ
	defb 007h,000h,02dh,009h,000h,054h,009h,000h,08bh,00ch,000h,094h,00bh,000h,099h,009h	; baa0  ..-..T..........
	defb 001h,03bh,009h,001h,066h,00bh,002h,027h,00ah,002h,033h,00fh,002h,07eh,000h,000h	; bab0  .;..f..'..3..~..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bac0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bad0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bae0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; baf0  ................

; ----------------------------------------------------------------------
; DATOS piso_28: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xbb00..0xbc00  (256 bytes)
DATA_piso_28:
	defb 050h,000h,000h,000h,000h,000h,000h,001h,050h,000h,000h,014h,000h,000h,000h,001h	; bb00  P.......P.......
	defb 050h,000h,000h,000h,000h,000h,005h,041h,050h,000h,000h,000h,000h,000h,000h,001h	; bb10  P......AP.......
	defb 050h,054h,000h,000h,005h,040h,000h,001h,050h,000h,000h,000h,000h,000h,000h,001h	; bb20  PT...@..P.......
	defb 050h,000h,000h,000h,000h,000h,001h,051h,050h,000h,001h,000h,000h,000h,000h,001h	; bb30  P......QP.......
	defb 050h,000h,015h,000h,000h,000h,000h,001h,050h,000h,000h,000h,000h,015h,000h,001h	; bb40  P.......P.......
	defb 050h,000h,000h,000h,000h,000h,000h,001h,050h,000h,000h,000h,000h,000h,000h,001h	; bb50  P.......P.......
	defb 050h,000h,000h,000h,000h,000h,000h,001h,050h,000h,000h,00eh,0aah,0aah,0aah,0a1h	; bb60  P.......P.......
	defb 050h,000h,000h,00ch,000h,000h,000h,001h,053h,0aah,0aah,0a8h,000h,000h,000h,001h	; bb70  P.......S.......
	defb 053h,000h,000h,000h,000h,000h,000h,001h,053h,000h,000h,000h,000h,000h,000h,001h	; bb80  S.......S.......
	defb 053h,000h,000h,000h,000h,000h,000h,001h,055h,054h,055h,055h,055h,055h,055h,055h	; bb90  S.......UTUUUUUU
	defb 009h,000h,00eh,009h,000h,01eh,00ch,000h,02ah,00dh,000h,0f6h,009h,001h,004h,008h	; bba0  ........*.......
	defb 001h,06ah,009h,001h,099h,00bh,002h,049h,00ah,002h,059h,00fh,002h,067h,000h,000h	; bbb0  .j.....I..Y..g..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbc0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbe0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbf0  ................

; ----------------------------------------------------------------------
; DATOS piso_29: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xbc00..0xbd00  (256 bytes)
DATA_piso_29:
	defb 05dh,054h,014h,014h,014h,011h,005h,055h,05ch,000h,000h,000h,000h,000h,000h,001h	; bc00  ]T.....U\.......
	defb 05ch,000h,000h,000h,000h,000h,000h,001h,05ch,000h,000h,000h,000h,000h,000h,001h	; bc10  \.......\.......
	defb 05ch,000h,000h,000h,030h,000h,000h,001h,055h,055h,055h,055h,055h,055h,055h,05dh	; bc20  \...0...UUUUUUU]
	defb 050h,000h,000h,000h,000h,000h,000h,00dh,050h,000h,000h,000h,000h,000h,000h,00dh	; bc30  P.......P.......
	defb 050h,000h,000h,000h,000h,000h,000h,00dh,050h,000h,000h,000h,000h,000h,000h,00dh	; bc40  P.......P.......
	defb 05dh,055h,055h,055h,055h,055h,055h,055h,05ch,000h,000h,000h,000h,000h,000h,001h	; bc50  ]UUUUUUU\.......
	defb 05ch,000h,000h,000h,000h,000h,000h,001h,05ch,000h,000h,000h,000h,000h,000h,001h	; bc60  \.......\.......
	defb 055h,055h,055h,0c0h,000h,000h,000h,001h,050h,000h,001h,055h,055h,055h,055h,05dh	; bc70  UUU.....P..UUUU]
	defb 050h,000h,000h,000h,000h,000h,000h,00dh,050h,000h,000h,000h,000h,000h,000h,00dh	; bc80  P.......P.......
	defb 050h,000h,000h,000h,000h,000h,000h,00dh,055h,055h,055h,055h,055h,055h,055h,045h	; bc90  P.......UUUUUUUE
	defb 005h,000h,00ch,005h,000h,00fh,009h,000h,016h,009h,000h,050h,005h,000h,08bh,00bh	; bca0  ...........P....
	defb 000h,08fh,00bh,000h,093h,005h,000h,097h,009h,000h,0cfh,006h,001h,029h,00bh,001h	; bcb0  .............)..
	defb 02fh,006h,001h,035h,005h,001h,077h,005h,001h,093h,009h,001h,0b5h,005h,001h,0d1h	; bcc0  /..5..w.........
	defb 005h,001h,0d9h,00ah,002h,044h,005h,002h,048h,00ch,002h,053h,005h,002h,056h,00fh	; bcd0  .....D..H..S..V.
	defb 002h,07dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bce0  .}..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcf0  ................

; ----------------------------------------------------------------------
; DATOS piso_30: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xbd00..0xbe00  (256 bytes)
DATA_piso_30:
	defb 055h,000h,000h,020h,002h,000h,000h,015h,055h,003h,0eah,0aah,0aah,0aah,000h,015h	; bd00  U.. ....U.......
	defb 055h,003h,0ffh,0efh,0feh,0ffh,0f0h,015h,055h,003h,0d5h,055h,055h,055h,0f0h,015h	; bd10  U.......U..UUU..
	defb 055h,000h,010h,020h,002h,002h,0f0h,015h,055h,000h,01fh,0efh,0feh,0feh,0f0h,015h	; bd20  U.. ....U.......
	defb 055h,000h,015h,055h,055h,055h,0f0h,015h,055h,000h,000h,000h,000h,000h,0f0h,015h	; bd30  U..UUU..U.......
	defb 055h,003h,0dah,0aah,0aah,0aah,0f0h,015h,055h,003h,0efh,0ffh,0bfh,0fdh,0f0h,015h	; bd40  U.......U.......
	defb 055h,003h,0dfh,0fdh,0dfh,0f7h,0f0h,015h,055h,000h,000h,004h,004h,000h,000h,015h	; bd50  U.......U.......
	defb 055h,000h,000h,020h,001h,000h,000h,015h,055h,000h,000h,0b7h,034h,000h,000h,015h	; bd60  U.. ....U...4...
	defb 055h,000h,000h,001h,0ech,000h,000h,015h,055h,000h,000h,000h,07ch,000h,000h,015h	; bd70  U.......U...|...
	defb 055h,000h,000h,001h,03ch,000h,000h,015h,055h,000h,000h,004h,03ch,000h,000h,015h	; bd80  U...<...U...<...
	defb 055h,000h,000h,050h,03ch,000h,000h,015h,055h,055h,045h,055h,055h,055h,055h,055h	; bd90  U..P<...UUEUUUUU
	defb 009h,000h,016h,00ah,000h,019h,009h,000h,08bh,006h,000h,0eeh,006h,000h,0efh,006h	; bda0  ................
	defb 000h,0f0h,006h,000h,0f1h,006h,000h,0f2h,009h,000h,0f4h,009h,001h,090h,00fh,002h	; bdb0  ................
	defb 069h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdc0  i...............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bde0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdf0  ................

; ----------------------------------------------------------------------
; DATOS piso_31: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xbe00..0xbf00  (256 bytes)
DATA_piso_31:
	defb 053h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f1h,05dh,05dh,054h,055h,0d5h,045h,05dh,05dh	; be00  S.......]]TU.E]]
	defb 05ch,05ch,000h,000h,0c0h,000h,00dh,05dh,05dh,05dh,055h,055h,0d5h,055h,05dh,05dh	; be10  \\.....]]]UU.U]]
	defb 05dh,04ch,005h,054h,0c5h,054h,00ch,05dh,05dh,035h,0f1h,053h,0f1h,053h,0d7h,01dh	; be20  ]L.T.T.]]5.S.S..
	defb 05ch,0d5h,0dch,04dh,0dch,04dh,0d5h,0cdh,05fh,055h,0d7h,035h,0d7h,035h,0d5h,07dh	; be30  \..M.M.._U.5.5.}
	defb 05dh,040h,0d5h,0d5h,0d5h,0d5h,0d5h,05dh,05ch,055h,0d4h,0c5h,0d5h,0d5h,0d5h,04dh	; be40  ]@.....]\U.....M
	defb 05fh,015h,0d3h,071h,0d5h,0d5h,0d5h,03dh,05dh,0c5h,0cdh,05ch,0d5h,0d5h,0d4h,0ddh	; be50  _..q...=]..\....
	defb 05dh,071h,0f5h,057h,0d5h,0d5h,0d3h,05dh,05dh,05ch,0d5h,055h,0d5h,0d5h,0cdh,05dh	; be60  ]q.W...]]\.U...]
	defb 05dh,057h,0c0h,000h,0c0h,0c0h,0f5h,05dh,05ch,000h,0ffh,0ffh,0ffh,0ffh,0c0h,00dh	; be70  ]W.....]\.......
	defb 05dh,055h,07fh,0ffh,0ffh,0ffh,055h,05dh,000h,000h,000h,000h,000h,000h,000h,000h	; be80  ]U....U]........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,055h,055h,055h,055h,015h,055h,055h,055h	; be90  ........UUUU.UUU
	defb 009h,000h,01eh,009h,000h,04bh,00bh,000h,088h,00ah,000h,091h,009h,001h,006h,00ch	; bea0  .....K..........
	defb 001h,086h,00bh,001h,0b9h,009h,001h,0fbh,00fh,002h,070h,000h,000h,000h,000h,000h	; beb0  ..........p.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bec0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bed0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bee0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bef0  ................

; ----------------------------------------------------------------------
; DATOS piso_32: Veinte filas a dos bits por casilla, y una lista de cosas
;   sueltas
;   0xbf00..0xc000  (256 bytes)
DATA_piso_32:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,04dh,05dh,05dh,04dh,04dh,05dh,04fh	; bf00  .........M]]MM]O
	defb 0fdh,01ch,04dh,00dh,01dh,01dh,00dh,01fh,0fdh,00ch,04dh,00dh,01dh,01dh,00dh,01fh	; bf10  ..M.......M.....
	defb 0fch,04ch,04dh,05dh,01dh,01dh,05dh,01fh,0fch,01ch,04dh,00dh,04dh,04dh,00dh,04fh	; bf20  .LM]..]...M.MM.O
	defb 0fdh,01ch,04dh,00dh,00dh,00dh,00dh,01fh,0fch,04ch,04dh,05dh,00dh,00dh,05dh,01fh	; bf30  ..M......LM]..].
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bf40  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,00fh,03fh,03fh,03fh,03fh	; bf50  ............????
	defb 0fch,0ffh,0ffh,03ch,0cch,0cch,0cch,0cfh,0fch,0ffh,0ffh,03ch,0fch,0cch,0fch,0cfh	; bf60  ...<.......<....
	defb 0fch,03ch,0cfh,03fh,03ch,0cch,0fch,0cfh,0fch,0cch,0cfh,03fh,0cch,0cch,0fch,0cfh	; bf70  .<.?<......?....
	defb 0fch,03fh,03fh,03ch,0cch,0cch,0cch,0cfh,0ffh,0fch,0fch,00fh,03fh,03fh,03fh,03fh	; bf80  .??<........????
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,055h,055h,055h,055h,015h,055h,055h,055h	; bf90  ........UUUU.UUU
	defb 004h,000h,064h,009h,000h,06ch,00ch,000h,090h,004h,000h,0bdh,009h,000h,0d4h,00bh	; bfa0  ..d..l..........
	defb 000h,0d8h,006h,001h,070h,006h,001h,074h,006h,001h,078h,006h,001h,07ch,006h,001h	; bfb0  ....p..t..x..|..
	defb 08ch,006h,001h,099h,006h,001h,0ach,006h,001h,0cch,00ah,001h,0d0h,004h,001h,0d5h	; bfc0  ................
	defb 009h,001h,0dbh,009h,001h,0e5h,006h,001h,0ech,00bh,002h,008h,006h,002h,00ch,006h	; bfd0  ................
	defb 002h,019h,004h,002h,027h,006h,002h,030h,006h,002h,034h,006h,002h,038h,006h,002h	; bfe0  ....'..0..4..8..
	defb 03ch,00fh,002h,070h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bff0  <..p............
