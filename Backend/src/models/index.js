import UserModel from "./user.model.js";
import PostModel from "./post.model.js";
import CommentModel from "./comment.model.js";
import FarmLocationModel from "./farmLocation.model.js";
import ReportModel from "./report.model.js";
import BlockModel from "./block.model.js";

export {
  UserModel,
  PostModel,
  CommentModel,
  FarmLocationModel,
  ReportModel,
  BlockModel,
};

export default {
  User: UserModel,
  Post: PostModel,
  Comment: CommentModel,
  FarmLocation: FarmLocationModel,
};
