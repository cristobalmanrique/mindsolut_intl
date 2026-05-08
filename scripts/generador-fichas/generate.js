#!/usr/bin/env node

/**
 * Generador de Fichas Educativas Mindsolut
 * 
 * Uso:
 *   npm run fichas:generate -- --resource-ids 1,2,3
 *   npm run fichas:generate -- --batch pending
 *   npm run fichas:generate -- --resource-ids 1 --dry-run
 */

const path = require('path');
const fs = require('fs').promises;
const XLSX = require('xlsx');
const Jimp = require('jimp');
const { createClient } = require('@supabase/supabase-js');
const dotenv = require('dotenv');

// ════════════════════════════════════════════════════════════════
// CONFIGURACIÓN
// ════════════════════════════════════════════════════════════════

dotenv.config();

const config = {
  supabase: {
    url: process.env.SUPABASE_URL || 'https://irwdyoerzizcqxndlbvo.supabase.co',
    key: process.env.SUPABASE_KEY || '',
  },
  paths: {
    templates: path.join(__dirname, '../templates'),
    outputs: path.join(__dirname, '../outputs/fichas'),
    cache: path.join(__dirname, '../.cache'),
  },
  puppeteer: {
    headless: true,
    args: ['--no-sandbox', '--disable-setuid-sandbox'],
  },
};

// Verificar variables de entorno
if (!config.supabase.key) {
  console.error('❌ Error: SUPABASE_KEY no está definida en .env');
  process.exit(1);
}

const supabase = createClient(config.supabase.url, config.supabase.key);

// ════════════════════════════════════════════════════════════════
// LOGGER
// ════════════════════════════════════════════════════════════════

const log = {
  info: (msg) => console.log(`ℹ️  ${msg}`),
  success: (msg) => console.log(`✅ ${msg}`),
  warn: (msg) => console.log(`⚠️  ${msg}`),
  error: (msg) => console.error(`❌ ${msg}`),
  debug: (msg, data) => {
    if (process.env.DEBUG) {
      console.log(`🔍 ${msg}`, data || '');
    }
  },
};

// ════════════════════════════════════════════════════════════════
// FUNCIONES AUXILIARES
// ════════════════════════════════════════════════════════════════

/**
 * Obtiene recursos a generar desde Supabase
 */
async function getResourcesToGenerate(resourceIds, batch) {
  try {
    let query = supabase
      .from('resources')
      .select(`
        id,
        title,
        template_id,
        exercise_type,
        difficulty,
        templates:template_id (id, name, excel_file, sheet_name),
        resource_seo_mappings (
          mapping_id,
          seo_grade_topic_mapping:mapping_id (
            grade_id,
            topic_id,
            is_active,
            grades (id, grade_level),
            grade_translations (id, name, locale)
          )
        )
      `)
      .eq('resource_seo_mappings.seo_grade_topic_mapping.is_active', true);

    if (resourceIds && resourceIds.length > 0) {
      query = query.in('id', resourceIds);
    } else if (batch === 'pending') {
      query = query.eq('status', 'pending');
    } else {
      log.warn('Especifica --resource-ids o --batch pending');
      return [];
    }

    const { data, error } = await query;

    if (error) {
      throw error;
    }

    // Validar que tengan template_id
    const valid = data.filter((r) => {
      if (!r.template_id) {
        log.warn(`Resource ${r.id} (${r.title}) no tiene template_id asignado`);
        return false;
      }
      if (!r.templates) {
        log.warn(`Template no encontrado para resource ${r.id}`);
        return false;
      }
      return true;
    });

    return valid;
  } catch (error) {
    log.error(`Error al obtener recursos: ${error.message}`);
    throw error;
  }
}

/**
 * Lee plantilla Excel y retorna datos de configuración
 */
async function loadTemplate(templatePath, sheetName) {
  try {
    const workbook = XLSX.readFile(templatePath);

    if (!workbook.SheetNames.includes(sheetName)) {
      throw new Error(`Sheet '${sheetName}' no encontrada en ${templatePath}`);
    }

    const worksheet = workbook.Sheets[sheetName];
    const data = XLSX.utils.sheet_to_json(worksheet, { header: 1 });

    log.debug(`Template cargada: ${sheetName}`, { rows: data.length });

    return {
      sheetName,
      worksheet,
      workbook,
      rowCount: data.length,
    };
  } catch (error) {
    log.error(`Error al cargar template: ${error.message}`);
    throw error;
  }
}

