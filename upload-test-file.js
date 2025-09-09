const fs = require('fs');
const path = require('path');

// Функция для загрузки файла
async function uploadTestFile() {
  const filePath = path.join(__dirname, '../back_app/test-data/Первая проводка/09042224.15E');
  
  if (!fs.existsSync(filePath)) {
    console.error('Файл не найден:', filePath);
    return;
  }

  const formData = new FormData();
  const file = fs.createReadStream(filePath);
  formData.append('file', file, '09042224.15E');

  try {
    const response = await fetch('http://localhost:5000/api/v1/ingest/file', {
      method: 'POST',
      body: formData,
    });

    if (response.ok) {
      const result = await response.json();
      console.log('Файл успешно загружен:', result);
    } else {
      console.error('Ошибка загрузки:', response.status, response.statusText);
    }
  } catch (error) {
    console.error('Ошибка:', error);
  }
}

// Запускаем загрузку
uploadTestFile();



