// ============================================================
// Engrenagem Pequena Branca - Caixa Mecânica com Engrenagens
// FIAP - Project-based Maker Lab - Check Point 2
// Profª Me. Gedeane G.S. Kenshima
// ============================================================
//
// Peça modelada: Engrenagem pequena branca
// Medições realizadas com paquímetro:
//   Diâmetro externo: 23,9 mm
//   Altura (espessura): 0,51 mm
//   Diâmetro do furo interno: 0,5 mm
//
// Observação: esta engrenagem é a menor do conjunto,
// posicionada internamente na base e responsável por
// transmitir o movimento do eixo central para as
// engrenagens externas (roxas/rosas).
// ============================================================

// === PARÂMETROS (medidas reais do paquímetro) ===
diametro_externo = 23.9;           // Diâmetro externo medido (mm)
espessura = 0.51;                  // Altura/espessura medida (mm)
diametro_furo = 0.5;              // Diâmetro do furo interno (mm)

// === PARÂMETROS DERIVADOS / ESTIMADOS ===
num_dentes = 10;                   // Número de dentes (contagem visual)
angulo_pressao = 20;               // Ângulo de pressão padrão (graus)
resolucao = 64;                    // Resolução dos cilindros ($fn)

// Cálculo do módulo a partir do diâmetro externo
// Diâmetro externo = módulo * (num_dentes + 2)
// 23.9 = módulo * 12 → módulo ≈ 1.99
modulo = diametro_externo / (num_dentes + 2);

raio_externo = diametro_externo / 2;
raio_primitivo = (num_dentes * modulo) / 2;
raio_raiz = raio_primitivo - 1.25 * modulo;
raio_base = raio_primitivo * cos(angulo_pressao);
raio_furo = diametro_furo / 2;

echo(str("Módulo calculado: ", modulo, " mm"));
echo(str("Raio primitivo: ", raio_primitivo, " mm"));
echo(str("Raio externo: ", raio_externo, " mm"));
echo(str("Raio de raiz: ", raio_raiz, " mm"));

// === MÓDULO: PERFIL DO DENTE ===
module dente() {
    passo = PI * modulo;
    espessura_dente = passo / 2;
    
    // Largura angular do dente no raio primitivo
    ang_dente_prim = (espessura_dente / (2 * PI * raio_primitivo)) * 360;
    
    // Perfil simplificado do dente como trapézio
    ang_topo = ang_dente_prim * 0.7;
    ang_base_d = ang_dente_prim * 1.0;
    
    polygon(points=[
        [raio_raiz * cos(-ang_base_d), raio_raiz * sin(-ang_base_d)],
        [raio_externo * cos(-ang_topo), raio_externo * sin(-ang_topo)],
        [raio_externo * cos(ang_topo), raio_externo * sin(ang_topo)],
        [raio_raiz * cos(ang_base_d), raio_raiz * sin(ang_base_d)]
    ]);
}

// === MÓDULO: ENGRENAGEM COMPLETA ===
module engrenagem() {
    difference() {
        union() {
            // Corpo cilíndrico (raio de raiz)
            cylinder(h=espessura, r=raio_raiz, center=false, $fn=resolucao);
            
            // Dentes
            for (i = [0 : num_dentes - 1]) {
                rotate([0, 0, i * (360 / num_dentes)]) {
                    linear_extrude(height=espessura) {
                        dente();
                    }
                }
            }
        }
        
        // Furo circular central
        translate([0, 0, -1]) {
            cylinder(h=espessura + 2, r=raio_furo, center=false, $fn=resolucao);
        }
    }
}

// === RENDERIZAR ===
engrenagem();
