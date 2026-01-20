// const express = require("express");
// const router = express.Router();
// const Brand = require("../model/brand");
// const Product = require("../model/product");
// const asyncHandler = require("express-async-handler");

// // Get all brands
// router.get(
//   "/",
//   asyncHandler(async (req, res) => {
//     try {
//       const brands = await Brand.find()
//         .populate("subcategoryId")
//         .sort({ subcategoryId: 1 });
//       res.json({
//         success: true,
//         message: "Brands retrieved successfully.",
//         data: brands,
//       });
//     } catch (error) {
//       res.status(500).json({ success: false, message: error.message });
//     }
//   })
// );

// // Get a brand by ID
// router.get(
//   "/:id",
//   asyncHandler(async (req, res) => {
//     try {
//       const brandID = req.params.id;
//       const brand = await Brand.findById(brandID).populate("subcategoryId");
//       if (!brand) {
//         return res
//           .status(404)
//           .json({ success: false, message: "Brand not found." });
//       }
//       res.json({
//         success: true,
//         message: "Brand retrieved successfully.",
//         data: brand,
//       });
//     } catch (error) {
//       res.status(500).json({ success: false, message: error.message });
//     }
//   })
// );

// // Create a new brand
// router.post(
//   "/",
//   asyncHandler(async (req, res) => {
//     const { name, subcategoryId } = req.body;
//     if (!name || !subcategoryId) {
//       return res
//         .status(400)
//         .json({
//           success: false,
//           message: "Name and subcategory ID are required.",
//         });
//     }

//     try {
//       const brand = new Brand({ name, subcategoryId });
//       const newBrand = await brand.save();
//       res.json({
//         success: true,
//         message: "Brand created successfully.",
//         data: null,
//       });
//     } catch (error) {
//       res.status(500).json({ success: false, message: error.message });
//     }
//   })
// );

// // Update a brand
// router.put(
//   "/:id",
//   asyncHandler(async (req, res) => {
//     const brandID = req.params.id;
//     const { name, subcategoryId } = req.body;
//     if (!name || !subcategoryId) {
//       return res
//         .status(400)
//         .json({
//           success: false,
//           message: "Name and subcategory ID are required.",
//         });
//     }

//     try {
//       const updatedBrand = await Brand.findByIdAndUpdate(
//         brandID,
//         { name, subcategoryId },
//         { new: true }
//       );
//       if (!updatedBrand) {
//         return res
//           .status(404)
//           .json({ success: false, message: "Brand not found." });
//       }
//       res.json({
//         success: true,
//         message: "Brand updated successfully.",
//         data: null,
//       });
//     } catch (error) {
//       res.status(500).json({ success: false, message: error.message });
//     }
//   })
// );

// // Delete a brand
// router.delete(
//   "/:id",
//   asyncHandler(async (req, res) => {
//     const brandID = req.params.id;
//     try {
//       // Check if any products reference this brand
//       const products = await Product.find({ proBrandId: brandID });
//       if (products.length > 0) {
//         return res
//           .status(400)
//           .json({
//             success: false,
//             message: "Cannot delete brand. Products are referencing it.",
//           });
//       }

//       // If no products are referencing the brand, proceed with deletion
//       const brand = await Brand.findByIdAndDelete(brandID);
//       if (!brand) {
//         return res
//           .status(404)
//           .json({ success: false, message: "Brand not found." });
//       }
//       res.json({ success: true, message: "Brand deleted successfully." });
//     } catch (error) {
//       res.status(500).json({ success: false, message: error.message });
//     }
//   })
// );

// module.exports = router;
const express = require("express");
const router = express.Router();
const Brand = require("../model/brand");
const SubCategory = require("../model/subCategory");
const asyncHandler = require("express-async-handler");
const mongoose = require("mongoose");

mongoose.set("strictPopulate", false);

// Get all brands
router.get(
  "/",
  asyncHandler(async (req, res) => {
    try {
      const brands = await Brand.find().sort({ createdAt: -1 });
      res.json({
        success: true,
        message: "Brands retrieved successfully.",
        data: brands,
      });
    } catch (error) {
      console.error("Fetch Brands Error:", error);
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Get a brand by ID
router.get(
  "/:id",
  asyncHandler(async (req, res) => {
    try {
      const brand = await Brand.findById(req.params.id);
      if (!brand) {
        return res
          .status(404)
          .json({ success: false, message: "Brand not found." });
      }
      res.json({
        success: true,
        message: "Brand retrieved successfully.",
        data: brand,
      });
    } catch (error) {
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Create new brand
router.post(
  "/",
  asyncHandler(async (req, res) => {
    try {
      const { name, image } = req.body;

      if (!name) {
        return res.status(400).json({
          success: false,
          message: "Brand name is required.",
        });
      }

      // Check if brand already exists
      const existingBrand = await Brand.findOne({ name: name });
      if (existingBrand) {
        return res.status(400).json({
          success: false,
          message: "Brand with this name already exists.",
        });
      }

      const newBrand = new Brand({
        name,
        image: image || null,
      });

      await newBrand.save();

      res.status(201).json({
        success: true,
        message: "Brand created successfully.",
        data: newBrand,
      });
    } catch (error) {
      console.error("Create Brand Error:", error);
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Update a brand
router.put(
  "/:id",
  asyncHandler(async (req, res) => {
    try {
      const { name, image } = req.body;

      const brandToUpdate = await Brand.findById(req.params.id);
      if (!brandToUpdate) {
        return res
          .status(404)
          .json({ success: false, message: "Brand not found." });
      }

      brandToUpdate.name = name || brandToUpdate.name;
      brandToUpdate.image = image !== undefined ? image : brandToUpdate.image;

      await brandToUpdate.save();

      res.json({
        success: true,
        message: "Brand updated successfully.",
        data: brandToUpdate,
      });
    } catch (error) {
      console.error("Update Brand Error:", error);
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

// Delete a brand
router.delete(
  "/:id",
  asyncHandler(async (req, res) => {
    try {
      const brand = await Brand.findByIdAndDelete(req.params.id);
      if (!brand) {
        return res
          .status(404)
          .json({ success: false, message: "Brand not found." });
      }
      res.json({ success: true, message: "Brand deleted successfully." });
    } catch (error) {
      res.status(500).json({ success: false, message: error.message });
    }
  })
);

module.exports = router;