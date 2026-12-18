
(deftemplate indice_cromatico
  0 10
  (
    (un_poco_crudas (0 1) (4 1) (6 0.5) (7 0))
    (medio_hechas   (3 0) (5 1) (6 1) (8 0))
    (doraditas      (5 0) (7 1) (10 1))
  )
)

(deftemplate temperatura
  150 250 Celsius
  (
    (baja  (150 0) (160 1) (180 1) (190 0))
    (media (170 0) (190 1) (210 1) (230 0))
    (alta  (210 0) (220 1) (240 1) (250 0))
  )
)

(defrule R1-crudas
  (indice_cromatico un_poco_crudas)
  =>
  (assert (temperatura media))
)

(defrule R2-medio
  (indice_cromatico medio_hechas)
  =>
  (assert (temperatura alta))
)

(defrule R3-doraditas
  (indice_cromatico doraditas)
  =>
  (assert (temperatura baja))
)

(defrule desdifusificar-temperatura
  (declare (salience -1))
  ?t <- (temperatura ?)
  =>
  (bind ?mom (maximum-defuzzify ?t))
  (bind ?cog (moment-defuzzify ?t))
  (printout t crlf
            "========================================" crlf
            " Indice cromatico de entrada: 6" crlf
            "----------------------------------------" crlf
            " Media de los maximos (MOM):  " ?mom " C" crlf
            " Centro de gravedad (COG):    " ?cog " C" crlf
            "========================================" crlf crlf)
)
