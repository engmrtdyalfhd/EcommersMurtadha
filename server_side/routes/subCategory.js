// const express = require("express");
// const router = express.Router();
// const SubCategory = require("../model/subCategory");
// const Brand = require("../model/brand");
// const Product = require("../model/product");
// const asyncHandler = require("express-async-handler");

// // Get all sub-categories
// router.get(
//   "/",
//   asyncHandler(async (req, res) => {
//     try {
//       const subCategories = await SubCategory.find()
//         .populate("categoryId")
//         .sort({ categoryId: 1 });
//       res.json({
//         success: true,
//         message: "Sub-categories retrieved successfully.",
//         data: subCategories,
//       });
//     } catch (error) {
//       res.status(500).json({ success: false, message: error.message });
//     }
//   })
// );

// // Get a sub-category by ID
// router.get(
//   "/:id",
//   asyncHandler(async (req, res) => {
//     try {
//       const subCategoryID = req.params.id;
//       const subCategory = await SubCategory.findById(subCategoryID).populate(
//         "categoryId"
//       );
//       if (!subCategory) {
//         return res
//           .status(404)
//           .json({ success: false, message: "Sub-category not found." });
//       }
//       res.json({
//         success: true,
//         message: "Sub-category retrieved successfully.",
//         data: subCategory,
//       });
//     } catch (error) {
//       res.status(500).json({ success: false, message: error.message });
//     }
//   })
// );

// // Create a new sub-category
// router.post(
//   "/",
//   asyncHandler(async (req, res) => {
//     const { name, categoryId } = req.body;
//     if (!name || !categoryId) {
//       return res
//         .status(400)
//         .json({
//           success: false,
//           message: "Name and category ID are required.",
//         });
//     }

//     try {
//       const subCategory = new SubCategory({ name, categoryId });
//       const newSubCategory = await subCategory.save();
//       res.json({
//         success: true,
//         message: "Sub-category created successfully.",
//         data: null,
//       });
//     } catch (error) {
//       res.status(500).json({ success: false, message: error.message });
//     }
//   })
// );

// // Update a sub-category
// router.put(
//   "/:id",
//   asyncHandler(async (req, res) => {
//     const subCategoryID = req.params.id;
//     const { name, categoryId } = req.body;
//     console.log(req.body);
//     console.log(subCategoryID);
//     if (!name || !categoryId) {
//       return res
//         .status(400)
//         .json({
//           success: false,
//           message: "Name and category ID are required.",
//         });
//     }

//     try {
//       const updatedSubCategory = await SubCategory.findByIdAndUpdate(
//         subCategoryID,
//         { name, categoryId },
//         { new: true }
//       );
//       if (!updatedSubCategory) {
//         return res
//           .status(404)
//           .json({ success: false, message: "Sub-category not found." });
//       }
//       res.json({
//         success: true,
//         message: "Sub-category updated successfully.",
//         data: null,
//       });
//     } catch (error) {
//       res.status(500).json({ success: false, message: error.message });
//     }
//   })
// );

// // Delete a sub-category
// router.delete(
//   "/:id",
//   asyncHandler(async (req, res) => {
//     const subCategoryID = req.params.id;
//     try {
//       // Check if any brand is associated with the sub-category
//       const brandCount = await Brand.countDocuments({
//         subcategoryId: subCategoryID,
//       });
//       if (brandCount > 0) {
//         return res
//           .status(400)
//           .json({
//             success: false,
//             message:
//               "Cannot delete sub-category. It is associated with one or more brands.",
//           });
//       }

//       // Check if any products reference this sub-category
//       const products = await Product.find({ proSubCategoryId: subCategoryID });
//       if (products.length > 0) {
//         return res
//           .status(400)
//           .json({
//             success: false,
//             message: "Cannot delete sub-category. Products are referencing it.",
//           });
//       }

//       // If no brands or products are associated, proceed with deletion of the sub-category
//       const subCategory = await SubCategory.findByIdAndDelete(subCategoryID);
//       if (!subCategory) {
//         return res
//           .status(404)
//           .json({ success: false, message: "Sub-category not found." });
//       }
//       res.json({
//         success: true,
//         message: "Sub-category deleted successfully.",
//       });
//     } catch (error) {
//       res.status(500).json({ success: false, message: error.message });
//     }
//   })
// );

// module.exports = router;
const express = require("express");
const router = express.Router();
const SubCategory = require("../model/subCategory");
const Brand = require("../model/brand");
const Category = require("../model/category");
const asyncHandler = require("express-async-handler");
const mongoose = require("mongoose");

