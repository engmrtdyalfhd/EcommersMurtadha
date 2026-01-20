// const mongoose = require("mongoose");

// // Define the Brand schema
// const brandSchema = new mongoose.Schema(
//   {
//     name: {
//       type: String,
//       required: [true, "Name is required"], // Adding custom error message
//       trim: true,
//     },
//     subcategoryId: {
//       type: mongoose.Schema.Types.ObjectId,
//       ref: "SubCategory", // This should match the model name you use when you create the SubCategory model
//       required: [true, "Subcategory ID is required"],
//     },
//   },
//   { timestamps: true }
// );

// // Create the Brand model
// const Brand = mongoose.model("Brand", brandSchema);

// module.exports = Brand;
const mongoose = require("mongoose");

const brandSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, "Brand name is required"],
      trim: true,
      unique: true,
    },
    image: {
      type: String,
      default: null,
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model("Brand", brandSchema);