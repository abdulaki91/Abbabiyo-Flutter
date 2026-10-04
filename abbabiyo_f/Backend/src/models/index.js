import UserModel from "./user.model.js";
import PostModel from "./post.model.js";
import CommentModel from "./comment.model.js";
import FarmLocationModel from "./farmLocation.model.js";

export { UserModel, PostModel, CommentModel, FarmLocationModel };

export default {
  User: UserModel,
  Post: PostModel,
  Comment: CommentModel,
  FarmLocation: FarmLocationModel,
};