mongoose.set("strictPopulate", false);

// Get all subcategories
router.get(
  "/",
  asyncHandler(async (req, res) => {
    try {
      const subCategories = await SubCategory.find()
        .populate("subCategoryBrandId", "name image")
        .populate("subCategoryCategoryId", "name")
        .sort({ createdAt: -1 });

      res.json({
        success: true,
        message: "SubCategories retrieved successfully.",
        data: subCategories,
      });
    } catch (error) {
      console.error("Fetch SubCategories Error:", error);
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Get subcategory by ID
router.get(
  "/:id",
  asyncHandler(async (req, res) => {
    try {
      const subCategory = await SubCategory.findById(req.params.id)
        .populate("subCategoryBrandId", "name image")
        .populate("subCategoryCategoryId", "name");

      if (!subCategory) {
        return res.status(404).json({
          success: false,
          message: "SubCategory not found.",
        });
      }

      res.json({
        success: true,
        message: "SubCategory retrieved successfully.",
        data: subCategory,
      });
    } catch (error) {
      console.error("Fetch SubCategory Error:", error);
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Create new subcategory
router.post(
  "/",
  asyncHandler(async (req, res) => {
    try {
      console.log("📥 Received data:", JSON.stringify(req.body, null, 2));

      const { name, subCategoryBrandId, subCategoryCategoryId } = req.body;

      if (!name || name.trim() === "") {
        return res.status(400).json({
          success: false,
          message: "Name is required.",
        });
      }

      let validBrandId = null;
      let validCategoryId = null;

      // التحقق من البراند (اختياري)
      if (subCategoryBrandId && subCategoryBrandId !== "") {
        if (!mongoose.Types.ObjectId.isValid(subCategoryBrandId)) {
          return res.status(400).json({
            success: false,
            message: "Invalid Brand ID format.",
          });
        }
        const brandExists = await Brand.findById(subCategoryBrandId);
        if (!brandExists) {
          return res.status(404).json({
            success: false,
            message: "Brand not found.",
          });
        }
        validBrandId = subCategoryBrandId;
      }

      // التحقق من الفئة (اختياري)
      if (subCategoryCategoryId && subCategoryCategoryId !== "") {
        if (!mongoose.Types.ObjectId.isValid(subCategoryCategoryId)) {
          return res.status(400).json({
            success: false,
            message: "Invalid Category ID format.",
          });
        }
        const categoryExists = await Category.findById(subCategoryCategoryId);
        if (!categoryExists) {
          return res.status(404).json({
            success: false,
            message: "Category not found.",
          });
        }
        validCategoryId = subCategoryCategoryId;
      }

      const newSubCategory = new SubCategory({
        name: name.trim(),
        subCategoryBrandId: validBrandId,
        subCategoryCategoryId: validCategoryId,
      });

      await newSubCategory.save();

      console.log("✅ SubCategory created:", newSubCategory._id);

      res.status(201).json({
        success: true,
        message: "SubCategory created successfully.",
        data: newSubCategory,
      });
    } catch (error) {
      console.error("❌ Create SubCategory Error:", error);
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Update subcategory
router.put(
  "/:id",
  asyncHandler(async (req, res) => {
    try {
      const { name, subCategoryBrandId, subCategoryCategoryId } = req.body;

      const updatedSubCategory = await SubCategory.findByIdAndUpdate(
        req.params.id,
        {
          name: name,
          subCategoryBrandId: subCategoryBrandId || null,
          subCategoryCategoryId: subCategoryCategoryId || null,
        },
        { new: true, runValidators: true }
      );

      if (!updatedSubCategory) {
        return res.status(404).json({
          success: false,
          message: "SubCategory not found.",
        });
      }

      res.json({
        success: true,
        message: "SubCategory updated successfully.",
        data: updatedSubCategory,
      });
    } catch (error) {
      console.error("Update SubCategory Error:", error);
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Delete subcategory
router.delete(
  "/:id",
  asyncHandler(async (req, res) => {
    try {
      const deletedSubCategory = await SubCategory.findByIdAndDelete(
        req.params.id
      );

      if (!deletedSubCategory) {
        return res.status(404).json({
          success: false,
          message: "SubCategory not found.",
        });
      }

      res.json({
        success: true,
        message: "SubCategory deleted successfully.",
      });
    } catch (error) {
      console.error("Delete SubCategory Error:", error);
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

module.exports = router;