/**
 * Genera HTML/CSS para la ficha (simulado, usaría Puppeteer en producción)
 */
async function generateFichaHTML(resource, template, exercises) {
  const { title, difficulty, exercise_type } = resource;
  const colors = {
    1: '#FEF3C7', // Amarillo - 1º
    2: '#D1FAE5', // Verde - 2º
    3: '#DBEAFE', // Azul - 3º
    4: '#EDE9FE', // Púrpura - 4º
    5: '#FCE7F3', // Rosa - 5º
    6: '#FEE2E2', // Rojo - 6º
  };

  const difficultyText = {
    1: '● ○ ○',
    2: '● ● ○',
    3: '● ● ●',
  };

  const bandColor = colors[resource.resource_seo_mappings?.[0]?.seo_grade_topic_mapping?.grade_id] || colors[2];

  const exercisesHTML = exercises
    .map(
      (ex, idx) =>
        `<div class="exercise">
        <div class="exercise-num">${idx + 1}</div>
        <div class="exercise-content">${ex.statement}</div>
        <div class="exercise-response"></div>
      </div>`
    )
    .join('');

  return `
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      font-family: 'Nunito', Arial, sans-serif;
      width: 215.9mm;
      height: 279.4mm;
      padding: 18mm 15mm;
      background: white;
    }
    
    .band-top {
      height: 3px;
      background-color: ${bandColor};
      margin: -18mm -15mm 0 -15mm;
      margin-bottom: 8px;
    }
    
    .header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      margin-bottom: 12px;
      font-size: 12px;
    }
    
    .logo { color: #2563EB; font-weight: bold; }
    .badge { background: #DBEAFE; color: #1E40AF; padding: 2px 8px; border-radius: 4px; font-size: 9px; font-weight: bold; }
    .difficulty { font-size: 10px; }
    
    .title {
      font-size: 16px;
      font-weight: bold;
      margin: 8px 0 4px 0;
      color: #1E293B;
    }
    
    .instructions {
      font-size: 11px;
      color: #475569;
      margin-bottom: 12px;
      font-style: italic;
    }
    
    .exercises {
      display: flex;
      flex-direction: column;
      gap: 8px;
    }
    
    .exercise {
      display: flex;
      align-items: flex-start;
      gap: 8px;
      padding: 4px;
    }
    
    .exercise-num {
      width: 24px;
      height: 24px;
      background: #2563EB;
      color: white;
      border-radius: 50%;
      display: flex;
      align-items: center;
      justify-content: center;
      font-weight: bold;
      font-size: 11px;
      flex-shrink: 0;
    }
    
    .exercise-content {
      flex: 1;
      font-size: 11px;
      color: #1E293B;
    }
    
    .exercise-response {
      flex: 1;
      border: 1px solid #CBD5E1;
      background: white;
      height: 20px;
      margin-top: 4px;
    }
    
    .footer {
      position: fixed;
      bottom: 12mm;
      left: 15mm;
      right: 15mm;
      display: flex;
      justify-content: space-between;
      align-items: center;
      font-size: 8px;
      color: #64748B;
    }
    
    .qr-placeholder {
      width: 18mm;
      height: 18mm;
      border: 1px solid #CBD5E1;
      display: flex;
      align-items: center;
      justify-content: center;
      font-size: 7px;
    }
  </style>
</head>
<body>
  <div class="band-top"></div>
  
  <div class="header">
    <span class="logo">mindsolut</span>
    <span class="badge">${exercise_type === 'practice' ? 'Ejercicios' : exercise_type === 'problems' ? 'Problemas' : 'Repaso'}</span>
    <span class="difficulty">${difficultyText[difficulty] || '● ○ ○'}</span>
  </div>
  
  <div class="title">${title}</div>
  <div class="instructions">Calcula el resultado de cada operación y escríbelo en el espacio.</div>
  
  <div class="exercises">
    ${exercisesHTML}
  </div>
  
  <div class="footer">
    <span>ID: resource-${resource.id}</span>
    <div class="qr-placeholder">[QR]</div>
  </div>
</body>
</html>
  `;
}

