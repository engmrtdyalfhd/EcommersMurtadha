// const mongoose = require("mongoose");

// // Define the SubCategory schema
// const subCategorySchema = new mongoose.Schema(
//   {
//     name: {
//       type: String,
//       required: [true, "Name is required"], // Adding custom error message
//       trim: true,
//     },
//     categoryId: {
//       type: mongoose.Schema.Types.ObjectId,
//       ref: "Category", // This should match the model name you use when you create the Category model
//       required: [true, "Category ID is required"],
//     },
//   },
//   { timestamps: true }
// );

// // Create the SubCategory model
// const SubCategory = mongoose.model("SubCategory", subCategorySchema);

// module.exports = SubCategory;
const mongoose = require("mongoose");

const subCategorySchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, "Name is required"],
      trim: true,
      minlength: [2, "Name must be at least 2 characters"],
    },
    subCategoryBrandId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Brand",
      default: null,
    },
    subCategoryCategoryId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Category",
      default: null,
    },
  },
  {
    timestamps: true,
  }
);

// إنشاء Index للبحث
subCategorySchema.index({ name: "text" });

module.exports = mongoose.model("SubCategory", subCategorySchema);