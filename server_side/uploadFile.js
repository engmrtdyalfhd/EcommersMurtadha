// const multer = require("multer");
// const path = require("path");

// const storageCategory = multer.diskStorage({
//   destination: function (req, file, cb) {
//     cb(null, "./public/categorsy");
//   },
//   filename: function (req, file, cb) {
//     // Check file type based on its extension
//     const filetypes = /jpeg|jpg|png/;
//     const extname = filetypes.test(
//       path.extname(file.originalname).toLowerCase()
//     );

//     if (extname) {
//       cb(
//         null,
//         Date.now() +
//           "_" +
//           Math.floor(Math.random() * 1000) +
//           path.extname(file.originalname)
//       );
//     } else {
//       cb("Error: only .jpeg, .jpg, .png files are allowed!");
//     }
//   },
// });

// const uploadCategory = multer({
//   storage: storageCategory,
//   limits: {
//     fileSize: 1024 * 1024 * 5, // limit filesize to 5MB
//   },
// });

// const storageProduct = multer.diskStorage({
//   destination: function (req, file, cb) {
//     cb(null, "./public/products");
//   },
//   filename: function (req, file, cb) {
//     // Check file type based on its extension
//     const filetypes = /jpeg|jpg|png/;
//     const extname = filetypes.test(
//       path.extname(file.originalname).toLowerCase()
//     );

//     if (extname) {
//       cb(null, Date.now() + "_" + file.originalname);
      
//     } else {
//       cb("Error: only .jpeg, .jpg, .png files are allowed!");
//     }
//   },
// });

// const uploadProduct = multer({
//   storage: storageProduct,
//   limits: {
//     fileSize: 1024 * 1024 * 5, // limit filesize to 5MB
//   },
// });

// const storagePoster = multer.diskStorage({
//   destination: function (req, file, cb) {
//     cb(null, "./public/posters");
//   },
//   filename: function (req, file, cb) {
//     // Check file type based on its extension
//     const filetypes = /jpeg|jpg|png/;
//     const extname = filetypes.test(
//       path.extname(file.originalname).toLowerCase()
//     );

//     if (extname) {
//       cb(null, Date.now() + "_" + file.originalname);
//     } else {
//       cb("Error: only .jpeg, .jpg, .png files are allowed!");
//     }
//   },
// });

// const uploadPosters = multer({
//   storage: storagePoster,
//   limits: {
//     fileSize: 1024 * 1024 * 5, // limit filesize to 5MB
//   },
// });

// module.exports = {
//   uploadCategory,
//   uploadProduct,
//   uploadPosters,
// };
const multer = require("multer");
const path = require("path");
const fs = require("fs");

// دالة لإنشاء المجلد إذا لم يكن موجوداً
const ensureDir = (dirPath) => {
  if (!fs.existsSync(dirPath)) {
    fs.mkdirSync(dirPath, { recursive: true });
    console.log(`✅ Created directory: ${dirPath}`);
  }
};

// ========== إعدادات الفئات ==========
const categoryDir = path.join(__dirname, "public", "category");
ensureDir(categoryDir);

const storageCategory = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, categoryDir);
  },
  filename: (req, file, cb) => {
    const filetypes = /jpeg|jpg|png/;
    const isValid = filetypes.test(path.extname(file.originalname).toLowerCase());
    
    if (!isValid) {
      return cb(new Error("يُسمح فقط بملفات JPEG أو JPG أو PNG"));
    }
    
    const uniqueName = `${Date.now()}_${Math.floor(Math.random() * 1000)}${path.extname(file.originalname)}`;
    cb(null, uniqueName);
  },
});

const uploadCategory = multer({
  storage: storageCategory,
  limits: { fileSize: 5 * 1024 * 1024 },
});

// ========== إعدادات المنتجات ==========
const productDir = path.join(__dirname, "public", "products");
ensureDir(productDir);

const storageProduct = multer.diskStorage({
  destination: (req, file, cb) => {
    console.log(`📁 Saving file to: ${productDir}`);
    cb(null, productDir);
  },
  filename: (req, file, cb) => {
    const filetypes = /jpeg|jpg|png/;
    const isValid = filetypes.test(path.extname(file.originalname).toLowerCase());
    
    if (!isValid) {
      return cb(new Error("يُسمح فقط بملفات JPEG أو JPG أو PNG"));
    }
    
    const uniqueName = `${Date.now()}_${Math.round(Math.random() * 1e9)}${path.extname(file.originalname)}`;
    console.log(`📝 Generated filename: ${uniqueName}`);
    cb(null, uniqueName);
  },
});

const uploadProduct = multer({
  storage: storageProduct,
  limits: { fileSize: 5 * 1024 * 1024 },
});

// ========== إعدادات الملصقات ==========
const posterDir = path.join(__dirname, "public", "posters");
ensureDir(posterDir);

const storagePoster = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, posterDir);
  },
  filename: (req, file, cb) => {
    const filetypes = /jpeg|jpg|png/;
    const isValid = filetypes.test(path.extname(file.originalname).toLowerCase());
    
    if (!isValid) {
      return cb(new Error("يُسمح فقط بملفات JPEG أو JPG أو PNG"));
    }
    
    const uniqueName = `${Date.now()}_${Math.round(Math.random() * 1e9)}${path.extname(file.originalname)}`;
    cb(null, uniqueName);
  },
});

const uploadPosters = multer({
  storage: storagePoster,
  limits: { fileSize: 5 * 1024 * 1024 },
});

module.exports = {
  uploadCategory,
  uploadProduct,
  uploadPosters,
};