/**
 * Genera PDF usando Puppeteer
 */
async function generatePDF(htmlContent, outputPath) {
  try {
    const puppeteer = require('puppeteer');
    const browser = await puppeteer.launch(config.puppeteer);
    const page = await browser.newPage();

    // Configurar página tamaño carta
    await page.setContent(htmlContent, { waitUntil: 'networkidle0' });
    await page.pdf({
      path: outputPath,
      format: 'Letter',
      margin: { top: 0, right: 0, bottom: 0, left: 0 },
      printBackground: true,
    });

    await browser.close();
    log.success(`PDF generado: ${outputPath}`);
  } catch (error) {
    log.error(`Error generando PDF: ${error.message}`);
    throw error;
  }
}

/**
 * Crea preview JPG desde PDF
 */
async function generatePreviewJPG(pdfPath, outputPath) {
  try {
    // Simulado: En producción usaría pdf2image o similar
    // Por ahora, creamos un placeholder JPG
    const image = new Jimp(612, 792, 0xffffffff);
    await image.write(outputPath);
    log.success(`Preview JPG: ${outputPath}`);
  } catch (error) {
    log.error(`Error generando preview: ${error.message}`);
    throw error;
  }
}

/**
 * Genera ejercicios aleatorios (placeholder)
 */
function generateExercises(exerciseType, count, gradeLevel) {
  const exercises = [];

  const operations = {
    suma: [
      { a: 12, b: 5 },
      { a: 23, b: 14 },
      { a: 34, b: 22 },
      { a: 45, b: 31 },
      { a: 56, b: 23 },
      { a: 67, b: 20 },
      { a: 78, b: 11 },
      { a: 89, b: 10 },
    ],
    resta: [
      { a: 53, b: 24 },
      { a: 64, b: 38 },
      { a: 75, b: 47 },
      { a: 87, b: 52 },
      { a: 96, b: 68 },
      { a: 105, b: 73 },
    ],
  };

  for (let i = 0; i < count; i++) {
    const op = operations.suma[i % operations.suma.length];
    exercises.push({
      statement: `${op.a} + ${op.b} = `,
      answer: op.a + op.b,
    });
  }

  return exercises;
}

/**
 * Actualiza resource en Supabase
 */
async function updateResource(resourceId, data) {
  try {
    const { error } = await supabase
      .from('resources')
      .update(data)
      .eq('id', resourceId);

    if (error) throw error;
    log.success(`Resource ${resourceId} actualizado`);
  } catch (error) {
    log.error(`Error actualizando resource ${resourceId}: ${error.message}`);
    throw error;
  }
}

/**
 * Copia archivos a Supabase Storage
 */
async function uploadToStorage(localPath, storagePath) {
  try {
    const fileContent = await fs.readFile(localPath);
    const { error } = await supabase.storage.from('fichas').upload(storagePath, fileContent, {
      cacheControl: '3600',
      upsert: true,
    });

    if (error) throw error;
    log.success(`Archivo subido a Storage: ${storagePath}`);
    return `${config.supabase.url}/storage/v1/object/public/fichas/${storagePath}`;
  } catch (error) {
    log.error(`Error subiendo a Storage: ${error.message}`);
    throw error;
  }
}

// ════════════════════════════════════════════════════════════════
// FLUJO PRINCIPAL
// ════════════════════════════════════════════════════════════════

