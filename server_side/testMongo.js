const mongoose = require("mongoose");

mongoose.connect(
  "mongodb+srv://engmrtdyalfhd732_db_user:YIX545v3h9rfFZxY@nexaracart.xzygmaj.mongodb.net/NexaraCart?retryWrites=true&w=majority"
)
.then(() => {
  console.log("✅ MongoDB Connected Successfully");
  process.exit(0);
})
.catch(err => {
  console.error("❌ MongoDB Connection Failed:", err.message);
  process.exit(1);
});