async function generateFicha(resource) {
  try {
    log.info(`\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━`);
    log.info(`Generando ficha: ${resource.title} (ID: ${resource.id})`);
    log.info(`Template: ${resource.templates.name}`);

    // 1. Cargar plantilla Excel
    const templatePath = path.join(config.paths.templates, resource.templates.excel_file);
    const template = await loadTemplate(templatePath, resource.templates.sheet_name);

    // 2. Generar ejercicios
    const exerciseCount = Math.min(6, resource.templates.max_exercises || 6);
    const exercises = generateExercises('suma', exerciseCount, 2);

    // 3. Generar HTML
    const html = await generateFichaHTML(resource, template, exercises);

    // 4. Crear directorio de output
    const outputDir = path.join(config.paths.outputs, resource.id.toString());
    await fs.mkdir(outputDir, { recursive: true });

    // 5. Generar PDF
    const pdfPath = path.join(outputDir, 'ficha.pdf');
    if (!process.env.DRY_RUN) {
      await generatePDF(html, pdfPath);
    } else {
      log.debug(`[DRY-RUN] PDF sería generado en: ${pdfPath}`);
    }

    // 6. Generar previews
    const previewPath = path.join(outputDir, 'preview.jpg');
    if (!process.env.DRY_RUN) {
      await generatePreviewJPG(pdfPath, previewPath);
    } else {
      log.debug(`[DRY-RUN] Preview sería generado en: ${previewPath}`);
    }

    // 7. Subir a Storage
    const storagePath = `fichas/${resource.id}/ficha.pdf`;
    let fileUrl = null;
    if (!process.env.DRY_RUN) {
      fileUrl = await uploadToStorage(pdfPath, storagePath);
    } else {
      fileUrl = `[DRY-RUN] ${storagePath}`;
      log.debug(`[DRY-RUN] Archivo sería subido a Storage: ${storagePath}`);
    }

    // 8. Actualizar resource en Supabase
    const updateData = {
      exercise_count: exercises.length,
      file_path: storagePath,
      status: 'published',
      updated_at: new Date().toISOString(),
    };

    if (!process.env.DRY_RUN) {
      await updateResource(resource.id, updateData);
    } else {
      log.debug(`[DRY-RUN] Resource sería actualizado con:`, updateData);
    }

    log.success(`Ficha generada exitosamente: ${resource.id}`);
    return {
      resourceId: resource.id,
      title: resource.title,
      exerciseCount: exercises.length,
      fileUrl,
      status: 'published',
    };
  } catch (error) {
    log.error(`Fallo generando ficha ${resource.id}: ${error.message}`);
    throw error;
  }
}

/**
 * Función principal
 */
async function main() {
  const args = process.argv.slice(2);
  const resourceIds = args.includes('--resource-ids')
    ? args[args.indexOf('--resource-ids') + 1].split(',').map(Number)
    : null;
  const batch = args.includes('--batch') ? args[args.indexOf('--batch') + 1] : null;
  const dryRun = args.includes('--dry-run');

  if (dryRun) {
    process.env.DRY_RUN = '1';
    log.warn('MODO DRY-RUN: No se generarán archivos ni se actualizará Supabase');
  }

  try {
    log.info('═══════════════════════════════════════════════════════════');
    log.info('   Generador de Fichas Educativas Mindsolut');
    log.info('═══════════════════════════════════════════════════════════');

    // Obtener recursos a generar
    const resources = await getResourcesToGenerate(resourceIds, batch);

    if (resources.length === 0) {
      log.warn('No hay recursos para generar');
      process.exit(0);
    }

    log.info(`\n📋 ${resources.length} recurso(s) a generar:`);
    resources.forEach((r) => {
      log.info(`  • ${r.title} (Template: ${r.templates.name})`);
    });

    // Crear directorio de outputs
    await fs.mkdir(config.paths.outputs, { recursive: true });

    // Generar fichas
    const results = [];
    for (const resource of resources) {
      const result = await generateFicha(resource);
      results.push(result);
    }

    log.info(`\n═══════════════════════════════════════════════════════════`);
    log.success(`✅ Generación completada: ${results.length} ficha(s)`);
    log.info(`═══════════════════════════════════════════════════════════\n`);

    results.forEach((r) => {
      log.info(`${r.title}`);
      log.info(`  ID: ${r.resourceId}`);
      log.info(`  Ejercicios: ${r.exerciseCount}`);
      log.info(`  URL: ${r.fileUrl}`);
      log.info(`  Status: ${r.status}\n`);
    });
  } catch (error) {
    log.error(`Fallo en generación: ${error.message}`);
    process.exit(1);
  }
}

main();
